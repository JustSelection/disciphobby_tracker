// lib/repositories/note_repository.dart
import 'package:drift/drift.dart';
import '../database/app_database.dart';

/// Репозиторий для надежного управления заметками дневника.
class NoteRepository {
  final AppDatabase db;

  NoteRepository(this.db);

  /// Получает все заметки конкретного объекта, отсортированные по дате (новые сверху)
  Future<List<Note>> getNotesByObjectId(int objectId) {
    return (db.select(db.notes)
          ..where((t) => t.objectId.equals(objectId))
          ..orderBy([
            (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
          ]))
        .get();
  }

  /// ✅ NEW: Получает ВСЕ заметки всех объектов, отсортированные по дате
  /// (новые сверху).
  ///
  /// Зачем: для аналитики (`AnalyticsBridge`) — подсчёт общего числа
  /// заметок и распределения по объектам без N+1 запросов.
  /// Не для UI-списков (там `getNotesByObjectId` по объекту).
  ///
  /// Обёртка над `db.select(db.notes)` — чтобы аналитика не лезла
  /// в `db.notes` напрямую, соблюдался принцип «читать через
  /// репозитории» (как `CategoryRepository` / `HobbyObjectRepository`).
  ///
  /// 📐 Заложено на расширение (B3): фильтры по дате (например,
  /// `getNotesSince(DateTime)`) — рядом, старые вызовы не ломаются.
  Future<List<Note>> getAllNotes() {
    return (db.select(db.notes)
          ..orderBy([
            (t) => OrderingTerm(expression: t.createdAt, mode: OrderingMode.desc),
          ]))
        .get();
  }

  /// Создает новую заметку для объекта
  Future<int> createNote({
    required int objectId,
    required String content,
  }) async {
    final companion = NotesCompanion.insert(
      objectId: objectId,
      content: content,
    );
    return await db.into(db.notes).insert(companion);
  }

  /// Обновляет текст существующей заметки
  Future<bool> updateNote(int id, String newContent) async {
    final companion = NotesCompanion(
      content: Value(newContent),
      updatedAt: Value(DateTime.now()),
    );
    final count = await (db.update(db.notes)..where((t) => t.id.equals(id)))
        .write(companion);
    return count > 0;
  }

  /// Удаляет заметку по ID
  Future<bool> deleteNote(int id) async {
    final count = await (db.delete(db.notes)..where((t) => t.id.equals(id))).go();
    return count > 0;
  }
}