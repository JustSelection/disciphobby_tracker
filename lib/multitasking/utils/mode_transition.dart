// lib/multitasking/utils/mode_transition.dart
import 'package:drift/drift.dart' as drift;
import 'package:flutter/foundation.dart';
import '../../database/app_database.dart';
import '../../utils/active_period_helper.dart';

/// Логика мягкого отката объектов при ВЫКЛЮЧЕНИИ режима многозадачности.
///
/// Контракт:
///   - Все активные объекты → queued.
///   - Все отложенные объекты → queued.
///   - createdAt: now + i секунд по исходному порядку → в конец очереди.
///   - Активные: открытый период закрывается так же, как в
///     completion_flow_screen._finishAndRate (найти последний end == null).
///     Это и есть «лог активности», который виден в завершённых объектах
///     через ActivePeriodHelper.calculateTotalActiveTime.
///   - Deferred: active_periods НЕ трогаем — они уже закрыты при паузе
///     (см. _moveActiveToDeferred в deferred_slot_widget). Отложенное
///     не считается активным периодом.
///
/// Параметры:
///   - categoryId: null → все категории; число → только эта.
///   - dryRun: true → только посчитать, НЕ писать в БД.
///     Используется для предупреждающего диалога, чтобы показать
///     реальные числа до подтверждения и не сработать при отмене.
///
/// Схему БД, backup_service, export_service не затрагивает.
class ModeTransition {
  const ModeTransition._();

  static Future<TransitionResult?> rollback({
    required AppDatabase db,
    int? categoryId,
    bool dryRun = false,
    HobbyObjectStatus activeStatus = HobbyObjectStatus.active,
    HobbyObjectStatus deferredStatus = HobbyObjectStatus.deferred,
  }) async {
    try {
      // 1. Активные (все или по категории).
      final activeQuery = db.select(db.hobbyObjects)
        ..where((t) => t.status.equalsValue(activeStatus))
        ..orderBy([(t) => drift.OrderingTerm(expression: t.createdAt)]);
      if (categoryId != null) {
        activeQuery.where((t) => t.categoryId.equals(categoryId));
      }
      final activeRows = await activeQuery.get();

      // 2. Отложенные (все или по категории).
      final deferredQuery = db.select(db.hobbyObjects)
        ..where((t) => t.status.equalsValue(deferredStatus))
        ..orderBy([(t) => drift.OrderingTerm(expression: t.createdAt)]);
      if (categoryId != null) {
        deferredQuery.where((t) => t.categoryId.equals(categoryId));
      }
      final deferredRows = await deferredQuery.get();

      // 3. Если нечего переносить — возвращаем нули (и при dryRun, и при реальном).
      if (activeRows.isEmpty && deferredRows.isEmpty) {
        return const TransitionResult(activeMoved: 0, deferredMoved: 0);
      }

      // 4. dryRun: только считаем, БД не пишем.
      if (dryRun) {
        return TransitionResult(
          activeMoved: activeRows.length,
          deferredMoved: deferredRows.length,
        );
      }

      final now = DateTime.now();

      // 5. Активные → queued, открытый период закрыт (как completion).
      for (int i = 0; i < activeRows.length; i++) {
        final obj = activeRows[i];
        final periods = ActivePeriodHelper.parse(obj.activePeriods);
        bool closed = false;
        for (int p = periods.length - 1; p >= 0; p--) {
          if (periods[p].end == null) {
            periods[p] = ActivePeriod(start: periods[p].start, end: now);
            closed = true;
            break;
          }
        }
        // Fallback как в completion: если открытого не было, добавить от startDate.
        if (!closed && obj.startDate != null) {
          periods.add(ActivePeriod(start: obj.startDate!, end: now));
        }
        await (db.update(db.hobbyObjects)
              ..where((t) => t.id.equals(obj.id)))
            .write(HobbyObjectsCompanion(
          status: drift.Value(HobbyObjectStatus.queued),
          createdAt: drift.Value(now.add(Duration(seconds: i))),
          activePeriods: drift.Value(ActivePeriodHelper.toJson(periods)),
          updatedAt: drift.Value(now),
        ));
      }

      // 6. Deferred → queued, active_periods НЕ трогаем (уже закрыты при паузе).
      for (int i = 0; i < deferredRows.length; i++) {
        final obj = deferredRows[i];
        await (db.update(db.hobbyObjects)
              ..where((t) => t.id.equals(obj.id)))
            .write(HobbyObjectsCompanion(
          status: drift.Value(HobbyObjectStatus.queued),
          createdAt: drift.Value(now.add(
            Duration(seconds: activeRows.length + i),
          )),
          updatedAt: drift.Value(now),
        ));
      }

      return TransitionResult(
        activeMoved: activeRows.length,
        deferredMoved: deferredRows.length,
      );
    } catch (e) {
      debugPrint('ModeTransition.rollback error: $e');
      return null;
    }
  }
}

/// Результат отката: сколько объектов перенесено.
class TransitionResult {
  final int activeMoved;
  final int deferredMoved;

  const TransitionResult({
    required this.activeMoved,
    required this.deferredMoved,
  });

  int get total => activeMoved + deferredMoved;
  bool get isEmpty => total == 0;
}