// lib/journal/widgets/journal_tab_shell.dart
import 'package:flutter/material.dart';
import '../../database/app_database.dart';
import '../models/journal_toolbar_types.dart';
// ✅ ИЗМЕНЕНО (дробление, шаг 4/4): вычисления → JournalTabComputed;
// архив-плашка → JournalArchiveBanner; B3 (список/пустое состояние) →
// JournalListSliver. Импорты journal_tab_helpers / journal_sections_list /
// journal_flat_list / journal_empty_state убраны — переехали в эти файлы.
import '../utils/journal_tab_computed.dart';
import 'journal_continue_card.dart';
import 'journal_toolbar.dart';
import 'journal_filter_chips.dart';
import 'journal_sections_rail.dart';
import 'journal_archive_banner.dart';
import 'journal_list_sliver.dart';

/// ✅ НОВОЕ: stateless-сборка таба «Журнал» (спека разд. 3, B).
///
/// Возвращает `SliverMainAxisGroup` — встраивается в общий
/// `CustomScrollView` вместе с hero и сегментом-контролом (шаг 23).
///
/// Никакого состояния и никаких шитов — только сборка UI.
/// Всё состояние и колбэки приходят сверху (из 16c-2).
///
/// Слои сверху вниз (спека B):
/// 1. Карточка «Продолжить» (активный объект) ИЛИ архив-плашка.
/// 2. Toolbar (строка 1) + FilterChips (строка 2) + Rail (строка 3).
/// 3. Список (Разделы / Лента) ИЛИ пустое состояние.
/// 4. Отступ снизу (150) под нижнюю кнопку/FAB.
///
/// ✅ ИЗМЕНЕНО (дробление, шаг 4/4):
/// - вычисления (фильтр/сорт/группировка/цвета/счётчики/напоминания/флаги)
///   → `JournalTabComputed.from(...)`;
/// - архив-плашка → `JournalArchiveBanner` (был `_ArchiveBanner`);
/// - блок B3 (пустые состояния + выбор вида) → `JournalListSliver`.
///   Внутри него `JournalSectionsList` теперь вставляется как sliver
///   напрямую (без `SliverToBoxAdapter`) — это фикс layout-бага
///   «раздел Журнала становится пустым после создания первой заметки»
///   и интеграция drag-reorder (`SliverReorderableList`).
///
/// ✅ ИЗМЕНЕНО (фикс напоминаний, шаг 2/2): Continue card получает
/// `computed.reminderTasks` (только задачи с `isReminder`), а не
/// `openTasks` (все открытые). Теперь задача ведёт себя как факт:
/// маркер поставил → видна; снял → пропала; выполнил → пропала.
/// Бейдж на табе и SnackBar «Всё закрыто» остаются на `openTasks` (спека
/// разд. 2 — все открытые задачи).
///
/// ✅ ИЗМЕНЕНО (6/10): добавлен параметр [showAdvancedTools].
/// При `false` (стандартный режим «Журнал → Доп. инструменты ВЫКЛ»):
///  - тулбар (поиск/сорт/вид/«Выбрать») и фильтр-чипы НЕ рендерятся;
///  - рейл разделов — только кнопки «＋» и «⚙» (пустой `sections`);
///  - вычисления форсируются: `filter=all`, `sectionId=null`, `query=''`,
///    `sort=manual`, `viewMode=sections` (страховка + гарантия, что
///    «Лента»/поиск/сорт не просочатся);
///  - `JournalListSliver` получает `viewMode: sections` — только «Разделы».
/// Continue card, архив-плашка, список, отступ — остаются как есть.
class JournalTabShell extends StatelessWidget {
  final List<JournalSection> sections;
  final List<JournalNote> notes;
  final bool isArchived;

  /// ✅ НОВОЕ (6/10): флаг «Дополнительные инструменты».
  /// `true` — продвинутый режим (тулбар, фильтр-чипы, рейл с чипами).
  /// `false` — стандартный (только разделы + заметки; рейл — кнопки).
  /// Дефолт `true` — обратная совместимость; `JournalTabContent` передаёт
  /// явно `_showAdvancedTools` (стартует с `false` из SharedPreferences).
  final bool showAdvancedTools;

