// lib/widgets/next_object_step_widget.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../database/app_database.dart';
import 'completion_success_screen.dart';
import 'object_choice_card.dart';

/// Шаг 3 ритуала завершения: Экран успеха и выбора следующего объекта (Сцена 5).
class NextObjectStepWidget extends StatefulWidget {
  final HobbyObject completedObject;
  final List<HobbyObject> queuedObjects;
  final HobbyObject? deferredObject;
  final ValueChanged<HobbyObject> onObjectSelected;
  final VoidCallback onAddNewObject;
  final VoidCallback onLeaveEmpty;

  const NextObjectStepWidget({
    super.key,
    required this.completedObject,
    required this.queuedObjects,
    required this.deferredObject,
    required this.onObjectSelected,
    required this.onAddNewObject,
    required this.onLeaveEmpty,
  });

  @override
  State<NextObjectStepWidget> createState() => _NextObjectStepWidgetState();
}

class _NextObjectStepWidgetState extends State<NextObjectStepWidget>
    with SingleTickerProviderStateMixin {
  late final AnimationController _successController;
  bool _showChooser = false;

  @override
  void initState() {
    super.initState();
    _successController = AnimationController(
        vsync: this, duration: const Duration(milliseconds: 1500))..forward();
    Future.delayed(const Duration(milliseconds: 1500), () {
      if (mounted) setState(() => _showChooser = true);
    });
  }

  @override
  void dispose() { _successController.dispose(); super.dispose(); }

  void _onObjectTapped(HobbyObject obj) { HapticFeedback.mediumImpact(); widget.onObjectSelected(obj); }

  bool get _hasAnyNextObject =>
      widget.queuedObjects.isNotEmpty || widget.deferredObject != null;

  @override
  Widget build(BuildContext context) {
    if (!_showChooser) {
      return CompletionSuccessScreen(
        controller: _successController,
        emoji: widget.completedObject.emoji,
        name: widget.completedObject.name,
      );
    }
    if (!_hasAnyNextObject) {
      return _EmptyQueueState(
        onAddNew: widget.onAddNewObject,
        onLeaveEmpty: widget.onLeaveEmpty,
      );
    }
    return _ChooserScreen(
      queuedObjects: widget.queuedObjects,
      deferredObject: widget.deferredObject,
      onObjectTapped: _onObjectTapped,
      onLeaveEmpty: widget.onLeaveEmpty,
    );
  }
}

class _ChooserScreen extends StatelessWidget {
  final List<HobbyObject> queuedObjects;
  final HobbyObject? deferredObject;
  final ValueChanged<HobbyObject> onObjectTapped;
  final VoidCallback onLeaveEmpty;

  const _ChooserScreen({
    required this.queuedObjects,
    required this.deferredObject,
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
          if (deferredObject != null) ...[
            Text('Отложенный слот',
                style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.outline)),
            const SizedBox(height: 8),
            ObjectChoiceCard(
              object: deferredObject!,
              onTap: () => onObjectTapped(deferredObject!),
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

class _EmptyQueueState extends StatelessWidget {
  final VoidCallback onAddNew;
  final VoidCallback onLeaveEmpty;
  const _EmptyQueueState({required this.onAddNew, required this.onLeaveEmpty});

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