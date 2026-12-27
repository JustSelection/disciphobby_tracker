// lib/journal/widgets/journal_tab_content_handlers_mixin.dart
// ✅ НОВОЕ (5/4-2): mixin с UI-хендлерами таба «Журнал». `part of
//    'journal_tab_content.dart'` — импорты/приватные поля общие с родителем.
// ✅ Гвард `if (!_showAdvancedTools) return;` в 7 «продвинутых» хендлерах
//    (поиск/сорт/вид/фильтр/раздел/saved-views/save-view); базовые (свёрнутость,
//    Continue, add-note, чекбоксы, drag, delete-view, reset) — без гварда.
// ✅ ИЗМЕНЕНО (fix-on): `on`-clause расширен state_mixin + emits_mixin;
//    добавлен abstract getter `_handlers`; HTML-fix в doc-комментарии.
part of 'journal_tab_content.dart';

/// ✅ НОВОЕ: mixin с UI-хендлерами таба «Журнал».
///
/// Перенесены из `_JournalTabContentState` без изменения логики. Добавлен
/// гвард `if (!_showAdvancedTools) return;` в хендлерах «продвинутого»
/// состояния.
///
/// Требует от родителя (`_JournalTabContentState`):
///  - `_handlers` — abstract getter (реализация — `late final _handlers`
///    в `_JournalTabContentState`);
///  - `widget` (`State<JournalTabContent>`) — для `widget.onAddNoteToSection`;
///  - поля из `_JournalTabContentStateMixin` (через `on`):
///    `_searchQuery`, `_sort`, `_viewMode`, `_filter`, `_selectedSectionId`,
///    `_activeSavedViewId`, `_savedViews`, `_collapsedSectionIds`,
///    `_continueCollapsed`, `_showAdvancedTools`;
///  - поле из `_JournalTabContentEmitsMixin` (через `on`): `_notes`.
mixin _JournalTabContentHandlersMixin
    on
        State<JournalTabContent>,
        _JournalTabContentStateMixin,
        _JournalTabContentEmitsMixin {
  /// ✅ fix-on: abstract getter — реализация в `_JournalTabContentState`
  /// (`late final JournalTabHandlers _handlers;`). Без него mixin не видит
  /// `_handlers` через `on`-цепочку (поле лежит в родителе, не в mixin'ах).
  JournalTabHandlers get _handlers;

  // ---------- Служебное ----------

  /// Сбрасывает активный сохранённый вид (при любом ручном изменении
  /// фильтра/сорта/вида/поиска).
  void _clearActiveView() {
    if (_activeSavedViewId != null) _activeSavedViewId = null;
  }

  // ---------- ✅ Продвинутые хендлеры (гвард: только в advanced) ----------

  /// ✅ Гвард: поиск — только в «Дополнительных инструментах».
  void _onSearchChanged(String v) {
    if (!_showAdvancedTools) return;
    setState(() {
      _searchQuery = v;
      _clearActiveView();
    });
  }

  /// ✅ Гвард: сортировка — только в «Дополнительных инструментах».
  void _onSortChanged(JournalSortOption v) {
    if (!_showAdvancedTools) return;
    setState(() {
      _sort = v;
      _clearActiveView();
    });
  }

  /// ✅ Гвард: вид «Разделы ↔ Лента» — только в «Доп. инструментах».
  void _onViewModeChanged(JournalViewMode v) {
    if (!_showAdvancedTools) return;
    setState(() {
      _viewMode = v;
      _clearActiveView();
    });
  }

  /// ✅ Гвард: фильтр-чипы — только в «Доп. инструментах».
  void _onFilterChanged(JournalFilter v) {
    if (!_showAdvancedTools) return;
    setState(() {
      _filter = v;
      _clearActiveView();
    });
  }

  /// ✅ Гвард: выбор раздела в рейле — только в «Доп. инструментах».
  /// (В стандартном режиме рейл скрыт — ответ №2.)
  void _onSectionSelected(int? v) {
    if (!_showAdvancedTools) return;
    setState(() {
      _selectedSectionId = v;
      _clearActiveView();
    });
  }

  /// ✅ Гвард: выбор сохранённого вида — только в «Доп. инструментах».
  void _onSavedViewSelected(JournalSavedView v) {
    if (!_showAdvancedTools) return;
    setState(() {
      _filter = v.filter;
      _sort = v.sort;
      _viewMode = v.view;
      _selectedSectionId = v.sectionId;
      _searchQuery = v.query;
      _activeSavedViewId = v.id;
    });
  }

  /// ✅ Гвард: диалог «Сохранить вид» — только в «Доп. инструментах».
  Future<void> _onSaveView() async {
    if (!_showAdvancedTools) return;
    final v = await JournalTabUiActions.saveViewDialog(
      context,
      filter: _filter,
      sort: _sort,
      view: _viewMode,
      sectionId: _selectedSectionId,
      query: _searchQuery,
    );
    if (v != null && mounted) setState(() => _savedViews.add(v));
  }

  // ---------- Базовые хендлеры (работают в обоих режимах) ----------

  /// Свернуть/развернуть раздел. Базовая функциональность — не
  /// «доп. инструмент», поэтому без гварда.
  void _onToggleSectionCollapsed(int id, bool c) => setState(() {
        if (c) {
          _collapsedSectionIds.add(id);
        } else {
          _collapsedSectionIds.remove(id);
        }
      });

  /// Свернуть/развернуть Continue card. Без гварда.
  void _onContinueToggle() =>
      setState(() => _continueCollapsed = !_continueCollapsed);

  /// Удалить сохранённый вид из списка. Меняет только `_savedViews`
  /// (не фильтр/сорт/вид), поэтому без гварда — UI в стандартном
  /// режиме кнопку удаления не рендерит, но вызов безопасен.
  void _onDeleteSavedView(String id) => setState(() {
        _savedViews.removeWhere((x) => x.id == id);
        if (_activeSavedViewId == id) _activeSavedViewId = null;
      });

  /// Сброс фильтров к «все». В стандартном режиме — no-op (state уже
  /// сброшен `_resetToStandard`), поэтому без гварда. Кнопка «Сбросить»
  /// рендерится в пустом состоянии «Ничего не нашлось» (требует
  /// `hasFilters == true` — в стандартном режиме невозможно).
  void _onResetFilters() => setState(() {
        _searchQuery = '';
        _filter = JournalFilter.all;
        _selectedSectionId = null;
        _activeSavedViewId = null;
      });

  /// ✅ Оригинал (4/9): обёртка над `widget.onAddNoteToSection` —
  /// разворачивает свёрнутый раздел перед открытием редактора, чтобы
  /// после создания заметка была видна в списке. Без гварда.
  void _onAddNoteToSection(JournalSection section) {
    setState(() => _collapsedSectionIds.remove(section.id));
    widget.onAddNoteToSection(section);
  }

  /// Чекбокс задачи. Базовая функциональность — без гварда.
  Future<void> _onCheckboxToggle(JournalNote n, bool v) =>
      _handlers.toggleCompleted(n.id, v);

  /// Drag-reorder (ручной порядок). Базовая функциональность — без гварда.
  Future<void> _onReorder(int sid, int old, int neu) =>
      JournalTabUiActions.reorder(
        handlers: _handlers,
        allNotes: _notes ?? const <JournalNote>[],
        sectionId: sid,
        oldIndex: old,
        newIndex: neu,
      );
}