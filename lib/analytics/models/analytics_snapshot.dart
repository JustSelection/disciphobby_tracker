// lib/analytics/models/analytics_snapshot.dart

/// Снимок аналитических метрик приложения.
///
/// ✅ Иммутабельная модель (все поля final) — собирается мостом
/// (AnalyticsBridge), отдаётся в UI. Никакой логики, только данные.
///
/// 📐 Заложено на расширение:
///  - [categories] — список CategoryAnalytics, легко добавить новые поля
///    без ломки старых вызовов (все через конструктор с required);
///  - новые глобальные метрики добавляются как поля с дефолтом в
///    `AnalyticsSnapshot.empty()` — сигнатура `const` сохраняется.
class AnalyticsSnapshot {
  /// Момент сбора данных (для отображения «обновлено в HH:mm»).
  final DateTime capturedAt;

  // --- Глобальные метрики (счёт по всему приложению) ---
  /// Общее число категорий.
  final int totalCategories;
  /// Общее число объектов (все статусы).
  final int totalObjects;
  /// Общее число заметок (мыслей) во всех объектах.
  final int totalNotes;
  /// Число завершённых объектов.
  final int completedObjects;
  /// Число активных объектов.
  final int activeObjects;
  /// Число отложенных объектов.
  final int deferredObjects;
  /// Число объектов в очереди.
  final int queuedObjects;

  // --- Метрики запусков (LaunchTrackerService) ---
  /// Сколько раз приложение запускалось.
  final int totalLaunches;
  /// Когда приложение запущено впервые (null — нет данных).
  final DateTime? firstLaunchAt;
  /// Сколько разных дней пользователь заходил (уникальные даты).
  final int activeDays;
  /// Дней с первого запуска (0 — если данных нет).
  final int daysSinceFirstLaunch;

  // --- По категориям ---
  /// Разбивка метрик по каждой категории.
  final List<CategoryAnalytics> categories;

  const AnalyticsSnapshot({
    required this.capturedAt,
    required this.totalCategories,
    required this.totalObjects,
    required this.totalNotes,
    required this.completedObjects,
    required this.activeObjects,
    required this.deferredObjects,
    required this.queuedObjects,
    required this.totalLaunches,
    required this.firstLaunchAt,
    required this.activeDays,
    required this.daysSinceFirstLaunch,
    required this.categories,
  });

  /// Пустой снимок — начальное состояние до первого `load()`.
  /// Также используется, если что-то пошло не так при сборке —
  /// UI не падает, показывает нули.
  factory AnalyticsSnapshot.empty() {
    return AnalyticsSnapshot(
      capturedAt: DateTime.now(),
      totalCategories: 0,
      totalObjects: 0,
      totalNotes: 0,
      completedObjects: 0,
      activeObjects: 0,
      deferredObjects: 0,
      queuedObjects: 0,
      totalLaunches: 0,
      firstLaunchAt: null,
      activeDays: 0,
      daysSinceFirstLaunch: 0,
      categories: const [],
    );
  }
}

/// Аналитика одной категории.
///
/// ✅ Иммутабельная модель, 1:1 с строками диаграммы и карточки
/// в `analytics_category_breakdown.dart`.
class CategoryAnalytics {
  final int categoryId;
  final String name;
  final String emoji;

  /// Всего объектов в категории (все статусы).
  final int objects;
  final int completed;
  final int active;
  final int deferred;
  final int queued;

  /// Всего заметок в объектах этой категории.
  final int notes;

  const CategoryAnalytics({
    required this.categoryId,
    required this.name,
    required this.emoji,
    required this.objects,
    required this.completed,
    required this.active,
    required this.deferred,
    required this.queued,
    required this.notes,
  });
}