// lib/widgets/object_choice_card.dart
import 'package:flutter/material.dart';
import '../database/app_database.dart';

/// Карточка объекта в списке выбора следующего (Сцена 5).
///
/// Вынесена из next_object_step_widget.dart для соблюдения лимита строк.
class ObjectChoiceCard extends StatelessWidget {
  final HobbyObject object;
  final VoidCallback onTap;

  const ObjectChoiceCard({
    super.key,
    required this.object,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(bottom: 8),
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerLow,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: theme.colorScheme.outlineVariant),
        ),
        child: Row(
          children: [
            Text(object.emoji, style: const TextStyle(fontSize: 36)),
            const SizedBox(width: 12),
            Expanded(child: Text(object.name, style: theme.textTheme.titleMedium)),
            const Icon(Icons.chevron_right),
          ],
        ),
      ),
    );
  }
}