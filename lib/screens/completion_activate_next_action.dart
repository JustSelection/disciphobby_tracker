// lib/screens/completion_activate_next_action.dart
import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../database/app_database.dart';
import '../main.dart';
import '../multitasking/services/multitasking_service.dart';
import '../utils/active_period_helper.dart';

/// Активация следующего объекта из completion-флоу.
///
/// Вынесено из completion_flow_screen._activateNextObject (рефакторинг:
/// лимит 180 строк) + фикс startDate.
///
/// Возвращает:
///   true  — объект активирован (вызывающий делает _closeAndRefresh);
///   false — защита сработала (snackbar показан, экран остаётся
///           на шаге выбора).
Future<bool> activateNextObject({
  required BuildContext context,
  required AppDatabase db,
  required HobbyObject completedObject,
  required HobbyObject nextObj,
}) async {
  // ✅ ЗАЩИТА: в стандартном режиме может быть только один активный.
  // Если active не пуст (например, остался «хвост» от предыдущих
  // экспериментов), не активируем выбранного — показываем snackbar.
  if (!MultitaskingService.isEnabled) {
    final existingActive = await (db.select(db.hobbyObjects)
          ..where((t) =>
              t.categoryId.equals(completedObject.categoryId) &
              t.status.equalsValue(HobbyObjectStatus.active)))
        .get();
    if (existingActive.isNotEmpty) {
      HapticFeedback.mediumImpact();
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'В стандартном режиме может быть только один активный '
              'объект. Завершите текущий или включите многозадачность.',
            ),
            behavior: SnackBarBehavior.floating,
            duration: Duration(seconds: 3),
          ),
        );
      }
      return false;
    }
  }

  final now = DateTime.now();

  // ✅ Открываем новый ActivePeriod при возврате из очереди в активные
  // (таймер растёт после возврата).
  final periods = ActivePeriodHelper.parse(nextObj.activePeriods);
  periods.add(ActivePeriod(start: now, end: null));
  final updatedPeriodsJson = ActivePeriodHelper.toJson(periods);

  await (db.update(db.hobbyObjects)..where((t) => t.id.equals(nextObj.id))).write(
    HobbyObjectsCompanion(
      status: drift.Value(HobbyObjectStatus.active),
      // ✅ startDate НЕ перезаписываем — сохраняем оригинальную дату
      // первой активации (используется в архиве, экспорте, заголовке).
      // Если startDate == null (старые данные) — ставим now.
      startDate: nextObj.startDate == null
          ? drift.Value(now)
          : const drift.Value.absent(),
      activePeriods: drift.Value(updatedPeriodsJson),
      updatedAt: drift.Value(now),
    ),
  );

  return true;
}