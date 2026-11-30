// lib/widgets/queue_card_context_menu.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../database/app_database.dart';
import 'edit_queue_object_dialog.dart';
import 'queue_card_delete_dialog.dart';

/// ✅ ВЫНЕСЕНО из queue_card_widget.dart::_showContextMenu (план дробления).
/// Bottom sheet с контекстным меню объекта в очереди:
///   - Редактировать (открывает edit_queue_object_dialog);
///   - Переместить вверх / вниз (disabled на краях);
///   - Удалить (открывает queue_card_delete_dialog).
///
/// Логика байт-в-байт: тот же bottom sheet (скругление 20 сверху,
/// SafeArea, полоска-«ручка»), те же тексты, иконки, цвета, условия
/// enabled, HapticFeedback.
Future<void> showQueueCardContextMenu({
  required BuildContext context,
  required HobbyObject object,
  required int index,
  required int totalItems,
  required VoidCallback onMoveUp,
  required VoidCallback onMoveDown,
  required VoidCallback onDelete,
  required VoidCallback onDataChanged,
}) {
  HapticFeedback.selectionClick();
  return showModalBottomSheet<void>(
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
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Theme.of(ctx).colorScheme.outlineVariant,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          ListTile(
            leading: const Icon(Icons.edit, color: Colors.blue),
            title: const Text(
              'Редактировать',
              style: TextStyle(color: Colors.blue, fontWeight: FontWeight.w600),
            ),
            onTap: () {
              Navigator.pop(ctx);
              showEditQueueObjectDialog(context, object, onDataChanged);
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: Icon(
              Icons.arrow_upward,
              color: index > 0 ? null : Theme.of(ctx).colorScheme.outline,
            ),
            title: Text(
              'Переместить вверх',
              style: TextStyle(
                color: index > 0 ? null : Theme.of(ctx).colorScheme.outline,
              ),
            ),
            enabled: index > 0,
            onTap: () {
              Navigator.pop(ctx);
              HapticFeedback.mediumImpact();
              onMoveUp();
            },
          ),
          ListTile(
            leading: Icon(
              Icons.arrow_downward,
              color: index < totalItems - 1
                  ? null
                  : Theme.of(ctx).colorScheme.outline,
            ),
            title: Text(
              'Переместить вниз',
              style: TextStyle(
                color: index < totalItems - 1
                    ? null
                    : Theme.of(ctx).colorScheme.outline,
              ),
            ),
            enabled: index < totalItems - 1,
            onTap: () {
              Navigator.pop(ctx);
              HapticFeedback.mediumImpact();
              onMoveDown();
            },
          ),
          const Divider(height: 1),
          ListTile(
            leading: const Icon(Icons.delete, color: Colors.red),
            title: const Text('Удалить', style: TextStyle(color: Colors.red)),
            onTap: () {
              Navigator.pop(ctx);
              // ✅ Подключён delete-диалог из шага 1.
              showQueueCardDeleteDialog(context, object, onDelete);
            },
          ),
          const SizedBox(height: 8),
        ],
      ),
    ),
  );
}