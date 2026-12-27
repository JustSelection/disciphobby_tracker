// lib/journal/utils/journal_tab_computed.dart
import 'package:flutter/material.dart';
import '../../database/app_database.dart';
import '../models/journal_toolbar_types.dart';
import 'journal_tab_helpers.dart';

/// ✅ НОВОЕ (дробление `journal_tab_shell`): holder для всех вычислений
/// таба «Журнал» — фильтр, сортировка, группировка, цвета, счётчики,
/// напоминания, флаги (hasAnyNotes / hasFilters / allowReorder).
///
/// Собран в `factory JournalTabComputed.from(...)` — одна строка в
/// `JournalTabShell.build` вместо 20+ строк вычислений. Шелл остаётся
/// в пределах 180 строк (было 240).
///
/// Чистый Dart, без состояния. Не мутирует входные списки — всё через
/// `JournalTabHelpers`.
class JournalTabComputed {
  /// Заметки после трёх слоёв фильтров (раздел + фильтр-чип + поиск).
  final List<JournalNote> filtered;

  /// Отсортированные заметки (по выбранному `sort`).
  final List<JournalNote> sorted;

  /// Заметки, сгруппированные по `sectionId` — для вида «Разделы».
  final Map<int, List<JournalNote>> grouped;

  /// sectionId → Color (для корешков/точек/рейла).
  final Map<int, Color> colors;

  /// sectionId → число заметок в разделе (для счётчика в рейле).
  final Map<int, int> noteCounts;

  /// Задачи-напоминания для Continue card (B1): `task && !isCompleted && isReminder`.
  /// ✅ См. фикс напоминаний — задачи ведут себя как факты.
  final List<JournalNote> reminderTasks;

  /// Факты-напоминания для Continue card (B1): `fact && isReminder`,
  /// обрезаны до 2 (спека B1).
  final List<JournalNote> facts;

  /// Есть ли вообще заметки в объекте (до фильтрации).
  final bool hasAnyNotes;

  /// Есть ли активные фильтры (для пустого состояния «Ничего не нашлось»
  /// и для определения доступности drag-reorder).
  final bool hasFilters;

  /// Разрешить drag-reorder: сорт «Вручную» + вид «Разделы» + без фильтров.
  final bool allowReorder;

  const JournalTabComputed({
    required this.filtered,
    required this.sorted,
    required this.grouped,
    required this.colors,
    required this.noteCounts,
    required this.reminderTasks,
    required this.facts,
    required this.hasAnyNotes,
    required this.hasFilters,
    required this.allowReorder,
  });

  /// ✅ НОВОЕ: собрать вычисления за один вызов.
  ///
  /// Параметры — те же, что и раньше передавались в `JournalTabHelpers`
  /// (без изменений семантики). Возвращает неизменяемый holder.
  factory JournalTabComputed.from({
    required List<JournalSection> sections,
    required List<JournalNote> notes,
    required JournalFilter filter,
    required int? sectionId,
    required String query,
    required JournalSortOption sort,
    required JournalViewMode viewMode,
  }) {
    final filtered = JournalTabHelpers.filterNotes(
      notes: notes,
      filter: filter,
      sectionId: sectionId,
      query: query,
    );
    final sorted = JournalTabHelpers.sortNotes(filtered, sort);
    final grouped = JournalTabHelpers.groupBySection(sorted);
    final colors = JournalTabHelpers.colorsBySectionId(sections);
    final noteCounts = JournalTabHelpers.noteCountsBySection(notes);
    // ✅ Для Continue card — только задачи с isReminder (фикс напоминаний).
    final reminderTasks = JournalTabHelpers.reminderTasks(notes);
    // Спека B1: 1–2 факта-напоминания.
    final facts = JournalTabHelpers.factReminders(notes).take(2).toList();

    final hasAnyNotes = notes.isNotEmpty;
    final hasFilters = JournalTabHelpers.hasActiveFilters(
      filter: filter,
      sectionId: sectionId,
      query: query,
    );
    final allowReorder = sort == JournalSortOption.manual &&
        viewMode == JournalViewMode.sections &&
        !hasFilters;

    return JournalTabComputed(
      filtered: filtered,
      sorted: sorted,
      grouped: grouped,
      colors: colors,
      noteCounts: noteCounts,
      reminderTasks: reminderTasks,
      facts: facts,
      hasAnyNotes: hasAnyNotes,
      hasFilters: hasFilters,
      allowReorder: allowReorder,
    );
  }
}