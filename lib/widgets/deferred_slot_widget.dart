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
///   - MultitaskingService.isEnabled == true → DeferredObjectsList со всеми N;
///   - isEnabled == false → только первый (старое поведение «1 deferred»).
class DeferredSlotWidget extends StatefulWidget {
  final List<HobbyObject> deferredObjects;
  final HobbyObject? activeObject;
  final int completedCount;
  final int categoryId;
  final VoidCallback onObjectChanged;

  const DeferredSlotWidget({
    super.key,
    required this.deferredObjects,
    required this.activeObject,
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
  // из N), в старом режиме вызывается без аргумента → widget.activeObject.
  Future<void> _moveActiveToDeferred([HobbyObject? explicitObject]) async {
    final obj = explicitObject ?? widget.activeObject;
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
        startDate: drift.Value(now), // Таймер отложенных (142 дня) начинается с этого момента
        activePeriods: drift.Value(updatedPeriodsJson),
        updatedAt: drift.Value(now),
      ),
    );

    if (mounted) widget.onObjectChanged();
  }

  // ✅ Принимает объект: в многозадачности из DeferredObjectsList приходит
  // конкретный; в старом режиме — widget.deferredObjects.first.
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

          // ✅ ДОБАВЛЯЕМ новый активный период в историю (start = now, end = null)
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

  void _showDeferMenu() {
    HapticFeedback.selectionClick();
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => buildDeferActiveObjectMenuContent(
        context: ctx,
        activeObjectName: widget.activeObject!.name,
        onConfirmDefer: _moveActiveToDeferred,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: MultitaskingService.enabled,
      builder: (context, isMultitasking, _) {
        if (widget.completedCount < kDeferredUnlockThreshold) {
          return DeferredLockedWidget(completedCount: widget.completedCount);
        }

        // Многозадачность: список отложенных (все N).
        if (isMultitasking && widget.deferredObjects.isNotEmpty) {
          return DeferredObjectsList(
            deferredObjects: widget.deferredObjects,
            completedCount: widget.completedCount,
            onTapObject: _showDeferredObjectMenu,
          );
        }

        // Старое поведение (по умолчанию и при isEnabled == false):
        // только первый deferredObject.
        if (widget.deferredObjects.isNotEmpty) {
          final first = widget.deferredObjects.first;
          return DeferredFilledWidget(
            deferredObject: first,
            onTap: () => _showDeferredObjectMenu(first),
          );
        }
        return DeferredEmptyUnlockedWidget(
          onTap: widget.activeObject != null ? _showDeferMenu : null,
          isActiveAvailable: widget.activeObject != null,
        );
      },
    );
  }
}