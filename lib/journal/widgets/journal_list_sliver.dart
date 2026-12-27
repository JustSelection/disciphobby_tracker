// lib/journal/widgets/journal_list_sliver.dart
import 'package:flutter/material.dart';
import '../../database/app_database.dart';
import '../models/journal_toolbar_types.dart';
import '../utils/journal_tab_computed.dart';
import 'journal_sections_list.dart';
import 'journal_flat_list.dart';
import 'journal_empty_state.dart';

/// ✅ НОВОЕ (дробление `journal_tab_shell`, шаг 3/4): sliver-сборка B3 —
/// список или пустое состояние.
///
/// Логика (как было в `JournalTabShell.build`, вынесено без изменений):
/// - `!computed.hasAnyNotes` → `SliverFillRemaining(JournalEmptyState.journalIsEmpty)`
/// - `computed.sorted.isEmpty && computed.hasFilters` →
///   `SliverFillRemaining(JournalEmptyState.filterIsEmpty)`
/// - `viewMode == sections` → `JournalSectionsList` **напрямую** (он
///   sliver-виджет после фикса drag-reorder, шаг 1/2)
/// - `viewMode == flat` → `SliverToBoxAdapter(JournalFlatList)`
///   (box-виджет, нужна обёртка)
///
/// ✅ ИНТЕГРАЦИЯ DRAG-REORDER: `JournalSectionsList` вставляется в slivers
/// напрямую (без `SliverToBoxAdapter`) — это и есть фикс бага «раздел
/// Журнала становится пустым после создания первой заметки» (было
/// `ReorderableListView` внутри `Column` внутри `SliverToBoxAdapter` →
/// layout-крах). Теперь `SliverReorderableList` (внутри
/// `JournalSectionsList`) работает в общем `CustomScrollView` корректно.
///
/// ⚠️ Требует правки в `JournalTabShell` (шаг 4/4): заменить
/// `SliverToBoxAdapter(child: JournalSectionsList(...))` / else-ветку на
/// один вызов `JournalListSliver(...)` в `slivers:`.
class JournalListSliver extends StatelessWidget {
  /// Готовые вычисления (фильтр/сорт/группировка/флаги) из `JournalTabComputed`.
  final JournalTabComputed computed;

  /// Разделы объекта (не входят в `computed` — передаются явно).
  final List<JournalSection> sections;

  /// Свёрнутые разделы (id) — для вида «Разделы».
  final Set<int> collapsedSectionIds;

  /// Вид: «Разделы» / «Лента».
  final JournalViewMode viewMode;

  /// Колбэк пустого журнала: «Первая заметка».
  final VoidCallback onFirstNote;

  /// Колбэк пустого фильтра: «Сбросить фильтры».
  final VoidCallback onResetFilters;

  /// Колбэки карточек (note tap / more / checkbox) — nullable, как в
  /// `JournalSectionsList` и `JournalFlatList`.
  final ValueChanged<JournalNote>? onNoteTap;
  final ValueChanged<JournalNote>? onNoteMore;
  final void Function(JournalNote note, bool value)? onCheckboxToggle;

  /// Колбэк «＋» в заголовке раздела (быстрая заметка в раздел).
  final ValueChanged<JournalSection>? onAddNote;

  /// Колбэк сворачивания секции.
  final void Function(int sectionId, bool collapsed)? onToggleSectionCollapsed;

  /// Колбэк drag-reorder в пределах раздела (только при `allowReorder`).
  final void Function(int sectionId, int oldIndex, int newIndex)? onReorder;

  const JournalListSliver({
    super.key,
    required this.computed,
    required this.sections,
    required this.collapsedSectionIds,
    required this.viewMode,
    required this.onFirstNote,
    required this.onResetFilters,
    this.onNoteTap,
    this.onNoteMore,
    this.onCheckboxToggle,
    this.onAddNote,
    this.onToggleSectionCollapsed,
    this.onReorder,
  });

  @override
  Widget build(BuildContext context) {
    // ---------- Пустой журнал (до фильтрации) ----------
    if (!computed.hasAnyNotes) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: JournalEmptyState.journalIsEmpty(onAdd: onFirstNote),
      );
    }

    // ---------- Фильтр дал пусто ----------
    if (computed.sorted.isEmpty && computed.hasFilters) {
      return SliverFillRemaining(
        hasScrollBody: false,
        child: JournalEmptyState.filterIsEmpty(onReset: onResetFilters),
      );
    }

    // ---------- Список: Разделы / Лента ----------
    if (viewMode == JournalViewMode.sections) {
      // ✅ ИНТЕГРАЦИЯ DRAG-REORDER: JournalSectionsList — sliver-виджет
      // (возвращает SliverMainAxisGroup). Вставляется в `slivers:`
      // НАПРЯМУЮ, без SliverToBoxAdapter. Внутри — SliverReorderableList
      // при `allowReorder: true`. Это фикс layout-бага (см. doc класса).
      return JournalSectionsList(
        sections: sections,
        notesBySection: computed.grouped,
        collapsedSectionIds: collapsedSectionIds,
        allowReorder: computed.allowReorder,
        onNoteTap: onNoteTap,
        onNoteMore: onNoteMore,
        onCheckboxToggle: onCheckboxToggle,
        onAddNote: onAddNote,
        onToggleCollapse: onToggleSectionCollapsed,
        onReorder: onReorder,
      );
    }

    // Вид «Лента» — box-виджет, оборачиваем в SliverToBoxAdapter.
    return SliverToBoxAdapter(
      child: JournalFlatList(
        notes: computed.sorted,
        colorsBySectionId: computed.colors,
        onNoteTap: onNoteTap,
        onNoteMore: onNoteMore,
        onCheckboxToggle: onCheckboxToggle,
      ),
    );
  }
}