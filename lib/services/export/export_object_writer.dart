// lib/services/export/export_object_writer.dart
import '../../database/app_database.dart';
import 'export_sections.dart';

/// ✅ НОВОЕ (2/3): holder с данными «мыслей» и «журнала», сгруппированными
/// по `objectId` — грузится ОДИН раз в `buildCategoryReport` и используется
/// при обходе объектов. Убирает дублирующие запросы к БД.
class DetailsData {
  /// objectId → мысли объекта (хронологически — `createdAt ASC`).
  final Map<int, List<Note>> notesByObj;

  /// objectId → разделы журнала объекта (порядок `order ASC`).
  final Map<int, List<JournalSection>> sectionsByObj;

  /// objectId → заметки журнала объекта (задачи/факты).
  final Map<int, List<JournalNote>> journalNotesByObj;

  const DetailsData({
    required this.notesByObj,
    required this.sectionsByObj,
    required this.journalNotesByObj,
  });

  /// Пустой holder — когда `includeNotes == false && includeJournal == false`
  /// (или `db == null`). Позволяет не плодить null-проверки в writer'е.
  static const DetailsData empty = DetailsData(
    notesByObj: {},
    sectionsByObj: {},
    journalNotesByObj: {},
  );
}

/// Загружает мысли/журнал для всех [objects] (если [includeNotes] /
/// [includeJournal] включены). Если `db == null` или оба флага `false` —
/// возвращает [DetailsData.empty] (без запросов к БД).
Future<DetailsData> loadDetailsData({
  required AppDatabase? db,
  required List<HobbyObject> objects,
  required bool includeNotes,
  required bool includeJournal,
}) async {
  if (db == null || objects.isEmpty) return DetailsData.empty;
  if (!includeNotes && !includeJournal) return DetailsData.empty;

  final objectIds = objects.map((o) => o.id).toList();

  // Мысли — только если флаг включён.
  final notesByObj = <int, List<Note>>{};
  if (includeNotes) {
    final notes = await (db.select(db.notes)
          ..where((t) => t.objectId.isIn(objectIds)))
        .get();
    for (final n in notes) {
      notesByObj.putIfAbsent(n.objectId, () => []).add(n);
    }
  }

  // Журнал — разделы + заметки, только если флаг включён.
  final sectionsByObj = <int, List<JournalSection>>{};
  final journalNotesByObj = <int, List<JournalNote>>{};
  if (includeJournal) {
    final sections = await (db.select(db.journalSections)
          ..where((t) => t.objectId.isIn(objectIds)))
        .get();
    for (final s in sections) {
      sectionsByObj.putIfAbsent(s.objectId, () => []).add(s);
    }
    final journalNotes = await (db.select(db.journalNotes)
          ..where((t) => t.objectId.isIn(objectIds)))
        .get();
    for (final n in journalNotes) {
      journalNotesByObj.putIfAbsent(n.objectId, () => []).add(n);
    }
  }

  return DetailsData(
    notesByObj: notesByObj,
    sectionsByObj: sectionsByObj,
    journalNotesByObj: journalNotesByObj,
  );
}

/// Пишет объект + его подразделы в [buffer].
///
/// [objectLine] — уже готовая строка объекта (`  • 📚 Книга (...)` и т.п.).
/// [reviewLine] — опциональная строка отзыва (`    Отзыв: ...`) или `null`.
/// [objId] — id объекта (для поиска в [data]).
/// [includeNotes] / [includeJournal] — те же флаги, что в builder
/// (передаются сюда, чтобы не вычислять дважды; но `data` уже отфильтрован
/// по флагам — при `includeNotes=false` в `notesByObj` пусто).
///
/// Возвращает `true`, если у объекта были подразделы (мысли/журнал/отзыв) —
/// вызывающий использует это, чтобы решить, нужна ли пустая строка перед
/// следующим объектом (визуальная граница).
bool writeObjectWithDetails({
  required StringBuffer buffer,
  required String objectLine,
  required String? reviewLine,
  required int objId,
  required DetailsData data,
  required bool includeNotes,
  required bool includeJournal,
}) {
  // 1. Строка объекта (2 пробела — уровень объекта).
  buffer.writeln(objectLine);
  var hasDetails = false;

  // 2. Отзыв (для завершённых) — на уровне свойств объекта (4).
  if (reviewLine != null && reviewLine.isNotEmpty) {
    buffer.writeln(reviewLine);
    hasDetails = true;
  }

  // 3. Мысли — если флаг включён и есть данные для объекта.
  if (includeNotes) {
    final notes = data.notesByObj[objId];
    if (notes != null && notes.isNotEmpty) {
      for (final line in buildNotesLines(notes)) {
        buffer.writeln(line);
      }
      hasDetails = true;
    }
  }

  // 4. Журнал — если флаг включён и есть данные для объекта.
  if (includeJournal) {
    final sections = data.sectionsByObj[objId] ?? const <JournalSection>[];
    final journalNotes =
        data.journalNotesByObj[objId] ?? const <JournalNote>[];
    final lines = buildJournalLines(sections, journalNotes);
    if (lines.isNotEmpty) {
      for (final line in lines) {
        buffer.writeln(line);
      }
      hasDetails = true;
    }
  }

  return hasDetails;
}