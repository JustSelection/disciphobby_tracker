// lib/journal/widgets/journal_type_selector.dart
import 'package:flutter/material.dart';
import '../../database/app_database.dart';

/// ✅ НОВОЕ: сегмент-контрол [📌 Факт] [☑ Задача] в листе редактора
/// заметки (спека разд. 4, поле 1).
///
/// Дефолт = последний использованный тип в объекте — за это отвечает
/// вызывающий код (передаёт `preselectedType` в `showJournalEditorSheet`,
/// шаг 17d). Сам сегмент stateless.
///
/// `SegmentedButton` из Material 3 — единый стиль с остальным UI.
class JournalTypeSelector extends StatelessWidget {
  final JournalNoteType value;
  final ValueChanged<JournalNoteType> onChanged;

  const JournalTypeSelector({
    super.key,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return SegmentedButton<JournalNoteType>(
      segments: const [
        ButtonSegment<JournalNoteType>(
          value: JournalNoteType.fact,
          label: Text('📌 Факт'),
        ),
        ButtonSegment<JournalNoteType>(
          value: JournalNoteType.task,
          label: Text('☑ Задача'),
        ),
      ],
      selected: {value},
      onSelectionChanged: (s) => onChanged(s.first),
      showSelectedIcon: false,
    );
  }
}