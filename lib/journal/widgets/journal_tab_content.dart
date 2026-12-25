// lib/journal/widgets/journal_tab_content.dart
import 'dart:async';
import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter/material.dart';
import '../../database/app_database.dart';
import '../models/journal_toolbar_types.dart';
import '../services/journal_repository.dart';
import '../services/journal_tab_handlers.dart';
import '../utils/journal_tab_helpers.dart';
import 'journal_tab_shell.dart';
import 'journal_tab_ui_actions.dart';

/// ✅ НОВОЕ: контроллер состояния таба «Журнал» (спека разд. 3, B).
///
/// Держит всё UI-состояние (поиск, сорт, вид, фильтр, раздел, сохранённые
/// виды, свёрнутости) + 2 подписки на drift-потоки. Открытие шитов
/// делегирует родителю (6 колбэков наружу — см. поля). Внутри — только
/// toggleCompleted и reorder (через `JournalTabHandlers`), диалог
/// «Сохранить вид» (через `JournalTabUiActions.saveViewDialog`).
///
/// SnackBar «Всё закрыто, чистая голова ✓»: детектится по переходу
/// «открытых задач было > 0 → стало 0» в `_onNotesEmit`. Post-frame,
/// с `mounted`-guard. Для архивных объектов не показывается.
///
/// `onStartSelection` (bulk) — не передаётся (фаза 2), кнопка скрыта.
class JournalTabContent extends StatefulWidget {
  final AppDatabase db;
  final int objectId;
  final bool isArchived;

  // Колбэки наружу — родитель (22/23) открывает шиты.
  final VoidCallback onNewNote;
  final ValueChanged<JournalSection> onAddNoteToSection;
  final ValueChanged<JournalNote> onNoteTap;
  final ValueChanged<JournalNote> onNoteMore;
  final VoidCallback onNewSection;
  final VoidCallback onManageSections;

  const JournalTabContent({
    super.key,
    required this.db,
    required this.objectId,
    this.isArchived = false,
    required this.onNewNote,
    required this.onAddNoteToSection,
    required this.onNoteTap,
    required this.onNoteMore,
    required this.onNewSection,
    required this.onManageSections,
  });

  @override
  State<JournalTabContent> createState() => _JournalTabContentState();
}

class _JournalTabContentState extends State<JournalTabContent> {
  late final JournalRepository _repo;
  late final JournalTabHandlers _handlers;
  StreamSubscription<List<JournalSection>>? _sectionsSub;
  StreamSubscription<List<JournalNote>>? _notesSub;
  List<JournalSection>? _sections;
  List<JournalNote>? _notes;
  int _prevOpenCount = 0;

  String _searchQuery = '';
  JournalSortOption _sort = JournalSortOption.manual;
  JournalViewMode _viewMode = JournalViewMode.sections;
  JournalFilter _filter = JournalFilter.all;
  int? _selectedSectionId;
  String? _activeSavedViewId;
  final List<JournalSavedView> _savedViews = [];
  final Set<int> _collapsedSectionIds = {};
  bool _continueCollapsed = false;

  @override
  void initState() {
    super.initState();
    _repo = JournalRepository(widget.db);
    _handlers = JournalTabHandlers(_repo);
    _sectionsSub = (widget.db.select(widget.db.journalSections)
          ..where((t) => t.objectId.equals(widget.objectId))
          ..orderBy([
            (t) => OrderingTerm(expression: t.order),
            (t) => OrderingTerm(expression: t.createdAt),
          ]))
        .watch()
        .listen(_onSectionsEmit);
    _notesSub = (widget.db.select(widget.db.journalNotes)
          ..where((t) => t.objectId.equals(widget.objectId)))
        .watch()
        .listen(_onNotesEmit);
  }

  /// Очищает невалидные id при изменении разделов (удалён раздел).
  void _onSectionsEmit(List<JournalSection> v) {
    if (!mounted) return;
    setState(() {
      _sections = v;
      if (_selectedSectionId != null &&
          !v.any((s) => s.id == _selectedSectionId)) {
        _selectedSectionId = null;
      }
      _collapsedSectionIds.removeWhere((id) => !v.any((s) => s.id == id));
    });
  }

