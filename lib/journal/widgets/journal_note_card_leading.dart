// lib/journal/widgets/journal_note_card_leading.dart
import 'package:flutter/material.dart';
import '../../database/app_database.dart';

/// ✅ НОВОЕ (дробление `journal_note_card`, шаг 2/7): leading-иконка
/// карточки заметки. Вынесена из `_buildLeadingIcon` (был приватным
/// методом в `JournalNoteCard`) в публичный виджет.
///
/// - Задача (`type == task`) → `Checkbox` (value = isCompleted,
///   зелёный activeColor для выполненной — спека B3).
/// - Факт (`type == fact`) → иконка-закладка (`bookmark` если `isPinned`,
///   иначе `bookmark_border`; цвет — `primary` / `onSurfaceVariant`).
///
/// ✅ ИЗМЕНЕНО (фикс вёрстки, баг 1): у bookmark-иконки **убран**
/// `Padding(top: 4)`. В `JournalNoteCard` внутренний `Row` теперь
/// `crossAxisAlignment: center` (шаг 4/7) — bookmark центрируется точно
/// по вертикали без дополнительного сдвига. Checkbox и так центрируется.
///
/// Если `onCheckboxToggle == null` — Checkbox disabled (для задач без
/// обработчика). Для фактов параметр не используется.
class JournalNoteLeadingIcon extends StatelessWidget {
  final JournalNote note;
  final ValueChanged<bool>? onCheckboxToggle;

  const JournalNoteLeadingIcon({
    super.key,
    required this.note,
    this.onCheckboxToggle,
  });

  bool get _isTask => note.type == JournalNoteType.task;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    if (_isTask) {
      return Checkbox(
        value: note.isCompleted,
        onChanged: onCheckboxToggle == null
            ? null
            : (v) => onCheckboxToggle!(v ?? false),
        // ✅ Зелёный чек для выполненной задачи (спека, B3).
        activeColor: Colors.green,
        visualDensity: VisualDensity.compact,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      );
    }
    // Факт: иконка-закладка. ✅ Padding(top: 4) убран (фикс вёрстки,
    // баг 1) — родитель теперь Row(center), bookmark центрируется сам.
    return Icon(
      note.isPinned ? Icons.bookmark : Icons.bookmark_border,
      size: 18,
      color: note.isPinned ? cs.primary : cs.onSurfaceVariant,
    );
  }
}