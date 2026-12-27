// lib/journal/widgets/journal_flat_list.dart
import 'package:flutter/material.dart';
import '../../database/app_database.dart';
import 'journal_note_card.dart';

/// ✅ НОВОЕ: вид «Лента» для Журнала (спека разд. 3, B3).
///
/// Плоский список заметок без секций. У карточки — цветная метка раздела
/// (корешок, через `sectionColor` в `JournalNoteCard`).
///
/// Отличия от `JournalSectionsList`:
/// - нет заголовков разделов и сворачивания;
/// - нет empty state на уровне раздела (пустые состояния — на уровне
///   всего журнала, ответственность родителя, шаг 16);
/// - нет drag-reorder (спека: драг — только «Ручную» + «Разделы» +
///   без фильтров + не bulk).
///
/// Скролл — на стороне родителя (этот виджет — `Column`, встраивается
/// внутрь общего `CustomScrollView` / `ListView`).
///
/// ✅ ИЗМЕНЕНО (фикс вёрстки, баг 1): в `_buildCard` убран `onMore` —
/// поле удалено из `JournalNoteCard` (шаг 4/7). Меню действий теперь
/// открывается долгим тапом: `onLongPress: onNoteLongPress ?? onNoteMore`.
/// Приоритет — `onNoteLongPress` (зарезервирован на фазу 2, bulk-выбор),
/// fallback — `onNoteMore` (меню действий; так же в `JournalSectionsList`,
/// шаг 5/7). Параметр `onNoteLongPress` сохранён (обратная совместимость).
class JournalFlatList extends StatelessWidget {
  final List<JournalNote> notes;

  /// Цвет раздела по sectionId. Передаёт родитель (шаг 16).
  /// Если id нет в map — fallback `Colors.grey` (не падаем на битых данных).
  final Map<int, Color> colorsBySectionId;

  final ValueChanged<JournalNote>? onNoteTap;
  final ValueChanged<JournalNote>? onNoteMore;
  final void Function(JournalNote note, bool value)? onCheckboxToggle;

  /// ✅ Резерв на фазу 2 (bulk-выбор по долгому тапу). Сейчас никем не
  /// передаётся — тогда fallback на `onNoteMore` (меню действий).
  final ValueChanged<JournalNote>? onNoteLongPress;

  const JournalFlatList({
    super.key,
    required this.notes,
    required this.colorsBySectionId,
    this.onNoteTap,
    this.onNoteMore,
    this.onCheckboxToggle,
    this.onNoteLongPress,
  });

  @override
  Widget build(BuildContext context) {
    if (notes.isEmpty) {
      // Пустые состояния — на уровне родителя (шаг 16).
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: notes.map(_buildCard).toList(),
    );
  }

  Widget _buildCard(JournalNote note) {
    final color = colorsBySectionId[note.sectionId] ?? Colors.grey;
    // ✅ Долгий тап: меню действий. Приоритет — onNoteLongPress
    // (зарезервирован на фазу 2 — bulk-выбор), fallback — onNoteMore
    // (меню действий; так же в JournalSectionsList, шаг 5/7).
    final ValueChanged<JournalNote>? longPress = onNoteLongPress ?? onNoteMore;
    return JournalNoteCard(
      key: ValueKey('flat_note_${note.id}'),
      note: note,
      sectionColor: color,
      onTap: onNoteTap == null ? null : () => onNoteTap!(note),
      onCheckboxToggle: onCheckboxToggle == null
          ? null
          : (v) => onCheckboxToggle!(note, v),
      onLongPress: longPress == null ? null : () => longPress(note),
      // dragHandle отсутствует — драг в «Ленте» запрещён по спеке.
    );
  }
}