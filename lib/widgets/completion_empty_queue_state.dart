// lib/widgets/completion_empty_queue_state.dart
import 'package:flutter/material.dart';

/// Пустое состояние шага 3 completion: нет ни очереди, ни deferred.
///
/// Вынесен из next_object_step_widget.dart (рефакторинг: лимит 180 строк).
/// Логика — байт-в-байт (_EmptyQueueState).
class CompletionEmptyQueueState extends StatelessWidget {
  final VoidCallback onAddNew;
  final VoidCallback onLeaveEmpty;

  const CompletionEmptyQueueState({
    super.key,
    required this.onAddNew,
    required this.onLeaveEmpty,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(32.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.explore_outlined, size: 80, color: theme.colorScheme.outline),
          const SizedBox(height: 24),
          Text('Очередь пуста',
              style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Добавьте новый объект или оставьте категорию пустой',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.outline)),
          const SizedBox(height: 32),
          SizedBox(width: double.infinity,
            child: FilledButton.icon(onPressed: onAddNew,
              icon: const Icon(Icons.add),
              label: const Text('Добавить объект сейчас'))),
          const SizedBox(height: 12),
          SizedBox(width: double.infinity,
            child: OutlinedButton(onPressed: onLeaveEmpty,
              child: const Text('Оставить категорию пустой'))),
        ],
      ),
    );
  }
}