// lib/journal/widgets/journal_sections_list.dart
import 'package:flutter/material.dart';
import '../../database/app_database.dart';
import '../utils/journal_constants.dart';
import 'journal_note_card.dart';
import 'journal_section_header.dart';
import 'journal_empty_state.dart';

/// ✅ НОВОЕ: вид «Разделы» для Журнала (спека разд. 3, B3).
///
/// Секции с заголовками (`JournalSectionHeader`) + карточки заметок
/// (`JournalNoteCard`). Свёрнутость приходит снаружи. Драг — только
/// при `allowReorder` (родитель вычисляет: сорт «Вручную» + фильтров
/// нет + не bulk).
///
/// ⚠️ Автоскролл при драге у краёв экрана не поддерживается
/// вложенным `ReorderableListView`. Для разделов 5–20 заметок это
/// не критично; если понадобится — переделаем на кастомный drag.
///
/// ✅ ИЗМЕНЕНО (фикс layout-бага Журнала): `ReorderableListView.builder`
/// с `shrinkWrap: true` внутри `Column` внутри `SliverToBoxAdapter`
/// ломает layout — `child.hasSize` + каскад NPE, Журнал не отображается
/// после создания первой заметки (привязано к объекту, воспроизводится
/// в архиве). Временно отключён drag-reorder (fallback на `Column`).
///
/// TODO: переделать на sliver-based подход (`SliverReorderableList`
/// напрямую, с вставкой slivers в `JournalTabShell`), чтобы вернуть
/// drag-reorder. Отдельная задача — не в этом фиксе.
class JournalSectionsList extends StatelessWidget {
  final List<JournalSection> sections;

  /// Заметки, сгруппированные по sectionId. Родитель группирует.
  final Map<int, List<JournalNote>> notesBySection;

  /// Свёрнутые разделы (id). Хранилище — у родителя (persist на объект).
  final Set<int> collapsedSectionIds;

  /// Разрешить drag-reorder в пределах раздела.
  ///
  /// ✅ ВРЕМЕННО: параметр оставлен для API-совместимости
  /// (`JournalTabShell` передаёт его), но фактически не используется —
  /// reorder отключён (см. doc класса).
  final bool allowReorder;

  final ValueChanged<JournalNote>? onNoteTap;
  final ValueChanged<JournalNote>? onNoteMore;
  final void Function(JournalNote note, bool value)? onCheckboxToggle;
  final ValueChanged<JournalSection>? onAddNote;
  final void Function(int sectionId, bool collapsed)? onToggleCollapse;

  /// ✅ ВРЕМЕННО: параметр оставлен для API-совместимости, но
  /// фактически не используется (reorder отключён).
  final void Function(int sectionId, int oldIndex, int newIndex)? onReorder;

  const JournalSectionsList({
    super.key,
    required this.sections,
    required this.notesBySection,
    required this.collapsedSectionIds,
    required this.allowReorder,
    this.onNoteTap,
    this.onNoteMore,
    this.onCheckboxToggle,
    this.onAddNote,
    this.onToggleCollapse,
    this.onReorder,
  });

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: sections.map(_buildSection).toList(),
    );
  }

  Widget _buildSection(JournalSection section) {
    final isCollapsed = collapsedSectionIds.contains(section.id);
    final notes = notesBySection[section.id] ?? const <JournalNote>[];
    final color = JournalPalette.byIndex(section.colorIndex);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        JournalSectionHeader(
          section: section,
          noteCount: notes.length,
          isCollapsed: isCollapsed,
          color: color,
          onToggleCollapse: () =>
              onToggleCollapse?.call(section.id, !isCollapsed),
          onAddNote: onAddNote == null ? null : () => onAddNote!(section),
        ),
        if (!isCollapsed) ...[
          if (notes.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 16),
              child: JournalEmptyState.sectionIsEmpty(
                onAdd: () => onAddNote?.call(section),
              ),
            )
          else
            _buildNotesBlock(section, notes, color),
          const SizedBox(height: 8),
        ],
      ],
    );
  }

  /// ✅ ИЗМЕНЕНО (фикс layout-бага): всегда `Column` (fallback).
  ///
  /// Оригинал (вернуть после перехода на `SliverReorderableList`):
  /// ```dart
  /// if (!allowReorder) {
  ///   return Column(
  ///     children: notes
  ///         .map((n) => _buildNoteCard(section, n, color, index: null))
  ///         .toList(),
  ///   );
  /// }
  /// return ReorderableListView.builder(
  ///   shrinkWrap: true,
  ///   physics: const NeverScrollableScrollPhysics(),
  ///   buildDefaultDragHandles: false,
  ///   itemCount: notes.length,
  ///   onReorderItem: (oldIndex, newIndex) {
  ///     onReorder?.call(section.id, oldIndex, newIndex);
  ///   },
  ///   itemBuilder: (context, index) =>
  ///       _buildNoteCard(section, notes[index], color, index: index),
  /// );
  /// ```
  Widget _buildNotesBlock(
    JournalSection section,
    List<JournalNote> notes,
    Color color,
  ) {
    // ✅ ВРЕМЕННО: reorder отключён (см. TODO в doc класса).
    // `index: null` → `dragHandle: null` → карточки без ручки драга.
    return Column(
      children: notes
          .map((n) => _buildNoteCard(section, n, color, index: null))
          .toList(),
    );
  }

  Widget _buildNoteCard(
    JournalSection section,
    JournalNote note,
    Color color, {
    required int? index,
  }) {
    return JournalNoteCard(
      key: ValueKey('note_${note.id}'), // key обязателен для reorder
      note: note,
      sectionColor: color,
      onTap: onNoteTap == null ? null : () => onNoteTap!(note),
      onMore: onNoteMore == null ? null : () => onNoteMore!(note),
      onCheckboxToggle: onCheckboxToggle == null
          ? null
          : (v) => onCheckboxToggle!(note, v),
      // Ручка драга — только в reorder-режиме; index из itemBuilder.
      // ✅ Сейчас всегда `index: null` → dragHandle: null (reorder отключён).
      dragHandle: index == null
          ? null
          : ReorderableDragStartListener(
              index: index,
              child: const Padding(
                padding: EdgeInsets.only(left: 4),
                child: Icon(Icons.drag_handle, size: 20),
              ),
            ),
    );
  }
}