  /// Обновляет заметки + детектит «Всё закрыто» → SnackBar.
  void _onNotesEmit(List<JournalNote> v) {
    if (!mounted) return;
    final open = JournalTabHelpers.openTasks(v).length;
    final prev = _prevOpenCount;
    _prevOpenCount = open;
    setState(() => _notes = v);
    if (prev > 0 && open == 0 && !widget.isArchived) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(const SnackBar(
          content: Text('Всё закрыто, чистая голова ✓'),
          duration: Duration(seconds: 2),
        ));
      });
    }
  }

  @override
  void dispose() {
    _sectionsSub?.cancel();
    _notesSub?.cancel();
    super.dispose();
  }

  void _clearActiveView() {
    if (_activeSavedViewId != null) _activeSavedViewId = null;
  }

  void _onSearchChanged(String v) => setState(() { _searchQuery = v; _clearActiveView(); });
  void _onSortChanged(JournalSortOption v) => setState(() { _sort = v; _clearActiveView(); });
  void _onViewModeChanged(JournalViewMode v) => setState(() { _viewMode = v; _clearActiveView(); });
  void _onFilterChanged(JournalFilter v) => setState(() { _filter = v; _clearActiveView(); });
  void _onSectionSelected(int? v) => setState(() { _selectedSectionId = v; _clearActiveView(); });
  void _onToggleSectionCollapsed(int id, bool c) => setState(() {
    if (c) { _collapsedSectionIds.add(id); } else { _collapsedSectionIds.remove(id); }
  });
  void _onContinueToggle() => setState(() => _continueCollapsed = !_continueCollapsed);
  void _onSavedViewSelected(JournalSavedView v) => setState(() {
    _filter = v.filter; _sort = v.sort; _viewMode = v.view;
    _selectedSectionId = v.sectionId; _searchQuery = v.query;
    _activeSavedViewId = v.id;
  });
  void _onDeleteSavedView(String id) => setState(() {
    _savedViews.removeWhere((x) => x.id == id);
    if (_activeSavedViewId == id) _activeSavedViewId = null;
  });
  void _onResetFilters() => setState(() {
    _searchQuery = ''; _filter = JournalFilter.all;
    _selectedSectionId = null; _activeSavedViewId = null;
  });

  Future<void> _onSaveView() async {
    final v = await JournalTabUiActions.saveViewDialog(
      context,
      filter: _filter, sort: _sort, view: _viewMode,
      sectionId: _selectedSectionId, query: _searchQuery,
    );
    if (v != null && mounted) setState(() => _savedViews.add(v));
  }

  Future<void> _onCheckboxToggle(JournalNote n, bool v) =>
      _handlers.toggleCompleted(n.id, v);

  Future<void> _onReorder(int sid, int old, int neu) =>
      JournalTabUiActions.reorder(
        handlers: _handlers,
        allNotes: _notes ?? const <JournalNote>[],
        sectionId: sid, oldIndex: old, newIndex: neu,
      );

  @override
  Widget build(BuildContext context) {
    return JournalTabShell(
      sections: _sections ?? const <JournalSection>[],
      notes: _notes ?? const <JournalNote>[],
      isArchived: widget.isArchived,
      searchQuery: _searchQuery,
      sort: _sort,
      viewMode: _viewMode,
      filter: _filter,
      selectedSectionId: _selectedSectionId,
      activeSavedViewId: _activeSavedViewId,
      savedViews: _savedViews,
      collapsedSectionIds: _collapsedSectionIds,
      continueCollapsed: _continueCollapsed,
      onSearchChanged: _onSearchChanged,
      onSortChanged: _onSortChanged,
      onViewModeChanged: _onViewModeChanged,
      onFilterChanged: _onFilterChanged,
      onSectionSelected: _onSectionSelected,
      onSavedViewSelected: _onSavedViewSelected,
      onDeleteSavedView: _onDeleteSavedView,
      onSaveViewPressed: _onSaveView,
      onAddSection: widget.onNewSection,
      onManageSections: widget.onManageSections,
      onToggleSectionCollapsed: _onToggleSectionCollapsed,
      onAddNote: widget.onAddNoteToSection,
      onNoteTap: widget.onNoteTap,
      onNoteMore: widget.onNoteMore,
      onCheckboxToggle: _onCheckboxToggle,
      onReorder: _onReorder,
      onContinueToggle: _onContinueToggle,
      onContinueTaskTap: widget.onNoteTap,
      onContinueFactTap: widget.onNoteTap,
      onResetFilters: _onResetFilters,
      onFirstNote: widget.onNewNote,
    );
  }
}