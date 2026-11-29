// lib/widgets/completion_chooser_screen.dart
import 'package:flutter/material.dart';
import '../database/app_database.dart';
import 'object_choice_card.dart';

/// Экран выбора следующего объекта (шаг 3 completion).
///
/// Вынесен из next_object_step_widget.dart (рефакторинг: лимит 180 строк).
///
/// ✅ ИСПРАВЛЕНО: принимает deferredObjects: List (а не один deferred).
/// В многозадачности deferred может быть N — пользователь может выбрать
/// любой. В стандартном режиме N = 1 (обратная совместимость).
class CompletionChooserScreen extends StatelessWidget {
  final List<HobbyObject> queuedObjects;
  final List<HobbyObject> deferredObjects;
  final ValueChanged<HobbyObject> onObjectTapped;
  final VoidCallback onLeaveEmpty;

  const CompletionChooserScreen({
    super.key,
    required this.queuedObjects,
    required this.deferredObjects,
    required this.onObjectTapped,
    required this.onLeaveEmpty,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Выберите следующий объект',
              style: theme.textTheme.headlineSmall?.copyWith(fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text('Из очереди или отложенного слота',
              style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.outline)),
          const SizedBox(height: 24),
          if (deferredObjects.isNotEmpty) ...[
            Text('Отложенные (${deferredObjects.length})',
                style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.outline)),
            const SizedBox(height: 8),
            ...deferredObjects.map(
              (obj) => ObjectChoiceCard(
                object: obj,
                onTap: () => onObjectTapped(obj),
              ),
            ),
            const SizedBox(height: 16),
          ],
          if (queuedObjects.isNotEmpty) ...[
            Text('Очередь (${queuedObjects.length})',
                style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.outline)),
            const SizedBox(height: 8),
            Expanded(
              child: ListView.builder(
                itemCount: queuedObjects.length,
                itemBuilder: (ctx, i) => ObjectChoiceCard(
                  object: queuedObjects[i],
                  onTap: () => onObjectTapped(queuedObjects[i]),
                ),
              ),
            ),
          ] else
            const Spacer(),
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton(
              onPressed: onLeaveEmpty,
              child: const Text('Оставить категорию пустой'),
            ),
          ),
        ],
      ),
    );
  }
}