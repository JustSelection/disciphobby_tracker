// lib/widgets/deferred_slot_widget.dart
import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../database/app_database.dart';
import '../main.dart';
import '../multitasking/services/multitasking_service.dart';
import '../multitasking/utils/defer_active_picker.dart';
import '../multitasking/widgets/deferred_objects_list.dart';
import '../utils/active_period_helper.dart';
import 'deferred_locked_widget.dart';
import 'deferred_filled_widget.dart';
import 'deferred_empty_unlocked_widget.dart';
import 'deferred_menus.dart';

/// Обёртка слота отложенных объектов (Сцена 3).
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
  Future<void> _moveActiveToDeferred([HobbyObject? explicitObject]) async {
    final obj = explicitObject ??
        (widget.activeObjects.isEmpty ? null : widget.activeObjects.first);
    if (obj == null) return;
    HapticFeedback.mediumImpact();

    final now = DateTime.now();

    String? updatedPeriodsJson = obj.activePeriods;
    if (obj.startDate != null) {
      final periods = ActivePeriodHelper.parse(obj.activePeriods);
      periods.add(ActivePeriod(start: obj.startDate!, end: now));
      updatedPeriodsJson = ActivePeriodHelper.toJson(periods);
    }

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

          // ✅ ЗАЩИТА: в стандартном режиме только один активный.
          // Если active уже есть — возврат из deferred запрещён.
          if (!MultitaskingService.isEnabled &&
              widget.activeObjects.isNotEmpty) {
            HapticFeedback.mediumImpact();
            if (mounted) {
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
            return;
          }

          HapticFeedback.mediumImpact();

          final now = DateTime.now();

          final periods = ActivePeriodHelper.parse(object.activePeriods);
          periods.add(ActivePeriod(start: now, end: null));
          final updatedPeriodsJson = ActivePeriodHelper.toJson(periods);

          await (db.update(db.hobbyObjects)..where((t) => t.id.equals(object.id))).write(
            HobbyObjectsCompanion(
              status: drift.Value(HobbyObjectStatus.active),
              activePeriods: drift.Value(updatedPeriodsJson),
              updatedAt: drift.Value(now),
            ),
          );

          if (mounted) {
            // ✅ Уведомление: сначала обновляем UI, потом показываем snackbar
            // (2 секунды, с очисткой предыдущих — чтобы его не перетёрло).
            widget.onObjectChanged();
            final messenger = ScaffoldMessenger.of(context);
            messenger.clearSnackBars();
            messenger.showSnackBar(
              const SnackBar(
                content: Text('Объект перемещён в активные'),
                behavior: SnackBarBehavior.floating,
                duration: Duration(seconds: 2),
              ),
            );
          }
        },
      ),
    );
  }

  void _showDeferMenu() {
    if (widget.activeObjects.isEmpty) return;
    HapticFeedback.selectionClick();
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => buildDeferActiveObjectMenuContent(
        context: ctx,
        activeObjectName: widget.activeObjects.first.name,
        onConfirmDefer: _moveActiveToDeferred,
      ),
    );
  }

  Future<void> _onDeferActivePressed() async {
    final chosen = await showDeferActivePicker(context, widget.activeObjects);
    if (chosen == null) return;
    await _moveActiveToDeferred(chosen);
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: MultitaskingService.enabled,
      builder: (context, isMultitasking, _) {
        if (widget.completedCount < kDeferredUnlockThreshold) {
          return DeferredLockedWidget(completedCount: widget.completedCount);
        }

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

        if (widget.deferredObjects.isNotEmpty) {
          final first = widget.deferredObjects.first;
          return DeferredFilledWidget(
            deferredObject: first,
            onTap: () => _showDeferredObjectMenu(first),
          );
        }
        return DeferredEmptyUnlockedWidget(
          onTap: widget.activeObjects.isEmpty ? null : _showDeferMenu,
          isActiveAvailable: widget.activeObjects.isNotEmpty,
        );
      },
    );
  }
}