// lib/services/export/export_sections.dart
import '../../database/app_database.dart';
import '../../utils/elapsed_time_formatter.dart';

/// ✅ ИЗМЕНЕНО (переделка форматирования): секции больше НЕ пишутся
/// отдельно в конце отчёта — функции возвращают готовые строки (с отступами),
/// которые вставляются ПОД КАЖДЫМ ОБЪЕКТОМ в его статусном разделе.
/// Объект упоминается один раз — нет дублей.
///
/// ✅ Иерархия отступов (симметрично, +2 пробела на уровень):
/// ```
/// 🔥 АКТИВНЫЕ:                  — 0, заголовок раздела
///   • 📚 Книга (с 01.01.2024)   — 2, объект
///     📝 Мысли:                 — 4, свойство объекта
///       • [дата] текст          — 6, содержимое мыслей
///     📓 Журнал:                — 4, свойство объекта
///       📁 📋 План:             — 6, раздел журнала
///         ☐ Задача              — 8, заметка (задача)
///           тело                — 10, доп. строка задачи
///         • Факт                — 8, заметка (факт)
/// ```
///
/// Если данных нет — возвращается пустой список (блок не вставляется).
/// Вызывающий (`export_report_builder`) сам решает, вставлять ли блоки.

/// Строки секции «Мысли из дневника» для одного объекта.
/// Пустой список — если мыслей нет. Хронологически (`createdAt ASC`).
List<String> buildNotesLines(List<Note> notes) {
  if (notes.isEmpty) return const [];
  final sorted = List<Note>.from(notes)
    ..sort((a, b) => a.createdAt.compareTo(b.createdAt));
  final out = <String>['    📝 Мысли:'];
  for (final n in sorted) {
    out.add('      • [${_formatTimestamp(n.createdAt)}] ${n.content}');
  }
  return out;
}

/// Строки секции «Журнал» для одного объекта.
/// Пустой список — если заметок нет (или нет ни одного раздела с заметками;
/// сироты-заметки без раздела пропускаются).
/// [sections] — разделы объекта (order ASC). [notes] — заметки объекта.
List<String> buildJournalLines(
  List<JournalSection> sections,
  List<JournalNote> notes,
) {
  if (notes.isEmpty) return const [];

  final sortedSections = List<JournalSection>.from(sections)
    ..sort((a, b) => a.order.compareTo(b.order));
  final notesBySection = <int, List<JournalNote>>{};
  for (final n in notes) {
    notesBySection.putIfAbsent(n.sectionId, () => []).add(n);
  }

  // Есть ли хоть один раздел с заметками? (иначе заголовок без содержимого.)
  var hasAny = false;
  for (final s in sortedSections) {
    if (notesBySection[s.id]?.isNotEmpty == true) {
      hasAny = true;
      break;
    }
  }
  if (!hasAny) return const [];

  final out = <String>['    📓 Журнал:'];
  for (final section in sortedSections) {
    final sectionNotes = notesBySection[section.id];
    if (sectionNotes == null || sectionNotes.isEmpty) continue;
    out.add('      📁 ${section.emoji} ${section.name}:');
    final sortedNotes = List<JournalNote>.from(sectionNotes)
      ..sort((a, b) {
        final c = a.order.compareTo(b.order);
        return c != 0 ? c : a.createdAt.compareTo(b.createdAt);
      });
    for (final n in sortedNotes) {
      out.addAll(_journalNoteLines(n));
    }
  }
  return out;
}

// ---------- Внутренние хелперы ----------

String _formatTimestamp(DateTime d) {
  final date = ElapsedTimeFormatter.formatShortDate(d);
  final h = d.hour.toString().padLeft(2, '0');
  final m = d.minute.toString().padLeft(2, '0');
  return '$date $h:$m';
}

/// Строки для одной заметки журнала (с отступами).
/// Задача: `        ☐ Задача` / `        ☑ Задача` (8 пробелов).
/// Факт:   `        • Факт`.
/// Body (если отличается от title): следующая строка с отступом +2 (10).
List<String> _journalNoteLines(JournalNote n) {
  final tags = (n.tags?.trim().isNotEmpty == true) ? ' 🏷️ ${n.tags}' : '';
  final title = (n.title ?? '').trim();
  final body = n.body.trim();
  final text = title.isNotEmpty ? title : body;
  final extraBody = (title.isNotEmpty && body.isNotEmpty && body != title)
      ? body
      : null;

  final String first;
  if (n.type == JournalNoteType.task) {
    first = '        ${n.isCompleted ? '☑' : '☐'} $text$tags';
  } else {
    first = '        • $text$tags';
  }
  if (extraBody == null) return [first];
  return [first, '          $extraBody'];
}