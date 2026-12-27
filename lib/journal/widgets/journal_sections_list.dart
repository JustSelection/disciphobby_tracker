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
/// ✅ ИЗМЕНЕНО (фикс drag-reorder, sliver-based подход): возвращает
/// `SliverMainAxisGroup` вместо `Column`. Раньше был `ReorderableListView`
/// внутри `Column` внутри `SliverToBoxAdapter` — это ломало layout
/// (`child.hasSize` + каскад NPE, раздел Журнала становился пустым после
/// создания первой заметки). Теперь — `SliverReorderableList` (sliver,
/// вставляется прямо в `CustomScrollView`/`SliverMainAxisGroup`):
/// - нет вложенного scrollable — layout корректный;
/// - drag через `ReorderableDragStartListener` (ручка `Icons.drag_handle`
///   в `JournalNoteCard.dragHandle`);
/// - автоскролл у краёв экрана работает (бонус — закрывает задачу
///   из шага 11);
/// - `onReorderItem(oldIndex, newIndex)` — новый callback
///   `SliverReorderableList` (deprecated `onReorder`), сам корректирует
///   `newIndex` при перетаскивании вниз — ручная корректировка не нужна.
///
/// ✅ ИЗМЕНЕНО (фикс вёрстки, баг 1): в `_buildNoteCard` вместо
/// `onMore: ...` передаётся `onLongPress: ...` — меню действий
/// открывается долгим тапом (кнопка «⋯» убрана из `JournalNoteCard`
/// на шаге 4/7). Имя параметра `onNoteMore` не переименовываем —
/// это публичный API (семантика «меню действий», триггер — long-press).
class JournalSectionsList extends StatelessWidget {
  final List<JournalSection> sections;

  /// Заметки, сгруппированные по sectionId. Родитель группирует.
  final Map<int, List<JournalNote>> notesBySection;

  /// Свёрнутые разделы (id). Хранилище — у родителя (persist на объект).
  final Set<int> collapsedSectionIds;

  /// Разрешить drag-reorder в пределах раздела.
  /// Родитель вычисляет: сорт «Вручную» + вид «Разделы» + фильтров нет
  /// + не bulk. При `false` — карточки без ручки драга.
  final bool allowReorder;

  final ValueChanged<JournalNote>? onNoteTap;
  final ValueChanged<JournalNote>? onNoteMore;
  final void Function(JournalNote note, bool value)? onCheckboxToggle;
  final ValueChanged<JournalSection>? onAddNote;
  final void Function(int sectionId, bool collapsed)? onToggleCollapse;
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
    // ✅ ИЗМЕНЕНО (фикс drag-reorder): SliverMainAxisGroup вместо Column.
    // Вставляется в `CustomScrollView.slivers` напрямую (в JournalTabShell).
    return SliverMainAxisGroup(
      slivers: [
        for (final section in sections) ...[
          SliverToBoxAdapter(
            child: JournalSectionHeader(
              section: section,
              noteCount: (notesBySection[section.id] ?? const <JournalNote>[]).length,
              isCollapsed: collapsedSectionIds.contains(section.id),
              color: JournalPalette.byIndex(section.colorIndex),
              onToggleCollapse: () => onToggleCollapse?.call(
                section.id,
                !collapsedSectionIds.contains(section.id),
              ),
              onAddNote: onAddNote == null ? null : () => onAddNote!(section),
            ),
          ),
          if (!collapsedSectionIds.contains(section.id)) ...[
            _buildNotesSliver(
              section,
              notesBySection[section.id] ?? const <JournalNote>[],
            ),
            const SliverToBoxAdapter(child: SizedBox(height: 8)),
          ],
        ],
      ],
    );
  }

  /// ✅ ИЗМЕНЕНО (фикс drag-reorder): sliver вместо Column.
  ///
  /// - пустой раздел → `SliverToBoxAdapter(JournalEmptyState.sectionIsEmpty)`;
  /// - `allowReorder: true` → `SliverReorderableList` (drag через ручку);
  /// - `allowReorder: false` → `SliverList` (без ручки).
  Widget _buildNotesSliver(JournalSection section, List<JournalNote> notes) {
    if (notes.isEmpty) {
      return SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 16),
          child: JournalEmptyState.sectionIsEmpty(
            onAdd: () => onAddNote?.call(section),
          ),
        ),
      );
    }
    final color = JournalPalette.byIndex(section.colorIndex);

    if (allowReorder) {
      // ✅ SliverReorderableList — drag через ручку (ReorderableDragStartListener
      // в JournalNoteCard.dragHandle). Автоскролл у краёв экрана работает.
      return SliverReorderableList(
        itemCount: notes.length,
        // ✅ ИЗМЕНЕНО (фикс deprecation): onReorder → onReorderItem.
        // Новый callback сам корректирует newIndex при перетаскивании
        // вниз (deprecated after v3.41.0-0.0.pre). Ручная корректировка
        // (if newIndex > oldIndex) newIndex -= 1 убрана — иначе была бы
        // двойная (off-by-one).
        onReorderItem: (oldIndex, newIndex) {
          onReorder?.call(section.id, oldIndex, newIndex);
        },
        itemBuilder: (_, i) =>
            _buildNoteCard(section, notes[i], color, index: i),
      );
    }

    // allowReorder: false — без drag (SliverList).
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (_, i) => _buildNoteCard(section, notes[i], color, index: null),
        childCount: notes.length,
      ),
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
      // ✅ ИЗМЕНЕНО (фикс вёрстки, баг 1): onMore → onLongPress.
      // В JournalNoteCard (шаг 4/7) кнопка «⋯» удалена, поле onMore
      // убрано. Меню действий открывается долгим тапом (InkWell.onLongPress).
      // Имя колбэка `onNoteMore` — публичный API, не переименовываем.
      onLongPress: onNoteMore == null ? null : () => onNoteMore!(note),
      onCheckboxToggle: onCheckboxToggle == null
          ? null
          : (v) => onCheckboxToggle!(note, v),
      // Ручка драга — только в reorder-режиме; index из itemBuilder.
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