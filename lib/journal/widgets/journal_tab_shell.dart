// lib/journal/widgets/journal_tab_shell.dart
import 'package:flutter/material.dart';
import '../../database/app_database.dart';
import '../models/journal_toolbar_types.dart';
import '../utils/journal_tab_helpers.dart';
import 'journal_continue_card.dart';
import 'journal_toolbar.dart';
import 'journal_filter_chips.dart';
import 'journal_sections_rail.dart';
import 'journal_sections_list.dart';
import 'journal_flat_list.dart';
import 'journal_empty_state.dart';

/// ✅ НОВОЕ: stateless-сборка таба «Журнал» (спека разд. 3, B).
///
/// Возвращает `SliverMainAxisGroup` — встраивается в общий
/// `CustomScrollView` вместе с hero и сегментом-контролом (шаг 23).
///
/// Никакого состояния и никаких шитов — только вычисления
/// (фильтр/сорт/группировка через `JournalTabHelpers`) и сборка UI.
/// Всё состояние и колбэки приходят сверху (из 16c-2).
///
/// Слои сверху вниз (спека B):
/// 1. Карточка «Продолжить» (активный объект) ИЛИ архив-плашка.
/// 2. Toolbar (строка 1) + FilterChips (строка 2) + Rail (строка 3).
/// 3. Список (Разделы / Лента) ИЛИ пустое состояние.
/// 4. Отступ снизу (150) под нижнюю кнопку/FAB.
///
/// ✅ ИЗМЕНЕНО (фикс напоминаний, шаг 2/2): Continue card получает
/// `JournalTabHelpers.reminderTasks(notes)` (только задачи с `isReminder`),
/// а не `openTasks` (все открытые). Теперь задача ведёт себя как факт:
/// маркер поставил → видна; снял → пропала; выполнил → пропала.
/// Бейдж на табе и SnackBar «Всё закрыто» остаются на `openTasks` (спека
/// разд. 2 — все открытые задачи).
class JournalTabShell extends StatelessWidget {
  final List<JournalSection> sections;
  final List<JournalNote> notes;
  final bool isArchived;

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
  });

  @override
  Widget build(BuildContext context) {
    // ---------- Вычисления ----------
    final filtered = JournalTabHelpers.filterNotes(
      notes: notes, filter: filter,
      sectionId: selectedSectionId, query: searchQuery,
    );
    final sorted = JournalTabHelpers.sortNotes(filtered, sort);
    final grouped = JournalTabHelpers.groupBySection(sorted);
    final colors = JournalTabHelpers.colorsBySectionId(sections);
    final noteCounts = JournalTabHelpers.noteCountsBySection(notes);
    // ✅ ИЗМЕНЕНО (фикс напоминаний, шаг 2/2): для Continue card —
    // только задачи с isReminder (как факты). Не `openTasks` (все открытые).
    final reminderTasks = JournalTabHelpers.reminderTasks(notes);
    // Спека B1: 1–2 факта-напоминания.
    final facts = JournalTabHelpers.factReminders(notes).take(2).toList();

    final hasAnyNotes = notes.isNotEmpty;
    final hasFilters = JournalTabHelpers.hasActiveFilters(
      filter: filter, sectionId: selectedSectionId, query: searchQuery,
    );
    // Drag-reorder — только «Ручную» + «Разделы» + без фильтров.
    final allowReorder =
        sort == JournalSortOption.manual &&
        viewMode == JournalViewMode.sections &&
        !hasFilters;

    // ---------- Сборка ----------
    return SliverMainAxisGroup(
      slivers: [
        // B1: «Продолжить» (активный) или архив-плашка.
        // ✅ ИЗМЕНЕНО (фикс напоминаний, шаг 2/2): условие показа —
        // по reminderTasks (задачи с isReminder), а не по openTasks.
        if (!isArchived && (reminderTasks.isNotEmpty || facts.isNotEmpty))
          SliverToBoxAdapter(
            child: JournalContinueCard(
              // ✅ ИЗМЕНЕНО (фикс напоминаний, шаг 2/2): в Continue card
              // передаём reminderTasks. Имя параметра `openTasks` —
              // публичный API карточки (не переименовываем — обратная
              // совместимость); семантика теперь «задачи-напоминания».
              openTasks: reminderTasks,
              factReminders: facts,
              isCollapsed: continueCollapsed,
              onToggleCollapse: onContinueToggle,
              onTaskTap: onContinueTaskTap,
              onCheckboxToggle: onCheckboxToggle,
              onFactTap: onContinueFactTap,
            ),
          ),
        if (isArchived) const SliverToBoxAdapter(child: _ArchiveBanner()),
        // B2: панель инструментов — три строки в одном sliver.
        SliverToBoxAdapter(
          child: Column(
            children: [
              JournalToolbar(
                searchQuery: searchQuery,
                onSearchChanged: onSearchChanged,
                sort: sort,
                onSortChanged: onSortChanged,
                viewMode: viewMode,
                onViewModeChanged: onViewModeChanged,
                onStartSelection: onStartSelection,
              ),
              JournalFilterChips(
                selectedFilter: filter,
                onFilterChanged: onFilterChanged,
                savedViews: savedViews,
                activeSavedViewId: activeSavedViewId,
                onSavedViewSelected: onSavedViewSelected,
                onDeleteSavedView: onDeleteSavedView,
                onSaveViewPressed: onSaveViewPressed,
              ),
              JournalSectionsRail(
                sections: sections,
                selectedSectionId: selectedSectionId,
                noteCounts: noteCounts,
                onSelectSection: onSectionSelected,
                onAddSection: onAddSection,
                onManageSections: onManageSections,
              ),
            ],
          ),
        ),
        // B3: список или пустое состояние.
        if (!hasAnyNotes)
          SliverFillRemaining(
            hasScrollBody: false,
            child: JournalEmptyState.journalIsEmpty(onAdd: onFirstNote),
          )
        else if (sorted.isEmpty && hasFilters)
          SliverFillRemaining(
            hasScrollBody: false,
            child: JournalEmptyState.filterIsEmpty(onReset: onResetFilters),
          )
        else
          SliverToBoxAdapter(
            child: viewMode == JournalViewMode.sections
                ? JournalSectionsList(
                    sections: sections,
                    notesBySection: grouped,
                    collapsedSectionIds: collapsedSectionIds,
                    allowReorder: allowReorder,
                    onNoteTap: onNoteTap,
                    onNoteMore: onNoteMore,
                    onCheckboxToggle: onCheckboxToggle,
                    onAddNote: onAddNote,
                    onToggleCollapse: onToggleSectionCollapsed,
                    onReorder: onReorder,
                  )
                : JournalFlatList(
                    notes: sorted,
                    colorsBySectionId: colors,
                    onNoteTap: onNoteTap,
                    onNoteMore: onNoteMore,
                    onCheckboxToggle: onCheckboxToggle,
                  ),
          ),
        // Отступ снизу под FAB / нижнюю кнопку.
        const SliverToBoxAdapter(child: SizedBox(height: 150)),
      ],
    );
  }
}

/// ✅ Архив-плашка (спека разд. 11, минимальный вариант).
/// Бирюзовая подложка + текст. Чип «Незакрытые: N» — фаза 2.
class _ArchiveBanner extends StatelessWidget {
  const _ArchiveBanner();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    // Бирюзовый акцент: читаем в light/dark.
    final bg = isDark
        ? const Color(0xFF103A3F)
        : const Color(0xFFDDF4F7);
    final accent = isDark
        ? const Color(0xFF7FD9E3)
        : const Color(0xFF00727D);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.inventory_2_outlined, size: 18, color: accent),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Объект в архиве. Заметки сохранены — можно читать, править и переносить',
              style: TextStyle(
                fontSize: 12,
                color: accent,
                height: 1.3,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}