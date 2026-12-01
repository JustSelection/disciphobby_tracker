// lib/analytics/services/launch_tracker_service.dart
import 'package:shared_preferences/shared_preferences.dart';

/// Сервис учёта запусков приложения для аналитики.
///
/// ♻️ ПЕРЕИСПОЛЬЗУЕТ ПАТТЕРН существующих сервисов:
///  - статический класс с `load()` при старте (как `MultitaskingService.load()`
///    и `ThemeService`);
///  - `SharedPreferences`, НЕ БД — схема `app_database.dart` не меняется,
///    `backup_service` не затрагивается.
///
/// Что считает:
///  - [totalLaunches]        — всего запусков (инкремент на каждый старт);
///  - [firstLaunchAt]        — дата первого запуска (null до первого старта);
///  - [activeDays]           — сколько РАЗНЫХ дней пользователь заходил;
///  - [daysSinceFirstLaunch] — сколько дней прошло с первого запуска.
///
/// 🍬 Философия «пряников»: сервис НЕ считает пропуски, НЕ хранит
/// «streak», НЕ сигнализирует «вы давно не заходили». Только позитив:
/// «сколько раз ты возвращался / сколько дней ты с приложением».
///
/// Хранение:
///  - `analytics_total_launches`      : int;
///  - `analytics_first_launch_at_ms`  : int (millisecondsSinceEpoch);
///  - `analytics_launch_dates`        : `List<String>` ('YYYY-MM-DD'),
///    только уникальные дни, ограничено [_maxStoredDates] (365).
///    Ограничение — чтобы prefs не разрастались бесконечно.
class LaunchTrackerService {
  LaunchTrackerService._();

  static const String _kTotal = 'analytics_total_launches';
  static const String _kFirstMs = 'analytics_first_launch_at_ms';
  static const String _kDates = 'analytics_launch_dates';

  /// Сколько последних уникальных дат держим в памяти (365 = 1 год).
  static const int _maxStoredDates = 365;

  static int _total = 0;
  static DateTime? _first;
  static List<String> _dates = const [];

  static int get totalLaunches => _total;
  static DateTime? get firstLaunchAt => _first;
  static int get activeDays => _dates.length;

  /// Дней с первого запуска. 0 — если данных нет.
  /// Считаем по календарным дням (не по часам), чтобы «сегодня» = 0.
  static int get daysSinceFirstLaunch {
    final f = _first;
    if (f == null) return 0;
    final now = DateTime.now();
    final a = DateTime(f.year, f.month, f.day);
    final b = DateTime(now.year, now.month, now.day);
    final diff = b.difference(a).inDays;
    return diff < 0 ? 0 : diff;
  }

  /// Вызывается ОДИН раз при старте приложения (в `main`, до `runApp`).
  /// И читает состояние, и фиксирует текущий запуск (атомарно по смыслу).
  static Future<void> recordLaunch() async {
    final prefs = await SharedPreferences.getInstance();

    // 1) total++.
    final prevTotal = prefs.getInt(_kTotal) ?? 0;
    final newTotal = prevTotal + 1;
    await prefs.setInt(_kTotal, newTotal);

    // 2) first — только если ещё не было.
    final prevFirstMs = prefs.getInt(_kFirstMs);
    final now = DateTime.now();
    final firstMs = prevFirstMs ?? now.millisecondsSinceEpoch;
    if (prevFirstMs == null) {
      await prefs.setInt(_kFirstMs, firstMs);
    }

    // 3) Добавить сегодняшнюю дату, если её ещё нет. Держим хвост
    //    из _maxStoredDates последних.
    final todayKey = _dateKey(now);
    final stored = prefs.getStringList(_kDates) ?? const <String>[];
    final updated = <String>[
      ...stored.where((d) => d != todayKey),
      todayKey,
    ];
    final trimmed = updated.length > _maxStoredDates
        ? updated.sublist(updated.length - _maxStoredDates)
        : updated;
    await prefs.setStringList(_kDates, trimmed);

    // 4) Обновить in-memory геттеры (для UI и для AnalyticsBridge).
    _total = newTotal;
    _first = DateTime.fromMillisecondsSinceEpoch(firstMs);
    _dates = List<String>.unmodifiable(trimmed);
  }

  /// Сброс (только для отладки/тестов; в UI не выставляем).
  static Future<void> reset() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_kTotal);
    await prefs.remove(_kFirstMs);
    await prefs.remove(_kDates);
    _total = 0;
    _first = null;
    _dates = const [];
  }

  /// 'YYYY-MM-DD' — ключ уникальности дня (локальное время).
  static String _dateKey(DateTime d) {
    final mm = d.month.toString().padLeft(2, '0');
    final dd = d.day.toString().padLeft(2, '0');
    return '${d.year}-$mm-$dd';
  }
}