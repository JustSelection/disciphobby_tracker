// lib/widgets/queue_card_widget.dart
import 'package:flutter/material.dart';
import '../database/app_database.dart';
import 'queue_card_context_menu.dart'; // ✅ ВЫНЕСЕНО: bottom sheet с edit/move/delete
import 'queue_object_info_dialog.dart'; // ✅ ВЫНЕСЕНО: диалог-просмотр + активация

/// Карточка объекта в очереди (Сцена 3).
///
/// ✅ ДРОБЛЕНИЕ (шаг 4/4): логика вынесена в модули:
///   - queue_object_info_dialog.dart — тап по карточке (просмотр + активация);
///   - queue_card_context_menu.dart — long-press (edit / move / delete);
///   - queue_card_delete_dialog.dart — подтверждение удаления (вызывается из
///     context menu).
///
/// В этом файле остались: поля, конструктор, build() и две делегирующие
/// обёртки. Поведение 1-в-1, сигнатура класса не менялась.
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

  /// ✅ ДЕЛЕГИРОВАНО: диалог-просмотр + кнопка «Сделать активным».
  /// Логика (счётчик активных, лимит, подтверждение, активация,
  /// SnackBar) — в queue_object_info_dialog.dart.
  void _showInfoPopup(BuildContext context) {
    showQueueObjectInfoDialog(
      context: context,
      object: object,
      onDataChanged: onDataChanged,
    );
  }

  /// ✅ ДЕЛЕГИРОВАНО: bottom sheet (edit / move up / move down / delete).
  /// Логика — в queue_card_context_menu.dart.
  void _showContextMenu(BuildContext context) {
    showQueueCardContextMenu(
      context: context,
      object: object,
      index: index,
      totalItems: totalItems,
      onMoveUp: onMoveUp,
      onMoveDown: onMoveDown,
      onDelete: onDelete,
      onDataChanged: onDataChanged,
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