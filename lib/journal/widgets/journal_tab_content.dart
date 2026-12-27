// lib/journal/widgets/journal_tab_content.dart
import 'dart:async';
import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter/material.dart';
import '../../database/app_database.dart';
import '../models/journal_toolbar_types.dart';
import '../services/journal_repository.dart';
import '../services/journal_tab_handlers.dart';
// ✅ НОВОЕ (5/4-4): флаг «Дополнительные инструменты» (сервис SharedPreferences).
import '../services/journal_settings_service.dart';
// ✅ НОВОЕ (4/9): JournalInbox — для скрытия пустого «Входящих».
import '../utils/journal_constants.dart';
import '../utils/journal_tab_helpers.dart';
import 'journal_tab_shell.dart';
import 'journal_tab_ui_actions.dart';

// ✅ НОВОЕ (5/4-4, дробление): логика разнесена на 3 part-файла:
//   - state_mixin    — UI-поля + флаг «Доп. инструменты» + reset;
//   - emits_mixin    — drift-подписки + emit-обработчики + _visibleSections;
//   - handlers_mixin — UI-хендлеры (onSearchChanged, onSortChanged, …).
// Все три — `part of 'journal_tab_content.dart'`. Приватные поля доступны
// между part-файлами (общая библиотека) — инкапсуляция сохранена.
// ✅ ИЗМЕНЕНО (fix-on): порядок part-директив = порядку `with`-clause
// (state → emits → handlers). handlers в своём `on`-clause требует emits
// (для `_notes`), поэтому emits должен применяться ДО handlers.
part 'journal_tab_content_state_mixin.dart';
part 'journal_tab_content_emits_mixin.dart';
part 'journal_tab_content_handlers_mixin.dart';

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
/// ✅ ИЗМЕНЕНО (4/9):
/// - **Свёрнутость по умолчанию**: при первом emit `_onSectionsEmit` все
///   разделы добавляются в `_collapsedSectionIds`. Новые разделы
///   (появившиеся после первого emit) — развёрнуты по умолчанию.
/// - **Скрытие пустого Inbox**: `_visibleSections` — пустой «Входящие»
///   скрывается из rail/списка (если есть другие разделы); если Inbox
///   единственный — показывается; если непустой — показывается всегда.
/// - **Авто-разворот при «＋»**: `_onAddNoteToSection` разворачивает
///   раздел перед открытием редактора — чтобы после создания заметка
///   была видна.
///
/// ✅ ИЗМЕНЕНО (5/4-4): класс стал тонким — состояние/хендлеры/emits
/// вынесены в 3 mixin'а (part-файлы). Здесь остались: сервисы (`_repo`,
/// `_handlers`), подписки (`_sectionsSub`, `_notesSub`), `initState`,
/// `dispose`, `build`.
///
/// ✅ ИЗМЕНЕНО (fix-on): порядок `with` — `state, emits, handlers`
/// (emits ДО handlers). Обоснование: `handlers_mixin` в своём `on`-clause
/// требует `emits_mixin` (для доступа к `_notes` в `_onReorder`).
/// При обратном порядке анализатор ругался `mixin_of_non_class` на
/// handlers_mixin.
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

class _JournalTabContentState extends State<JournalTabContent>
    with
        _JournalTabContentStateMixin,
        // ✅ ИЗМЕНЕНО (fix-on): emits ДО handlers. handlers.on требует
        // emits (для `_notes` в `_onReorder`). Обратный порядок даёт
        // `mixin_of_non_class` на handlers_mixin.
        _JournalTabContentEmitsMixin,
        _JournalTabContentHandlersMixin {
  // ---------- Сервисы и подписки (остаются в этом файле) ----------

  late final JournalRepository _repo;
  // ✅ ИЗМЕНЕНО (fix-override): реализует abstract-геттер `_handlers`
  // из `_JournalTabContentHandlersMixin` (добавлен на шаге B) — нужен
  // `@override` (иначе `annotate_overrides`).
  @override
  late final JournalTabHandlers _handlers;
  StreamSubscription<List<JournalSection>>? _sectionsSub;
  StreamSubscription<List<JournalNote>>? _notesSub;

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
    // ✅ НОВОЕ (5/4-4): подписка на флаг «Доп. инструменты» + первичная
    // загрузка из SharedPreferences (идемпотентно — no-op, если main() уже
    // вызвал). Флаг читается в КАЖДОМ initState (важно: JournalTabContent
    // пересоздаётся при переключении табов — известное ограничение).
    _initAdvancedToolsSubscription();
  }

  @override
  void dispose() {
    // ✅ НОВОЕ (5/4-4): отписка от флага «Доп. инструменты».
    _disposeAdvancedToolsSubscription();
    _sectionsSub?.cancel();
    _notesSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // ✅ НОВОЕ (4/9): фильтрация видимых разделов (скрытие пустого Inbox).
    final visibleSections = _visibleSections(
      _sections ?? const <JournalSection>[],
      _notes ?? const <JournalNote>[],
    );
    return JournalTabShell(
      sections: visibleSections,
      notes: _notes ?? const <JournalNote>[],
      isArchived: widget.isArchived,
      // ✅ НОВОЕ (5/4-4): флаг «Дополнительные инструменты» (стандартный/
      // продвинутый режим). Параметр `showAdvancedTools` добавлен в shell
      // на шаге 6 — здесь передаётся `_showAdvancedTools` из state_mixin.
      showAdvancedTools: _showAdvancedTools,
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
      // ✅ ИЗМЕНЕНО (4/9): _onAddNoteToSection (с авто-разворотом).
      onAddNote: _onAddNoteToSection,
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