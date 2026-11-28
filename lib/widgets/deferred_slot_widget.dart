// lib/widgets/deferred_slot_widget.dart
import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../database/app_database.dart';
import '../main.dart';
import '../multitasking/services/multitasking_service.dart';
import '../multitasking/widgets/deferred_objects_list.dart';
import '../utils/active_period_helper.dart';
import 'deferred_locked_widget.dart';
import 'deferred_filled_widget.dart';
import 'deferred_empty_unlocked_widget.dart';
import 'deferred_menus.dart';

/// Обёртка слота отложенных объектов (Сцена 3).
///
/// Шаг L.2a: принимает СПИСОК отложенных.
/// Шаг L.2b-2: принимает СПИСОК активных — для меню «какой отложить»
/// при N > 1 и для откладывания при непустом deferred.
class DeferredSlotWidget extends StatefulWidget {
  final List<HobbyObject> deferredObjects;
  final List<HobbyObject> activeObjects;
  final int completedCount;
  final int categoryId;
  final VoidCallback onObjectChanged;

  const DeferredSlotWidget({
    super.key,
    required this.deferredObjects,
    required this.activeObjects,
    required this.completedCount,
    required this.categoryId,
    required this.onObjectChanged,
  });

  @override
  State<DeferredSlotWidget> createState() => _DeferredSlotWidgetState();
}

class _DeferredSlotWidgetState extends State<DeferredSlotWidget> {
  // ✅ Сохраняем активный период в историю перед переходом в отложенные.
  // explicitObject — для многозадачности (отложить конкретный активный
  // из N), в старом режиме вызывается без аргумента → activeObjects.first.
  Future<void> _moveActiveToDeferred([HobbyObject? explicitObject]) async {
    final obj = explicitObject ??
        (widget.activeObjects.isEmpty ? null : widget.activeObjects.first);
    if (obj == null) return;
    HapticFeedback.mediumImpact();

    final now = DateTime.now();

    // 1. Сохраняем завершившийся активный период в историю
    String? updatedPeriodsJson = obj.activePeriods;
    if (obj.startDate != null) {
      final periods = ActivePeriodHelper.parse(obj.activePeriods);
      periods.add(ActivePeriod(start: obj.startDate!, end: now));
      updatedPeriodsJson = ActivePeriodHelper.toJson(periods);
    }

    // 2. Обновляем статус, устанавливаем новую startDate для таймера отложенных
    // и сохраняем обновленную историю периодов
    await (db.update(db.hobbyObjects)..where((t) => t.id.equals(obj.id))).write(
      HobbyObjectsCompanion(
        status: drift.Value(HobbyObjectStatus.deferred),
        startDate: drift.Value(now),
        activePeriods: drift.Value(updatedPeriodsJson),
        updatedAt: drift.Value(now),
      ),
    );

    if (mounted) widget.onObjectChanged();
  }

  // ✅ Принимает объект: в многозадачности из DeferredObjectsList приходит
  // конкретный; в старом режиме — deferredObjects.first.
  void _showDeferredObjectMenu(HobbyObject object) {
    HapticFeedback.selectionClick();
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => buildDeferredObjectMenuContent(
        context: ctx,
        objectName: object.name,
        onMakeActive: () async {
          Navigator.of(ctx).pop();
          HapticFeedback.mediumImpact();

          final now = DateTime.now();

          final periods = ActivePeriodHelper.parse(object.activePeriods);
          periods.add(ActivePeriod(start: now, end: null));
          final updatedPeriodsJson = ActivePeriodHelper.toJson(periods);

          // ✅ НЕ МЕНЯЕМ startDate — сохраняем оригинальную дату первой активации
          await (db.update(db.hobbyObjects)..where((t) => t.id.equals(object.id))).write(
            HobbyObjectsCompanion(
              status: drift.Value(HobbyObjectStatus.active),
              activePeriods: drift.Value(updatedPeriodsJson),
              updatedAt: drift.Value(now),
            ),
          );

          if (mounted) {
            widget.onObjectChanged();
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Объект перемещен в активные'),
                duration: Duration(seconds: 1),
              ),
            );
          }
        },
      ),
    );
  }

  /// Нажатие «Отложить активный».
  /// - 0 активных → ничего (кнопка не должна быть доступна);
  /// - 1 активный → сразу откладываем;
  /// - N активных → диалог выбора.
  Future<void> _onDeferActivePressed() async {
    if (widget.activeObjects.isEmpty) return;
    HapticFeedback.selectionClick();

    if (widget.activeObjects.length == 1) {
      await _moveActiveToDeferred(widget.activeObjects.first);
      return;
    }

    // N > 1 — выбор, какой отложить.
    final chosen = await showModalBottomSheet<HobbyObject>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(
              width: 40, height: 4,
              decoration: BoxDecoration(
                color: Theme.of(ctx).colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const SizedBox(height: 16),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                'Какой объект отложить?',
                style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
            const SizedBox(height: 8),
            ...widget.activeObjects.map(
              (obj) => ListTile(
                leading: Text(obj.emoji, style: const TextStyle(fontSize: 28)),
                title: Text(obj.name),
                onTap: () => Navigator.pop(ctx, obj),
              ),
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );

    if (chosen != null) {
      await _moveActiveToDeferred(chosen);
    }
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: MultitaskingService.enabled,
      builder: (context, isMultitasking, _) {
        if (widget.completedCount < kDeferredUnlockThreshold) {
          return DeferredLockedWidget(completedCount: widget.completedCount);
        }

        // Многозадачность: список отложенных (все N) + кнопка «Отложить активный»
        // внизу списка (даже если deferred не пуст — L.2b-2 закрывает п.4).
        if (isMultitasking) {
          return DeferredObjectsList(
            deferredObjects: widget.deferredObjects,
            completedCount: widget.completedCount,
            onTapObject: _showDeferredObjectMenu,
            onDeferActive: widget.activeObjects.isEmpty
                ? null
                : _onDeferActivePressed,
          );
        }

        // Старое поведение (по умолчанию и при isEnabled == false):
        // только первый deferredObject, кнопка «Отложить» — только в пустом слоте.
        if (widget.deferredObjects.isNotEmpty) {
          final first = widget.deferredObjects.first;
          return DeferredFilledWidget(
            deferredObject: first,
            onTap: () => _showDeferredObjectMenu(first),
          );
        }
        return DeferredEmptyUnlockedWidget(
          onTap: widget.activeObjects.isEmpty ? null : _onDeferActivePressed,
          isActiveAvailable: widget.activeObjects.isNotEmpty,
        );
      },
    );
  }
}