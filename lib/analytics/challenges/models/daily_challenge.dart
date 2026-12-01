// lib/analytics/challenges/models/daily_challenge.dart
import '../../achievements/models/achievement.dart';

/// Модель челленджа дня — мягкой подсказки, что можно сделать сегодня.
///
/// 🍬 Философия «пряников»: это НЕ задача со штрафом за невыполнение.
/// Не выполнил — завтра будет другой, никаких «streak broken»,
/// никаких «вы подвели себя». Только идея-напоминание.
///
/// ✅ Иммутабельная. Выбор на день — детерминированный
/// ([dailyChallengeFor]), без хранения и без SharedPreferences.
///
/// 📐 Заложено на расширение (B3):
///  - поля [metric]/[target] — для отображения прогресса «сегодня».
///    В MVP оба null: прогресс не считается (нет данных «сколько
///    сегодня» в `AnalyticsSnapshot`). В B3 — расширить snapshot
///    двумя полями (`todayNotes` / `todayCompleted`), модель/UI готовы.
///  - новые поля (`accentColor`, `categoryId`) — опциональные, старые
///    челленджи в [kChallenges] не переписываются.
class DailyChallenge {
  /// Уникальный ключ (для ValueKey, логов, B3).
  final String id;

  /// Эмодзи для визуала.
  final String emoji;

  /// Короткое название: «Одна мысль», «Маленькая победа».
  final String title;

  /// Одна строка-идея, что можно сделать.
  final String description;

  /// По какой метрике считать прогресс.
  /// В MVP — null (прогресс не отображается). В B3 заполним.
  final AchievementMetric? metric;

  /// Порог выполнения (при не-null [metric]). В MVP — null.
  final int? target;

  const DailyChallenge({
    required this.id,
    required this.emoji,
    required this.title,
    required this.description,
    this.metric,
    this.target,
  });
}

/// Пул челленджей — 7 штук, недельный цикл.
///
/// Константный: живёт в модели, не в сервисе. Порядок фиксированный —
/// меняется только через правку файла (для B2 стабильно).
///
/// 🍬 Тексты — позитивные, разнообразные по типу действия
/// (оставить / завершить / перечитать / попробовать новое).
/// 📝 Меняешь пул тут — UI (`ChallengeCard`, B2.5) подхватывает
/// автоматически, длина цикла пересчитывается на лету.
const List<DailyChallenge> kChallenges = <DailyChallenge>[
  DailyChallenge(
    id: 'ch_thought',
    emoji: '🌱',
    title: 'Одна мысль',
    description: 'Оставь хотя бы одну мысль в любом активном объекте',
  ),
  DailyChallenge(
    id: 'ch_step',
    emoji: '🎯',
    title: 'Один шаг',
    description: 'Продвинь один объект — на шаг ближе к завершению',
  ),
  DailyChallenge(
    id: 'ch_reread',
    emoji: '📖',
    title: 'Прогулка по заметкам',
    description: 'Перечитай пару старых мыслей — вдруг что-то откликнется',
  ),
  DailyChallenge(
    id: 'ch_new_idea',
    emoji: '✨',
    title: 'Новая идея',
    description: 'Запиши идею, которая пришла в голову — пусть живёт',
  ),
  DailyChallenge(
    id: 'ch_other_category',
    emoji: '🎨',
    title: 'Смена ритма',
    description: 'Загляни в категорию, где давно не был',
  ),
  DailyChallenge(
    id: 'ch_pause',
    emoji: '🌿',
    title: 'Пауза',
    description: 'Просто посмотри свой прогресс — это тоже важно',
  ),
  DailyChallenge(
    id: 'ch_small_win',
    emoji: '🏆',
    title: 'Маленькая победа',
    description: 'Заверши самый маленький объект — короткий путь тоже путь',
  ),
];

/// Выбор челленджа на дату — детерминированный.
///
/// Один и тот же день → один и тот же челлендж, без хранения и без
/// `Random`. Смена дня → следующий по пулу.
///
/// Формула: `(YYYYMMDD) % kChallenges.length`. Год/месяц/день
/// кодируются в одно целое `year*10000 + month*100 + day` — простая,
/// читаемая, без DateTime-арифметики и краевых случаев часовых поясов.
///
/// 📐 Заложено на расширение: если понадобится выбор по «неделям»
/// или с приоритетами — менять только эту функцию, UI/сервис не
/// трогаются.
DailyChallenge dailyChallengeFor(DateTime date) {
  final key = date.year * 10000 + date.month * 100 + date.day;
  return kChallenges[key % kChallenges.length];
}