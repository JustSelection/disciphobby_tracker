// lib/widgets/queue_card_delete_dialog.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../database/app_database.dart';

/// ✅ ВЫНЕСЕНО из queue_card_widget.dart::_confirmDelete (план дробления).
/// Диалог подтверждения удаления объекта из очереди.
///
/// Параметры:
///   - context — BuildContext для показа диалога;
///   - object  — удаляемый объект (используется имя в тексте);
///   - onDelete — колбэк, вызываемый при подтверждении (реальное удаление
///                выполняет вызывающий код, как и раньше).
///
/// Логика байт-в-байт: тот же AlertDialog, те же кнопки «Отмена» /
/// «Удалить» (FilledButton, красный фон), тот же HapticFeedback.
Future<void> showQueueCardDeleteDialog(
  BuildContext context,
  HobbyObject object,
  VoidCallback onDelete,
) {
  return showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Удалить объект?'),
      content: Text('Объект «${object.name}» будет удален из очереди.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(ctx),
          child: const Text('Отмена'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(backgroundColor: Colors.red),
          onPressed: () {
            Navigator.pop(ctx);
            HapticFeedback.mediumImpact();
            onDelete();
          },
          child: const Text('Удалить'),
        ),
      ],
    ),
  );
}