  // Состояние (готовое к отображению)
  final String searchQuery;
  final JournalSortOption sort;
  final JournalViewMode viewMode;
  final JournalFilter filter;
  final int? selectedSectionId;
  final String? activeSavedViewId;
  final List<JournalSavedView> savedViews;
  final Set<int> collapsedSectionIds;
  final bool continueCollapsed;

  // Колбэки
  final ValueChanged<String> onSearchChanged;
  final ValueChanged<JournalSortOption> onSortChanged;
  final ValueChanged<JournalViewMode> onViewModeChanged;
  final ValueChanged<JournalFilter> onFilterChanged;
  final ValueChanged<int?> onSectionSelected;
  final ValueChanged<JournalSavedView> onSavedViewSelected;
  final ValueChanged<String> onDeleteSavedView;
  final VoidCallback onSaveViewPressed;
  final VoidCallback onAddSection;
  final VoidCallback onManageSections;
  final void Function(int sectionId, bool collapsed) onToggleSectionCollapsed;
  final ValueChanged<JournalSection> onAddNote;
  final ValueChanged<JournalNote> onNoteTap;
  final ValueChanged<JournalNote> onNoteMore;
  final void Function(JournalNote note, bool value) onCheckboxToggle;
  final void Function(int sectionId, int oldIndex, int newIndex) onReorder;
  final VoidCallback onContinueToggle;
  final ValueChanged<JournalNote> onContinueTaskTap;
  final ValueChanged<JournalNote> onContinueFactTap;
  final VoidCallback onResetFilters;
  final VoidCallback onFirstNote;
  final VoidCallback? onStartSelection;

  const JournalTabShell({
    super.key,
    required this.sections,
    required this.notes,
    required this.isArchived,
    required this.searchQuery,
    required this.sort,
    required this.viewMode,
    required this.filter,
    required this.selectedSectionId,
    required this.activeSavedViewId,
    required this.savedViews,
    required this.collapsedSectionIds,
    required this.continueCollapsed,
    required this.onSearchChanged,
    required this.onSortChanged,
    required this.onViewModeChanged,
    required this.onFilterChanged,
    required this.onSectionSelected,
    required this.onSavedViewSelected,
    required this.onDeleteSavedView,
    required this.onSaveViewPressed,
    required this.onAddSection,
    required this.onManageSections,
    required this.onToggleSectionCollapsed,
    required this.onAddNote,
    required this.onNoteTap,
    required this.onNoteMore,
    required this.onCheckboxToggle,
    required this.onReorder,
    required this.onContinueToggle,
    required this.onContinueTaskTap,
    required this.onContinueFactTap,
    required this.onResetFilters,
    required this.onFirstNote,
    this.onStartSelection,
    // ✅ НОВОЕ (6/10): дефолт `true` — обратная совместимость для любых
    // старых вызовов (не передающих параметр). `JournalTabContent` передаёт
    // `_showAdvancedTools` явно (стартует с `false` — стандартный режим).
    this.showAdvancedTools = true,
  });

