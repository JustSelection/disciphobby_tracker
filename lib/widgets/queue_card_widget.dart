// lib/widgets/queue_card_widget.dart
import 'package:drift/drift.dart' as drift; // ✅ ДОБАВЛЕНО: HobbyObjectsCompanion, Value
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../database/app_database.dart';
import '../main.dart'; // ✅ ДОБАВЛЕНО: db
import '../multitasking/models/multitasking_limits.dart'; // ✅ ДОБАВЛЕНО: лимит 100
import '../multitasking/services/multitasking_service.dart'; // ✅ ДОБАВЛЕНО: isEnabled
import '../utils/active_period_helper.dart'; // ✅ ДОБАВЛЕНО: ActivePeriod
import 'edit_queue_object_dialog.dart';

class QueueCardWidget extends StatelessWidget {
  final HobbyObject object;
  final int index;
  final int totalItems;
  final VoidCallback onMoveUp;
  final VoidCallback onMoveDown;
  final VoidCallback onDelete;
  final VoidCallback onDataChanged;

  /// Кастомный drag-handle (например, обёртка из QueueDragDropItem).
  /// Если null — рисуется стандартная иконка Icons.drag_handle.
  final Widget? dragHandle;

  const QueueCardWidget({
    super.key,
    required this.object,
    required this.index,
    required this.totalItems,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.onDelete,
    required this.onDataChanged,
    this.dragHandle,
  });

