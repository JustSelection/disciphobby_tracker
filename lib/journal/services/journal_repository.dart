// lib/journal/services/journal_repository.dart
import 'package:drift/drift.dart';
import '../../database/app_database.dart';
import '../utils/journal_constants.dart';

/// ✅ НОВОЕ: слой данных Журнала. Разделы + заметки (факты/задачи).
/// UI и undo-тосты — отдельно (journal_undo_service + виджеты).
/// Прямых зависимостей от Flutter нет — легко тестируется.
class JournalRepository {
  final AppDatabase db;
  JournalRepository(this.db);

  // ---------- РАЗДЕЛЫ ----------

  /// Все разделы объекта, по пользовательскому порядку (`order`).
  Future<List<JournalSection>> getSectionsByObject(int objectId) {
    return (db.select(db.journalSections)
          ..where((t) => t.objectId.equals(objectId))
          ..orderBy([
            (t) => OrderingTerm(expression: t.order),
            (t) => OrderingTerm(expression: t.createdAt),
          ]))
        .get();
  }

  Future<JournalSection?> _findInbox(int objectId) async {
    final sections = await getSectionsByObject(objectId);
    for (final s in sections) {
      if (s.name == JournalInbox.name && s.emoji == JournalInbox.emoji) return s;
    }
    return null;
  }

  /// Находит «Входящие» или создаёт (идемпотентно). Обычный раздел в БД.
  Future<JournalSection> ensureInbox(int objectId) async {
    final existing = await _findInbox(objectId);
    if (existing != null) return existing;
    final sections = await getSectionsByObject(objectId);
    final maxOrder = sections.isEmpty ? 0 : sections.last.order;
    final id = await db.into(db.journalSections).insert(
      JournalSectionsCompanion.insert(
        objectId: objectId,
        name: JournalInbox.name,
        emoji: Value(JournalInbox.emoji),
        colorIndex: Value(JournalInbox.colorIndex),
        order: Value(maxOrder + 1),
      ),
    );
    return (db.select(db.journalSections)..where((t) => t.id.equals(id))).getSingle();
  }

  /// Создаёт раздел. Дефолтный эмодзи — если пользователь не выбрал сам.
  Future<int> createSection({
    required int objectId,
    required String name,
    String emoji = JournalSectionDefaults.emoji,
    int colorIndex = JournalSectionDefaults.colorIndex,
  }) async {
    final sections = await getSectionsByObject(objectId);
    final maxOrder = sections.isEmpty ? 0 : sections.last.order;
    return db.into(db.journalSections).insert(
      JournalSectionsCompanion.insert(
        objectId: objectId,
        name: name,
        emoji: Value(emoji),
        colorIndex: Value(colorIndex),
        order: Value(maxOrder + 1),
      ),
    );
  }

  /// Обновляет имя/эмодзи/цвет раздела. Null = «не менять поле».
  Future<void> updateSection(int id, {String? name, String? emoji, int? colorIndex}) async {
    final c = JournalSectionsCompanion(
      name: name != null ? Value(name) : const Value.absent(),
      emoji: emoji != null ? Value(emoji) : const Value.absent(),
      colorIndex: colorIndex != null ? Value(colorIndex) : const Value.absent(),
      updatedAt: Value(DateTime.now()),
    );
    await (db.update(db.journalSections)..where((t) => t.id.equals(id))).write(c);
  }

  /// Удаляет раздел. transferToInbox=true → заметки уходят во «Входящие»
  /// (дефолт по спеке); false → удаляются вместе с разделом.
  Future<void> deleteSection(
    int id, {
    required int objectId,
    bool transferToInbox = true,
  }) async {
    if (transferToInbox) {
      final inbox = await ensureInbox(objectId);
      if (inbox.id != id) {
        await (db.update(db.journalNotes)..where((t) => t.sectionId.equals(id))).write(
          JournalNotesCompanion(
            sectionId: Value(inbox.id),
            updatedAt: Value(DateTime.now()),
          ),
        );
      }
    } else {
      await (db.delete(db.journalNotes)..where((t) => t.sectionId.equals(id))).go();
    }
    await (db.delete(db.journalSections)..where((t) => t.id.equals(id))).go();
  }

  /// Обмен порядка двух разделов (стрелки ↑↓ в управлении разделами).
  Future<void> swapSectionOrder(JournalSection a, JournalSection b) async {
    await db.transaction(() async {
      await (db.update(db.journalSections)..where((t) => t.id.equals(a.id))).write(
        JournalSectionsCompanion(order: Value(b.order), updatedAt: Value(DateTime.now())),
      );
      await (db.update(db.journalSections)..where((t) => t.id.equals(b.id))).write(
        JournalSectionsCompanion(order: Value(a.order), updatedAt: Value(DateTime.now())),
      );
    });
  }

