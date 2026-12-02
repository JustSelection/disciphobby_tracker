// lib/analytics/gamification/services/gamification_service.dart
import 'package:flutter/foundation.dart'; // ✅ ValueNotifier
import 'package:shared_preferences/shared_preferences.dart';

import '../../achievements/models/achievement.dart';
import '../../challenges/models/daily_challenge.dart';
import '../../models/analytics_snapshot.dart';
import '../models/achievement_state.dart'; // ✅ FIX: для использования в этом файле
import 'gamification_flags.dart';         // ✅ флаги (шаг 5)

// ✅ Реэкспорт для внешних импортов `gamification_service.dart`:
// `analytics_screen.dart` и др. продолжают видеть [AchievementState]
// и [GamificationFlags] без правок.
// ⚠️ `export` НЕ приносит имена в этот файл — для этого нужен `import`
// выше (см. FIX).
export '../models/achievement_state.dart';
export 'gamification_flags.dart';

/// Сервис геймификации: флаги (через [GamificationFlags]) + расчёт
/// состояний вех + челлендж дня.
///
/// ✅ Вынесено (лимит 180 строк):
///  - [AchievementState] → `models/achievement_state.dart` (шаг 4);
///  - флаги (`enabled` / `achievementsEnabled` / `challengeEnabled` /
///    `load` / миграция) → `services/gamification_flags.dart` (шаг 5).
///  Этот файл — фасад: оставленное API 100% обратно совместимо,
///  новых импортов/вызовов у клиентов не требуется.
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
///  - доп. флаги — отдельные `ValueNotifier` в `GamificationFlags`.
class GamificationService {
  GamificationService._();

  static const String _kAchievedPrefix = 'analytics_achieved_at_';

  // --- ✅ Флаги (делегаты в GamificationFlags) --------------------------

  /// Агрегат «включён хоть один блок» — обратная совместимость со
  /// старым единым флагом. Для точечной реактивности на каждую фичу
  /// использовать [achievementsEnabled] / [challengeEnabled].
  static ValueNotifier<bool> get enabled => GamificationFlags.enabled;

  /// ✅ Новое: флаг «Достижения» (для шага 7 — отдельный тумблер).
  static ValueNotifier<bool> get achievementsEnabled =>
      GamificationFlags.achievementsEnabled;

  /// ✅ Новое: флаг «Челлендж дня» (для шага 7 — отдельный тумблер).
  static ValueNotifier<bool> get challengeEnabled =>
      GamificationFlags.challengeEnabled;

  /// `true`, если включён хотя бы один блок геймификации.
  static bool get isEnabled => GamificationFlags.isAnyEnabled;

  /// Загружает флаги из SharedPreferences (с миграцией старого ключа).
  /// Вызывать один раз при старте (B2.9 — в `main.dart`).
  static Future<void> load() => GamificationFlags.load();

  /// ✅ Старое поведение: ставит ОБА флага в [value].
  /// Возвращает новое значение. Для раздельного управления —
  /// [toggleAchievements] / [toggleChallenge].
  static Future<bool> toggle(bool value) => GamificationFlags.setBoth(value);

  /// ✅ Новое: переключить только «Достижения».
  static Future<bool> toggleAchievements(bool value) =>
      GamificationFlags.setAchievements(value);

  /// ✅ Новое: переключить только «Челлендж дня».
  static Future<bool> toggleChallenge(bool value) =>
      GamificationFlags.setChallenge(value);

  // --- Расчёт состояний вех / челлендж --------------------------------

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
  /// snapshot на экране аналитики (B2.7).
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