  /// ✅ ИЗМЕНЕНО: async — перед открытием диалога считаем активных
  /// в категории, чтобы кнопка «Сделать активным» сразу отрисовалась
  /// в правильном состоянии (disabled / enabled), без мигания.
  Future<void> _showInfoPopup(BuildContext context) async {
    HapticFeedback.selectionClick();

    // Лимит активных: в multitasking — MultitaskingLimits.maxActiveObjects,
    // в стандартном режиме — 1 (как и во всём проекте: см. защиту в
    // deferred_slot_widget и completion_flow_screen).
    final isMultitasking = MultitaskingService.isEnabled;
    final limit = isMultitasking ? MultitaskingLimits.maxActiveObjects : 1;

    final activeCount = await _countActiveInCategory();
    if (!context.mounted) return;

    final canActivate = activeCount < limit;

    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(object.emoji, style: const TextStyle(fontSize: 64)),
            const SizedBox(height: 16),
            Text(
              object.name,
              style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
              textAlign: TextAlign.center,
              maxLines: 3,
              overflow: TextOverflow.ellipsis,
            ),
            const SizedBox(height: 8),
            Text('В очереди на выполнение',
                style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(color: Theme.of(ctx).colorScheme.outline)),
          ],
        ),
        actions: [
          // ✅ НОВОЕ: кнопка «Сделать активным».
          // disabled — если лимит достигнут (1 в стандартном, 100 в multitasking).
          TextButton(
            onPressed: canActivate ? () => _confirmActivate(ctx) : null,
            child: const Text('Сделать активным'),
          ),
          // Байт-в-байт: старая кнопка «Понятно».
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Понятно')),
        ],
      ),
    );
  }

  /// ✅ НОВОЕ: количество активных в категории объекта.
  /// selectOnly + count — без загрузки строк, без схемы/репо/бэкапа.
  Future<int> _countActiveInCategory() async {
    final count = db.hobbyObjects.id.count();
    final query = db.selectOnly(db.hobbyObjects)
      ..addColumns([count])
      ..where(db.hobbyObjects.categoryId.equals(object.categoryId) &
          db.hobbyObjects.status.equalsValue(HobbyObjectStatus.active));
    final row = await query.getSingle();
    return row.read(count) ?? 0;
  }

  /// ✅ НОВОЕ: подтверждение + активация.
  /// Активация — 1-в-1 по паттерну active_object_block._onChooseFromQueue:
  /// открываем новый ActivePeriod, status=active, startDate только если null
  /// (сохраняем дату ПЕРВОЙ активации для архива/экспорта).
  Future<void> _confirmActivate(BuildContext dialogContext) async {
    final confirmed = await showDialog<bool>(
      context: dialogContext,
      builder: (c) => AlertDialog(
        title: const Text('Вы уверены?'),
        content: Text('Объект «${object.name}» станет активным.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(c, false),
            child: const Text('Не добавлять'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(c, true),
            child: const Text('Добавить'),
          ),
        ],
      ),
    );

    if (confirmed != true || !dialogContext.mounted) return;

    // Закрываем диалог-просмотр перед записью в БД.
    Navigator.pop(dialogContext);

    HapticFeedback.mediumImpact();
    final now = DateTime.now();
    final periods = ActivePeriodHelper.parse(object.activePeriods);
    periods.add(ActivePeriod(start: now, end: null));
    final updatedPeriodsJson = ActivePeriodHelper.toJson(periods);

    await (db.update(db.hobbyObjects)..where((t) => t.id.equals(object.id))).write(
      HobbyObjectsCompanion(
        status: drift.Value(HobbyObjectStatus.active),
        // startDate: только если null (старые данные). Иначе absent —
        // сохраняем дату первой активации.
        startDate: object.startDate == null
            ? drift.Value(now)
            : const drift.Value.absent(),
        activePeriods: drift.Value(updatedPeriodsJson),
        updatedAt: drift.Value(now),
      ),
    );

    // Обновляем список (очередь перестроится, карточка уйдёт).
    onDataChanged();

    // ✅ SnackBar — как в deferred_slot_widget (текст переиспользован).
    if (dialogContext.mounted) {
      final messenger = ScaffoldMessenger.of(dialogContext);
      messenger.clearSnackBars();
      messenger.showSnackBar(
        const SnackBar(
          content: Text('Объект перемещён в активные'),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _showContextMenu(BuildContext context) {
    HapticFeedback.selectionClick();
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(height: 8),
            Container(width: 40, height: 4, decoration: BoxDecoration(color: Theme.of(ctx).colorScheme.outlineVariant, borderRadius: BorderRadius.circular(2))),
            const SizedBox(height: 16),
            ListTile(
              leading: const Icon(Icons.edit, color: Colors.blue),
              title: const Text('Редактировать', style: TextStyle(color: Colors.blue, fontWeight: FontWeight.w600)),
              onTap: () {
                Navigator.pop(ctx);
                showEditQueueObjectDialog(context, object, onDataChanged);
              },
            ),
            const Divider(height: 1),
            ListTile(
              leading: Icon(Icons.arrow_upward, color: index > 0 ? null : Theme.of(ctx).colorScheme.outline),
              title: Text('Переместить вверх', style: TextStyle(color: index > 0 ? null : Theme.of(ctx).colorScheme.outline)),
              enabled: index > 0,
              onTap: () { Navigator.pop(ctx); HapticFeedback.mediumImpact(); onMoveUp(); },
            ),
            ListTile(
              leading: Icon(Icons.arrow_downward, color: index < totalItems - 1 ? null : Theme.of(ctx).colorScheme.outline),
              title: Text('Переместить вниз', style: TextStyle(color: index < totalItems - 1 ? null : Theme.of(ctx).colorScheme.outline)),
              enabled: index < totalItems - 1,
              onTap: () { Navigator.pop(ctx); HapticFeedback.mediumImpact(); onMoveDown(); },
            ),
            const Divider(height: 1),
            ListTile(
              leading: const Icon(Icons.delete, color: Colors.red),
              title: const Text('Удалить', style: TextStyle(color: Colors.red)),
              onTap: () {
                Navigator.pop(ctx);
                _confirmDelete(context);
              },
            ),
            const SizedBox(height: 8),
          ],
        ),
      ),
    );
  }

  void _confirmDelete(BuildContext context) {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Удалить объект?'),
        content: Text('Объект «${object.name}» будет удален из очереди.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Отмена')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () { Navigator.pop(ctx); HapticFeedback.mediumImpact(); onDelete(); },
            child: const Text('Удалить'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: () => _showInfoPopup(context),
      onLongPress: () => _showContextMenu(context),
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: theme.colorScheme.outlineVariant, width: 1),
        ),
        child: Row(
          children: [
            Text(object.emoji, style: const TextStyle(fontSize: 32)),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                object.name,
                style: theme.textTheme.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ),
            dragHandle ?? Icon(Icons.drag_handle, color: theme.colorScheme.outline, size: 20),
          ],
        ),
      ),
    );
  }
}