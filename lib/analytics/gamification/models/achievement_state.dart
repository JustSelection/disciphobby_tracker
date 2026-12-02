// lib/analytics/gamification/models/achievement_state.dart
import '../../achievements/models/achievement.dart';

/// Состояние одной вехи для UI.
///
/// ✅ Вынесено из `gamification_service.dart` в отдельный файл
/// (лимит 180 строк). Сервис реэкспортирует этот класс через
/// `export '../models/achievement_state.dart';` — внешние импорты
/// `import 'gamification_service.dart'` продолжают видеть
/// [AchievementState] без изменений.
///
/// ✅ Иммутабельная: все поля final. Считается сервисом
/// `GamificationService.achievementStates`, рисуется
/// `AchievementCard` (B2.4).
///
/// 🍬 [unlocked] не «снимается» обратно: если однажды достигнуто
/// (дата в prefs есть), остаётся true даже при падении [currentProgress]
/// (например, пользователь удалил объекты). Достигнутое не отнимаем.
///
/// 📐 Заложено на расширение: добавить `accentColor`, `isNew` — поля
/// с дефолтом, старые вызовы не переписываются.
class AchievementState {
  final Achievement achievement;
  final int currentProgress;
  final bool unlocked;
  final DateTime? firstUnlockedAt;

  const AchievementState({
    required this.achievement,
    required this.currentProgress,
    required this.unlocked,
    required this.firstUnlockedAt,
  });

  /// Подпись под описанием:
  ///  - открыто → «Открыто»;
  ///  - не открыто → «3 / 10» (текущий прогресс / порог).
  String get progressText =>
      unlocked ? 'Открыто' : '$currentProgress / ${achievement.threshold}';

  /// Прогресс 0..1 для визуала. У открытых — 1.0.
  double get progressRatio {
    if (unlocked) return 1.0;
    final t = achievement.threshold;
    if (t <= 0) return 1.0;
    return (currentProgress / t).clamp(0.0, 1.0);
  }
}