  // ---------- ЗАМЕТКИ ----------

  /// Все заметки объекта, по `order` и дате создания.
  Future<List<JournalNote>> getNotesByObject(int objectId) {
    return (db.select(db.journalNotes)
          ..where((t) => t.objectId.equals(objectId))
          ..orderBy([
            (t) => OrderingTerm(expression: t.order),
            (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
          ]))
        .get();
  }

  Future<int> createNote({
    required int objectId,
    required int sectionId,
    required JournalNoteType type,
    required String body,
    String? title,
    String? tags,
    bool isPinned = false,
    bool isReminder = false,
    bool isSpoiler = false,
  }) async {
    final notes = await getNotesByObject(objectId);
    final maxOrder = notes.isEmpty
        ? 0
        : notes.map((n) => n.order).reduce((a, b) => a > b ? a : b);
    return db.into(db.journalNotes).insert(
      JournalNotesCompanion.insert(
        objectId: objectId,
        sectionId: sectionId,
        body: body,
        type: Value(type),
        title: Value(title),
        tags: Value(tags),
        isPinned: Value(isPinned),
        isReminder: Value(isReminder),
        isSpoiler: Value(isSpoiler),
        order: Value(maxOrder + 1),
      ),
    );
  }

  /// Частичное обновление. Null = «не менять поле».
  Future<void> updateNote(
    int id, {
    String? title,
    String? body,
    String? tags,
    int? sectionId,
    JournalNoteType? type,
    bool? isPinned,
    bool? isReminder,
    bool? isSpoiler,
  }) async {
    final c = JournalNotesCompanion(
      title: title != null ? Value(title) : const Value.absent(),
      body: body != null ? Value(body) : const Value.absent(),
      tags: tags != null ? Value(tags) : const Value.absent(),
      sectionId: sectionId != null ? Value(sectionId) : const Value.absent(),
      type: type != null ? Value(type) : const Value.absent(),
      isPinned: isPinned != null ? Value(isPinned) : const Value.absent(),
      isReminder: isReminder != null ? Value(isReminder) : const Value.absent(),
      isSpoiler: isSpoiler != null ? Value(isSpoiler) : const Value.absent(),
      updatedAt: Value(DateTime.now()),
    );
    await (db.update(db.journalNotes)..where((t) => t.id.equals(id))).write(c);
  }

  Future<void> toggleCompleted(int id, bool value) async {
    await (db.update(db.journalNotes)..where((t) => t.id.equals(id))).write(
      JournalNotesCompanion(
        isCompleted: Value(value),
        updatedAt: Value(DateTime.now()),
      ),
    );
  }

  /// Удаляет и возвращает снимок — для undo-тоста «Удалено · Отменить».
  Future<JournalNote?> deleteNoteReturning(int id) async {
    final n = await (db.select(db.journalNotes)..where((t) => t.id.equals(id)))
        .getSingleOrNull();
    if (n == null) return null;
    await (db.delete(db.journalNotes)..where((t) => t.id.equals(id))).go();
    return n;
  }

  /// Восстанавливает заметку из снимка (undo). Возвращает новый id.
  /// Поля сохраняются полностью, id выделяется заново (внешних ссылок
  /// на id заметки в схеме нет — безопасно).
  Future<int> restoreNote(JournalNote n) async {
    return db.into(db.journalNotes).insert(
      JournalNotesCompanion.insert(
        objectId: n.objectId,
        sectionId: n.sectionId,
        body: n.body,
        type: Value(n.type),
        title: Value(n.title),
        tags: Value(n.tags),
        isPinned: Value(n.isPinned),
        isReminder: Value(n.isReminder),
        isSpoiler: Value(n.isSpoiler),
        isCompleted: Value(n.isCompleted),
        order: Value(n.order),
      ),
    );
  }

  /// Число открытых задач (бейдж таба «Журнал», спека разд. 2).
  /// Простая реализация: грузим заметки объекта и фильтруем в Dart.
  /// Для типичных объёмов (десятки-сотни заметок) — быстро; при росте
  /// можно переписать на SQL-агрегат, не меняя сигнатуру.
  Future<int> countOpenTasks(int objectId) async {
    final notes = await getNotesByObject(objectId);
    return notes
        .where((n) => n.type == JournalNoteType.task && !n.isCompleted)
        .length;
  }
}