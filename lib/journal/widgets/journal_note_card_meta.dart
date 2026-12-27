// lib/journal/widgets/journal_note_card_meta.dart
import 'package:flutter/material.dart';
import '../../database/app_database.dart';

/// ✅ НОВОЕ (дробление `journal_note_card`, шаг 3/7): теги, мета-строка
/// и формат даты для карточки заметки. Вынесены из приватных методов
/// `JournalNoteCard` (`_buildTags`, `_buildMeta`, `_formatMetaDate`) в
/// публичные виджеты/функцию — код байт-в-байт.
///
/// Состав:
/// - `JournalNoteTags` — `Wrap` чипов `#tag` (парсинг: split(',') → trim →
///   not empty). Пустой список → `SizedBox.shrink()` (как было).
/// - `JournalNoteMetaRow` — мета-строка «дата · 📌» (📌 — если `isReminder`).
///   `metaDate` — опционально: если null, форматируется `createdAt`.
/// - `formatJournalMetaDate` — «d MMM» русскими сокращениями, без intl.

/// ✅ Теги: строка через запятую → список чипов `#tag`.
/// Пустой список (или только пробелы/запятые) → `SizedBox.shrink()`.
class JournalNoteTags extends StatelessWidget {
  final String rawTags;

  const JournalNoteTags({super.key, required this.rawTags});

  @override
  Widget build(BuildContext context) {
    final parts = rawTags
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    if (parts.isEmpty) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: parts
          .map((t) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: cs.secondaryContainer.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '#$t',
                  style: TextStyle(
                    fontSize: 11,
                    color: cs.onSecondaryContainer,
                    height: 1.2,
                  ),
                ),
              ))
          .toList(),
    );
  }
}

/// ✅ Мета-строка карточки: дата · 📌 (если `isReminder`).
/// «Сессия» не показывается — поля в схеме нет (см. анализ шага 9).
class JournalNoteMetaRow extends StatelessWidget {
  final JournalNote note;

  /// Готовая строка даты. Если null — форматируем `createdAt`
  /// через `formatJournalMetaDate`.
  final String? metaDate;

  const JournalNoteMetaRow({
    super.key,
    required this.note,
    this.metaDate,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dateStr = metaDate ?? formatJournalMetaDate(note.createdAt);
    final items = <String>[dateStr];
    if (note.isReminder) items.add('📌');
    return Text(
      items.join(' · '),
      style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant, height: 1.2),
    );
  }
}

/// ✅ Простой формат «d MMM» (русские сокращения). Без intl/локали.
/// Публичная — может пригодиться в других местах (лист чтения и т.п.).
String formatJournalMetaDate(DateTime d) {
  const months = [
    'янв', 'фев', 'мар', 'апр', 'мая', 'июн',
    'июл', 'авг', 'сен', 'окт', 'ноя', 'дек',
  ];
  return '${d.day} ${months[d.month - 1]}';
}