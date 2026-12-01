// lib/analytics/gamification/services/gamification_service.dart
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../achievements/models/achievement.dart';
import '../../challenges/models/daily_challenge.dart';
import '../../models/analytics_snapshot.dart';

/// Состояние одной вехи для UI.
///
/// ✅ Иммутабельная: все поля final. Считается сервисом
/// ([GamificationService.achievementStates]), рисуется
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

/// Сервис геймификации: флаг + расчёт состояний вех + челлендж дня.
///
/// ♻️ ПЕРЕИСПОЛЬЗУЕТ ПАТТЕРН `MultitaskingService` / `LaunchTrackerService`:
/// статический класс, `ValueNotifier` для реактивности, `SharedPreferences`
/// (НЕ БД — схема/миграции/backup/export не затрагиваются).
///
/// 🍬 Пряниковый дизайн:
///  - достижения только про «что есть», без «чего не хватает»;
///  - однажды открытая веха не снимается (см. [AchievementState.unlocked]);
///  - челлендж — мягкая подсказка, без штрафа за невыполнение.
///
/// 📐 Заложено на расширение (B3):
///  - `streakDays` / `todayProgress` для челленджей — сюда же, не в UI;
///  - доп. флаги (например, «показывать бейджи в dashboard») — отдельные
///    `ValueNotifier` рядом с [enabled].
class GamificationService {
  GamificationService._();

  static const String _kEnabled = 'analytics_gamification_enabled';
  static const String _kAchievedPrefix = 'analytics_achieved_at_';

  /// Реактивный флаг «геймификация включена».
  /// UI подписывается через ValueListenableBuilder (как у MultitaskingService).
  static final ValueNotifier<bool> enabled = ValueNotifier<bool>(false);

  static bool get isEnabled => enabled.value;

  /// Загружает флаг из SharedPreferences. Вызывать один раз при старте
  /// (B2.9 — в main.dart). По умолчанию — false (экспериментальная фича).
  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    enabled.value = prefs.getBool(_kEnabled) ?? false;
  }

  /// Переключить флаг. Возвращает новое значение.
  ///
  /// ⚠️ В отличие от `MultitaskingService.toggle` — БЕЗ диалогов
  /// и откатов: флаг не трогает БД, «безопасное» переключение.
  static Future<bool> toggle(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kEnabled, value);
    enabled.value = value;
    return value;
  }

  /// Челлендж дня — детерминированный выбор по текущей дате
  /// (см. `challenges/models/daily_challenge.dart`). Без хранения,
  /// без Random.
  static DailyChallenge todayChallenge() => dailyChallengeFor(DateTime.now());

  /// Состояния всех вех на основе текущего [snapshot].
  ///
  /// Читает даты срабатывания из SharedPreferences (асинхронно).
  /// Для каждой вехи:
  ///  - [AchievementState.currentProgress] — значение метрики;
  ///  - [AchievementState.unlocked] — true, если прогресс ≥ порог
  ///    ИЛИ дата срабатывания уже зафиксирована;
  ///  - [AchievementState.firstUnlockedAt] — дата первого срабатывания
  ///    (null — ещё не открыто).
  static Future<Map<String, AchievementState>> achievementStates(
    AnalyticsSnapshot snapshot,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    final result = <String, AchievementState>{};
    for (final a in kAchievements) {
      final value = _metricValue(a.metric, snapshot);
      final dateMs = prefs.getInt('$_kAchievedPrefix${a.id}');
      final firstUnlockedAt = dateMs != null
          ? DateTime.fromMillisecondsSinceEpoch(dateMs)
          : null;
      final unlocked = value >= a.threshold || firstUnlockedAt != null;
      result[a.id] = AchievementState(
        achievement: a,
        currentProgress: value,
        unlocked: unlocked,
        firstUnlockedAt: firstUnlockedAt,
      );
    }
    return result;
  }

  /// Зафиксировать в prefs дату срабатывания для новых открытых вех.
  ///
  /// Идемпотентно: если дата уже есть — не перезаписывается
  /// (сохраняем «первое» срабатывание). Вызывать после загрузки
  /// snapshot на экране аналитики (B2.7), чтобы «Открыто 1 декабря»
  /// не переставлялось при каждом рендере.
  static Future<void> refreshAchievements(AnalyticsSnapshot snapshot) async {
    final prefs = await SharedPreferences.getInstance();
    final nowMs = DateTime.now().millisecondsSinceEpoch;
    for (final a in kAchievements) {
      final key = '$_kAchievedPrefix${a.id}';
      if (prefs.getInt(key) != null) continue; // уже зафиксировано
      if (_metricValue(a.metric, snapshot) >= a.threshold) {
        await prefs.setInt(key, nowMs);
      }
    }
  }

  /// Маппинг enum → поле snapshot. Чистая функция, без побочек.
  /// 📐 Новая метрика = новый case здесь (компилятор напомнит).
  static int _metricValue(AchievementMetric metric, AnalyticsSnapshot s) {
    switch (metric) {
      case AchievementMetric.notes:
        return s.totalNotes;
      case AchievementMetric.completedObjects:
        return s.completedObjects;
      case AchievementMetric.activeDays:
        return s.activeDays;
    }
  }
}