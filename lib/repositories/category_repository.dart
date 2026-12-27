// lib/repositories/category_repository.dart
import 'package:drift/drift.dart';
import '../database/app_database.dart';

/// Репозиторий для надежного управления категориями.
class CategoryRepository {
  final AppDatabase db;

  CategoryRepository(this.db);

  /// ✅ ИЗМЕНЕНО (3/6, drag-reorder категорий): сортировка
  /// `order ASC, createdAt DESC, id DESC`.
  ///  - После миграции 3→4: у всех `order = 0` → порядок по `createdAt DESC`
  ///    (сохраняет текущее поведение — новые сверху).
  ///  - После drag-reorder: `order = 0,1,2,…` → порядок по `order`.
  ///  - `id DESC` — tiebreaker при равных `createdAt` (детерминизм, как в
  ///    `journal_tab_helpers.sortNotes`).
  ///
  /// ✅ НОВОЕ: Реактивный поток всех категорий.
  /// Автоматически эмитит новый список при любом изменении таблицы categories в БД.
  Stream<List<Category>> watchAllCategories() {
    return (db.select(db.categories)
          ..orderBy([
            (t) => OrderingTerm(expression: t.order, mode: OrderingMode.asc),
            (t) => OrderingTerm(
                expression: t.createdAt, mode: OrderingMode.desc),
            (t) => OrderingTerm(expression: t.id, mode: OrderingMode.desc),
          ]))
        .watch(); // ← Ключевое изменение: .watch() вместо .get()
  }

  /// ✅ ИЗМЕНЕНО (3/6): сортировка `order ASC, createdAt DESC, id DESC`
  /// (та же, что в watchAllCategories — для консистентности).
  /// Получает все категории.
  /// (Оставляем для обратной совместимости)
  Future<List<Category>> getAllCategories() {
    return (db.select(db.categories)
          ..orderBy([
            (t) => OrderingTerm(expression: t.order, mode: OrderingMode.asc),
            (t) => OrderingTerm(
                expression: t.createdAt, mode: OrderingMode.desc),
            (t) => OrderingTerm(expression: t.id, mode: OrderingMode.desc),
          ]))
        .get();
  }

  /// Создает новую категорию и возвращает её сгенерированный ID
  ///
  /// ✅ Без изменений (3/6): `order` не указываем — сработает default 0
  /// (из схемы `Categories.order`). `createdAt = сейчас` → при сортировке
  /// `order ASC, createdAt DESC` новая категория попадает сверху (как раньше).
  Future<int> createCategory({
    required String name,
    required String emoji,
  }) async {
    final companion = CategoriesCompanion.insert(
      name: name,
      emoji: emoji,
    );
    return await db.into(db.categories).insert(companion);
  }

  /// Обновляет название или эмодзи существующей категории
  Future<bool> updateCategory(int id, String newName, String newEmoji) async {
    final companion = CategoriesCompanion(
      name: Value(newName),
      emoji: Value(newEmoji),
      updatedAt: Value(DateTime.now()),
    );
    final count = await (db.update(db.categories)..where((t) => t.id.equals(id)))
        .write(companion);
    return count > 0;
  }

  /// Удаляет категорию по ID
  Future<bool> deleteCategory(int id) async {
    final count = await (db.delete(db.categories)..where((t) => t.id.equals(id))).go();
    return count > 0;
  }

  /// ✅ НОВОЕ (3/6): массовое обновление `order` категорий.
  ///
  /// [orderedIds] — id категорий в НОВОМ порядке (индекс = новый order).
  /// Пишет `order = index` (0, 1, 2, …) для каждой. Один батч (одна
  /// транзакция) — быстрее и атомарнее, чем N отдельных update.
  ///
  /// Вызывается из `CategoryGridWidget` при drop в reorder-режиме.
  /// Stream (`watchAllCategories`) эмитит новый порядок автоматически.
  Future<void> updateCategoriesOrder(List<int> orderedIds) async {
    if (orderedIds.isEmpty) return;
    await db.batch((batch) {
      for (var i = 0; i < orderedIds.length; i++) {
        batch.update(
          db.categories,
          CategoriesCompanion(order: Value(i)),
          where: (t) => t.id.equals(orderedIds[i]),
        );
      }
    });
  }
}