// lib/analytics/integration/analytics_bridge.dart
import '../../database/app_database.dart';
import '../../repositories/category_repository.dart';
import '../../repositories/hobby_object_repository.dart';
import '../../repositories/note_repository.dart';              // ✅ NEW: для getAllNotes()
import '../models/analytics_snapshot.dart';
import '../services/launch_tracker_service.dart';

/// Мост между аналитикой и остальным приложением.
///
/// ✅ ЕДИНСТВЕННАЯ точка соприкосновения модуля `lib/analytics/`
/// с существующим кодом. Работает ТОЛЬКО на чтение:
///  - `CategoryRepository.getAllCategories()`;
///  - `HobbyObjectRepository.getObjectsByStatus(id, status)` × 4 статуса;
///  - `NoteRepository.getAllNotes()` — один запрос;
///  - `LaunchTrackerService` — уже in-memory геттеры (без чтения prefs).
///
/// ⚠️ НЕ трогает: `app_database.dart`, схему БД, миграции,
/// `backup_service.dart`, `export_service.dart`.
class AnalyticsBridge {
  final AppDatabase db;

  AnalyticsBridge(this.db);

  /// Собрать актуальный снимок метрик.
  Future<AnalyticsSnapshot> buildSnapshot() async {
    final categoryRepo = CategoryRepository(db);
    final objectRepo = HobbyObjectRepository(db);
    final noteRepo = NoteRepository(db);                       // ✅ NEW

    // 1) Категории.
    final categories = await categoryRepo.getAllCategories();

    // 2) Все заметки одним запросом через репозиторий
    // (✅ вместо прямого db.select(db.notes) — принцип «читать через
    // репозитории»).
    final allNotes = await noteRepo.getAllNotes();
    final notesPerObject = <int, int>{};
    for (final n in allNotes) {
      notesPerObject[n.objectId] = (notesPerObject[n.objectId] ?? 0) + 1;
    }

    // 3) Объекты по категориям + глобальные счётчики.
    final categoryStats = <CategoryAnalytics>[];
    int totalObjects = 0;
    int totalCompleted = 0;
    int totalActive = 0;
    int totalDeferred = 0;
    int totalQueued = 0;

    for (final c in categories) {
      // 4 запроса через репозиторий — так соблюдаем принцип «чтение
      // через репозиторий». Для MVP это ок; если категорий станет
      // много — оптимизируем в B3 (один запрос с группировкой).
      final completed = await objectRepo.getObjectsByStatus(
          c.id, HobbyObjectStatus.completed);
      final active = await objectRepo.getObjectsByStatus(
          c.id, HobbyObjectStatus.active);
      final deferred = await objectRepo.getObjectsByStatus(
          c.id, HobbyObjectStatus.deferred);
      final queued = await objectRepo.getObjectsByStatus(
          c.id, HobbyObjectStatus.queued);

      // 4) Заметки этой категории = сумма заметок её объектов.
      int notesInCategory = 0;
      for (final list in [completed, active, deferred, queued]) {
        for (final o in list) {
          notesInCategory += notesPerObject[o.id] ?? 0;
        }
      }

      final objectsInCategory =
          completed.length + active.length + deferred.length + queued.length;

      categoryStats.add(CategoryAnalytics(
        categoryId: c.id,
        name: c.name,
        emoji: c.emoji,
        objects: objectsInCategory,
        completed: completed.length,
        active: active.length,
        deferred: deferred.length,
        queued: queued.length,
        notes: notesInCategory,
      ));

      totalObjects += objectsInCategory;
      totalCompleted += completed.length;
      totalActive += active.length;
      totalDeferred += deferred.length;
      totalQueued += queued.length;
    }

    // 5) Снимок. Метрики запусков — из in-memory геттеров сервиса
    //    (без лишнего чтения prefs).
    return AnalyticsSnapshot(
      capturedAt: DateTime.now(),
      totalCategories: categories.length,
      totalObjects: totalObjects,
      totalNotes: allNotes.length,
      completedObjects: totalCompleted,
      activeObjects: totalActive,
      deferredObjects: totalDeferred,
      queuedObjects: totalQueued,
      totalLaunches: LaunchTrackerService.totalLaunches,
      firstLaunchAt: LaunchTrackerService.firstLaunchAt,
      activeDays: LaunchTrackerService.activeDays,
      daysSinceFirstLaunch: LaunchTrackerService.daysSinceFirstLaunch,
      categories: categoryStats,
    );
  }
}