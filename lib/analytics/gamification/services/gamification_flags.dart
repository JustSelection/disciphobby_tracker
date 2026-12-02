// lib/analytics/gamification/services/gamification_flags.dart
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Флаги геймификации: два независимых переключателя + миграция старого.
///
/// ✅ Вынесено из `gamification_service.dart` (лимит 180 строк).
/// Сервис реэкспортирует через `export 'gamification_flags.dart';`.
///
/// ✅ Обратная совместимость:
///  - [enabled] — агрегат (true, если ЛЮБОЙ из двух флагов включён);
///    старое поле `GamificationService.enabled` продолжает работать;
///  - [isAnyEnabled] — то же, что `enabled.value`;
///  - [setBoth] — эквивалент старого `toggle(v)`.
///
/// ✅ Миграция: при [load], если новых ключей нет, оба флага получают
/// старое значение `_kLegacyEnabled` (один раз, потом ключи пишутся).
/// Если старый флаг был включён → оба новых включены (пользователь
/// сразу видит обе фичи). Если выключен → оба выключены.
///
/// 📐 Заложено на расширение (B3): сюда же новые флаги (например,
/// «показывать бейджи в dashboard») — отдельные `ValueNotifier`.
class GamificationFlags {
  GamificationFlags._();

  static const String _kLegacyEnabled = 'analytics_gamification_enabled';
  static const String _kAchievements = 'analytics_achievements_enabled';
  static const String _kChallenge = 'analytics_challenge_enabled';

  /// ✅ Независимый флаг «Достижения».
  static final ValueNotifier<bool> achievementsEnabled =
      ValueNotifier<bool>(false);

  /// ✅ Независимый флаг «Челлендж дня».
  static final ValueNotifier<bool> challengeEnabled =
      ValueNotifier<bool>(false);

  /// ✅ Агрегат для обратной совместимости со старым `enabled`.
  static final ValueNotifier<bool> enabled = ValueNotifier<bool>(false);

  static bool get isAnyEnabled =>
      achievementsEnabled.value || challengeEnabled.value;

  /// Загружает оба флага + миграция старого единого ключа.
  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    final hasNew = prefs.containsKey(_kAchievements) ||
        prefs.containsKey(_kChallenge);
    if (!hasNew) {
      // ✅ Миграция: старый единый флаг → оба новых.
      final legacy = prefs.getBool(_kLegacyEnabled) ?? false;
      await prefs.setBool(_kAchievements, legacy);
      await prefs.setBool(_kChallenge, legacy);
    }
    achievementsEnabled.value = prefs.getBool(_kAchievements) ?? false;
    challengeEnabled.value = prefs.getBool(_kChallenge) ?? false;
    _syncAggregate();
  }

  /// Переключить «Достижения». Возвращает новое значение.
  static Future<bool> setAchievements(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kAchievements, value);
    achievementsEnabled.value = value;
    _syncAggregate();
    return value;
  }

  /// Переключить «Челлендж дня». Возвращает новое значение.
  static Future<bool> setChallenge(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kChallenge, value);
    challengeEnabled.value = value;
    _syncAggregate();
    return value;
  }

  /// ✅ Обратная совместимость со старым `toggle(v)`:
  /// ставит ОБА флага в [value].
  static Future<bool> setBoth(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_kAchievements, value);
    await prefs.setBool(_kChallenge, value);
    achievementsEnabled.value = value;
    challengeEnabled.value = value;
    _syncAggregate();
    return value;
  }

  /// Синхронизация агрегата [enabled] с двумя флагами.
  static void _syncAggregate() {
    enabled.value = achievementsEnabled.value || challengeEnabled.value;
  }
}