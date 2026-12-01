// lib/analytics/achievements/models/achievement.dart

/// Метрика, на которую опирается достижение.
///
/// Enum (а не строки) — защита от опечаток на этапе компиляции.
/// Маппинг на поля `AnalyticsSnapshot`:
///  - [notes]             → `AnalyticsSnapshot.totalNotes`;
///  - [completedObjects]  → `AnalyticsSnapshot.completedObjects`;
///  - [activeDays]        → `AnalyticsSnapshot.activeDays`.
///
/// 📐 Заложено на расширение: новую метрику добавить = новый case здесь
/// + 1 case в `gamification_service._metricValue` (компилятор напомнит).
enum AchievementMetric {
  notes,
  completedObjects,
  activeDays,
}

/// Модель одного достижения (вехи).
///
/// ✅ Иммутабельная: все поля final. Не содержит логики «открыто/нет» —
/// это считает `GamificationService` (B2.3), а рисует
/// `AchievementCard` (B2.4). Модель — только данные.
///
/// 🍬 Тексты «пряниковые»: про то, что уже есть («уже привычка»),
/// не про «что не хватает».
///
/// 📐 Заложено на расширение:
///  - добавить `iconData` вместо `emoji` (или вместе) — опциональное
///    поле, старые вехи не сломаются;
///  - новые поля (`accentColor`, `categoryId` и т.п.) — опциональные
///    с `null`, вызовы в `kAchievements` не переписываются.
class Achievement {
  /// Уникальный ключ. Используется как ключ в SharedPreferences
  /// (дата первого срабатывания) и как `ValueKey` в списках.
  final String id;

  /// Эмодзи для визуала (🌱, 🏆, 🌳).
  final String emoji;

  /// Короткое название: «Первая мысль», «Неделя».
  final String title;

  /// Одна строка описания (нейтрально-позитивная).
  final String description;

  /// Порог срабатывания по [metric].
  final int threshold;

  /// По какой метрике считать.
  final AchievementMetric metric;

  const Achievement({
    required this.id,
    required this.emoji,
    required this.title,
    required this.description,
    required this.threshold,
    required this.metric,
  });
}

/// Каталог всех вех B2 (9 штук: 3 метрики × 3 порога).
///
/// Константный список — живёт в модели, не в сервисе: данные отделены
/// от логики. Порядок — от лёгкой к сложной внутри каждой метрики.
///
/// 🍬 Все тексты — про рост, не про недостаток.
/// 📝 Меняешь список тут — UI (`AchievementCard`, сетка в B2.7)
/// подхватывает автоматически.
const List<Achievement> kAchievements = <Achievement>[
  // --- Мысли ---
  Achievement(
    id: 'notes_1',
    emoji: '🌱',
    title: 'Первая мысль',
    description: 'Оставь первую мысль в любом объекте',
    threshold: 1,
    metric: AchievementMetric.notes,
  ),
  Achievement(
    id: 'notes_10',
    emoji: '📝',
    title: '10 мыслей',
    description: 'Десять мыслей — уже привычка',
    threshold: 10,
    metric: AchievementMetric.notes,
  ),
  Achievement(
    id: 'notes_100',
    emoji: '✨',
    title: '100 мыслей',
    description: 'Сотня мыслей — есть о чём вспомнить',
    threshold: 100,
    metric: AchievementMetric.notes,
  ),

  // --- Завершённые объекты ---
  Achievement(
    id: 'completed_1',
    emoji: '⭐',
    title: 'Первая победа',
    description: 'Заверши первый объект',
    threshold: 1,
    metric: AchievementMetric.completedObjects,
  ),
  Achievement(
    id: 'completed_5',
    emoji: '🏅',
    title: '5 завершено',
    description: 'Пять завершённых — рука набита',
    threshold: 5,
    metric: AchievementMetric.completedObjects,
  ),
  Achievement(
    id: 'completed_25',
    emoji: '🏆',
    title: '25 завершено',
    description: 'Двадцать пять — мастер своего дела',
    threshold: 25,
    metric: AchievementMetric.completedObjects,
  ),

  // --- Дни с приложением ---
  Achievement(
    id: 'days_3',
    emoji: '🌿',
    title: '3 дня вместе',
    description: 'Три дня с приложением — уже ритм',
    threshold: 3,
    metric: AchievementMetric.activeDays,
  ),
  Achievement(
    id: 'days_7',
    emoji: '🌳',
    title: 'Неделя',
    description: 'Неделя с приложением — привычка',
    threshold: 7,
    metric: AchievementMetric.activeDays,
  ),
  Achievement(
    id: 'days_30',
    emoji: '🌲',
    title: 'Месяц',
    description: 'Месяц — уже часть жизни',
    threshold: 30,
    metric: AchievementMetric.activeDays,
  ),
];