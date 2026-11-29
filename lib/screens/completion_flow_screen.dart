// lib/screens/completion_flow_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../database/app_database.dart';
import '../main.dart';
import '../repositories/hobby_object_repository.dart';
import '../repositories/note_repository.dart';
import '../widgets/review_step_widget.dart';
import '../widgets/rating_step_widget.dart';
import '../widgets/next_object_step_widget.dart';
import 'completion_activate_next_action.dart';
import 'completion_finish_action.dart';

/// Многошаговый экран завершения объекта (Сцена 5).
///
/// Рефакторинг: логика завершения и активации следующего вынесена:
///   - completion_finish_action.dart (finishObjectAndRate);
///   - completion_activate_next_action.dart (activateNextObject).
///
/// ✅ ИСПРАВЛЕНО: _deferredObject (одиночный) → _deferredObjects (список).
/// В многозадачности deferred может быть N — пользователь может выбрать
/// любой в шаге 3. В стандартном режиме N = 1 (обратная совместимость).
class CompletionFlowScreen extends StatefulWidget {
  final HobbyObject object;
  final VoidCallback onCompleted;
  const CompletionFlowScreen({super.key, required this.object, required this.onCompleted});

  @override
  State<CompletionFlowScreen> createState() => _CompletionFlowScreenState();
}

class _CompletionFlowScreenState extends State<CompletionFlowScreen> {
  int _currentStep = 1;
  String _reviewText = '';
  int? _rating;
  List<Note> _notes = [];
  List<HobbyObject> _queuedObjects = [];
  List<HobbyObject> _deferredObjects = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    final noteRepo = NoteRepository(db);
    final objRepo = HobbyObjectRepository(db);
    final notes = await noteRepo.getNotesByObjectId(widget.object.id);
    final queued = await objRepo.getObjectsByStatus(widget.object.categoryId, HobbyObjectStatus.queued);
    final deferredList = await objRepo.getObjectsByStatus(widget.object.categoryId, HobbyObjectStatus.deferred);

    // Согласуем порядок с экраном категории: очередь — FIFO (старые сверху,
    // новые в конце). Репозиторий отдаёт DESC; локальная сортировка не
    // затрагивает данные и не влияет на backup_service.
    queued.sort((a, b) => a.createdAt.compareTo(b.createdAt));

    if (mounted) {
      setState(() {
        _notes = notes;
        _queuedObjects = queued;
        // ✅ Все отложенные (в многозадачности N, в стандартном — 1).
        _deferredObjects = deferredList;
        _isLoading = false;
      });
    }
  }

  void _nextStep() {
    HapticFeedback.mediumImpact();
    setState(() => _currentStep++);
  }

  void _prevStep() {
    HapticFeedback.selectionClick();
    setState(() => _currentStep--);
  }

  Future<void> _finishAndRate() async {
    if (_rating == null) return;
    HapticFeedback.mediumImpact();

    await finishObjectAndRate(
      db: db,
      object: widget.object,
      reviewText: _reviewText,
      rating: _rating!,
    );

    if (mounted) setState(() => _currentStep = 3);
  }

  void _closeAndRefresh() {
    if (mounted) {
      Navigator.pop(context);
    }
    widget.onCompleted();
  }

  Future<void> _activateNextObject(HobbyObject nextObj) async {
    final activated = await activateNextObject(
      context: context,
      db: db,
      completedObject: widget.object,
      nextObj: nextObj,
    );
    if (activated) _closeAndRefresh();
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) return const Scaffold(body: Center(child: CircularProgressIndicator()));

    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.object.emoji} ${widget.object.name}'),
        leading: _currentStep > 1 && _currentStep < 3
            ? IconButton(icon: const Icon(Icons.arrow_back), onPressed: _prevStep)
            : null,
      ),
      body: IndexedStack(
        index: _currentStep - 1,
        children: [
          ReviewStepWidget(
            object: widget.object,
            notes: _notes,
            reviewText: _reviewText,
            onReviewChanged: (val) => setState(() => _reviewText = val),
            onNext: _nextStep,
          ),
          RatingStepWidget(
            rating: _rating,
            onRatingChanged: (val) => setState(() => _rating = val),
            onFinish: _finishAndRate,
          ),
          NextObjectStepWidget(
            completedObject: widget.object,
            queuedObjects: _queuedObjects,
            deferredObjects: _deferredObjects,
            onObjectSelected: _activateNextObject,
            onAddNewObject: _closeAndRefresh,
            onLeaveEmpty: _closeAndRefresh,
          ),
        ],
      ),
    );
  }
}