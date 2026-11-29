// lib/widgets/next_object_step_widget.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../database/app_database.dart';
import 'completion_chooser_screen.dart';
import 'completion_empty_queue_state.dart';
import 'completion_success_screen.dart';

/// Шаг 3 ритуала завершения: Экран успеха и выбора следующего объекта (Сцена 5).
///
/// Рефакторинг: _ChooserScreen → CompletionChooserScreen,
/// _EmptyQueueState → CompletionEmptyQueueState (лимит 180 строк).
///
/// ✅ deferredObject → deferredObjects: List. В многозадачности N
/// отложенных, пользователь может выбрать любой. В стандартном режиме
/// список из 1 (обратная совместимость).
class NextObjectStepWidget extends StatefulWidget {
  final HobbyObject completedObject;
  final List<HobbyObject> queuedObjects;
  final List<HobbyObject> deferredObjects;
  final ValueChanged<HobbyObject> onObjectSelected;
  final VoidCallback onAddNewObject;
  final VoidCallback onLeaveEmpty;

  const NextObjectStepWidget({
    super.key,
    required this.completedObject,
    required this.queuedObjects,
    required this.deferredObjects,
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
  void dispose() {
    _successController.dispose();
    super.dispose();
  }

  void _onObjectTapped(HobbyObject obj) {
    HapticFeedback.mediumImpact();
    widget.onObjectSelected(obj);
  }

  bool get _hasAnyNextObject =>
      widget.queuedObjects.isNotEmpty || widget.deferredObjects.isNotEmpty;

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
      return CompletionEmptyQueueState(
        onAddNew: widget.onAddNewObject,
        onLeaveEmpty: widget.onLeaveEmpty,
      );
    }
    return CompletionChooserScreen(
      queuedObjects: widget.queuedObjects,
      deferredObjects: widget.deferredObjects,
      onObjectTapped: _onObjectTapped,
      onLeaveEmpty: widget.onLeaveEmpty,
    );
  }
}