  @override
  Widget build(BuildContext context) {
    // ✅ ИЗМЕНЕНО (6/10): в стандартном режиме форсируем «пустые»
    // значения — гарантия, что фильтр/поиск/сорт/вид не повлияют на
    // вычисления (state в JournalTabContent уже сброшен при выключении
    // флага через `_resetToStandard`, но double-check здесь не лишний).
    final computed = JournalTabComputed.from(
      sections: sections,
      notes: notes,
      filter: showAdvancedTools ? filter : JournalFilter.all,
      sectionId: showAdvancedTools ? selectedSectionId : null,
      query: showAdvancedTools ? searchQuery : '',
      sort: showAdvancedTools ? sort : JournalSortOption.manual,
      viewMode: showAdvancedTools ? viewMode : JournalViewMode.sections,
    );

    // ---------- Сборка ----------
    return SliverMainAxisGroup(
      slivers: [
        // B1: «Продолжить» (активный) или архив-плашка.
        // ✅ ИЗМЕНЕНО (фикс напоминаний): условие и данные — из computed.
        if (!isArchived &&
            (computed.reminderTasks.isNotEmpty || computed.facts.isNotEmpty))
          SliverToBoxAdapter(
            child: JournalContinueCard(
              // Имя параметра `openTasks` — публичный API карточки
              // (не переименовываем — обратная совместимость); семантика
              // теперь «задачи-напоминания».
              openTasks: computed.reminderTasks,
              factReminders: computed.facts,
              isCollapsed: continueCollapsed,
              onToggleCollapse: onContinueToggle,
              onTaskTap: onContinueTaskTap,
              onCheckboxToggle: onCheckboxToggle,
              onFactTap: onContinueFactTap,
            ),
          ),
        // ✅ ИЗМЕНЕНО (дробление, шаг 4/4): _ArchiveBanner → JournalArchiveBanner
        // (вынесен в отдельный файл, шаг 2/4).
        if (isArchived)
          const SliverToBoxAdapter(child: JournalArchiveBanner()),
        // B2: панель инструментов — три строки в одном sliver.
        // ✅ ИЗМЕНЕНО (6/10): в стандартном режиме Toolbar и FilterChips
        // скрыты; Rail остаётся, но с пустым списком разделов (только
        // кнопки «＋» и «⚙» — ответ №2 «иконка настроек и плюсик»).
        SliverToBoxAdapter(
          child: Column(
            children: [
              if (showAdvancedTools)
                JournalToolbar(
                  searchQuery: searchQuery,
                  onSearchChanged: onSearchChanged,
                  sort: sort,
                  onSortChanged: onSortChanged,
                  viewMode: viewMode,
                  onViewModeChanged: onViewModeChanged,
                  onStartSelection: onStartSelection,
                ),
              if (showAdvancedTools)
                JournalFilterChips(
                  selectedFilter: filter,
                  onFilterChanged: onFilterChanged,
                  savedViews: savedViews,
                  activeSavedViewId: activeSavedViewId,
                  onSavedViewSelected: onSavedViewSelected,
                  onDeleteSavedView: onDeleteSavedView,
                  onSaveViewPressed: onSaveViewPressed,
                ),
              // ✅ ИЗМЕНЕНО (6/10): в стандартном — пустой список разделов
              // (рейл показывает только «＋» и «⚙», без чипов).
              JournalSectionsRail(
                sections:
                    showAdvancedTools ? sections : const <JournalSection>[],
                selectedSectionId: selectedSectionId,
                // ✅ ИЗМЕНЕНО (дробление): noteCounts из computed.
                noteCounts: computed.noteCounts,
                onSelectSection: onSectionSelected,
                onAddSection: onAddSection,
                onManageSections: onManageSections,
              ),
            ],
          ),
        ),
        // B3: список или пустое состояние.
        // ✅ ИЗМЕНЕНО (дробление, шаг 4/4 + ИНТЕГРАЦИЯ DRAG-REORDER):
        // 30+ строк (пустые состояния + выбор JournalSectionsList/FlatList)
        // свёрнуты в один вызов JournalListSliver. Внутри — JournalSectionsList
        // вставляется как sliver НАПРЯМУЮ (без SliverToBoxAdapter) →
        // layout-баг «раздел пуст после первой заметки» починен,
        // drag-reorder (SliverReorderableList) работает.
        JournalListSliver(
          computed: computed,
          sections: sections,
          collapsedSectionIds: collapsedSectionIds,
          // ✅ ИЗМЕНЕНО (6/10): в стандартном режиме — только «Разделы»
          // (без «Ленты»). `computed` уже посчитан с `viewMode: sections`
          // → `allowReorder = true` (manual + sections + без фильтров).
          viewMode: showAdvancedTools ? viewMode : JournalViewMode.sections,
          onFirstNote: onFirstNote,
          onResetFilters: onResetFilters,
          onNoteTap: onNoteTap,
          onNoteMore: onNoteMore,
          onCheckboxToggle: onCheckboxToggle,
          onAddNote: onAddNote,
          onToggleSectionCollapsed: onToggleSectionCollapsed,
          onReorder: onReorder,
        ),
        // Отступ снизу под FAB / нижнюю кнопку.
        const SliverToBoxAdapter(child: SizedBox(height: 150)),
      ],
    );
  }
}