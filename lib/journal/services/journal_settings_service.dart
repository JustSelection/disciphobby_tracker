// lib/journal/services/journal_settings_service.dart
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Сервис настроек журнала (SharedPreferences).
///
/// ✅ Хранит флаг «Дополнительные инструменты» (продвинутый режим журнала):
/// тулбар (поиск/сортировка/вид/«Выбрать»), фильтр-чипы, вид «Лента».
///
/// ✅ Дефолт — `false` (стандартный режим, максимально минималистичный):
/// только разделы (свёрнутые по умолчанию) + заметки; ручной порядок,
/// drag-reorder, long-press меню и открытие заметок — остаются.
///
/// ✅ Реактивность «на лету»: статический [ValueNotifier] —
/// источник правды для всего UI (секция настроек, JournalTabContent).
/// Любое изменение через [setAdvancedTools] / [toggleAdvancedTools]
/// мгновенно уведомляет всех слушателей — переключение табов,
/// возврат из настроек, повторное открытие журнала не требуют
/// перезагрузки.
///
/// ♻️ ПЕРЕИСПОЛЬЗУЕТ ПАТТЕРН `GamificationService`:
///  - статический `ValueNotifier<bool>` (`advancedToolsEnabled`);
///  - статические `toggleX(value)` → `Future<bool>`;
///  - сервис может быть не инициализирован — тогда читаем in-memory
///    значение (дефолт `false`), а [load] подтянет актуальное с диска.
///
/// 🗄️ Хранилище: `SharedPreferences` (ключ [_advancedToolsKey]).
/// БД (`app_database.dart`), `backup_service.dart` — НЕ затрагиваются
/// (как и тема: настройка живёт рядом с `app_theme_mode`).
class JournalSettingsService {
  const JournalSettingsService._();

  /// ✅ Ключ в SharedPreferences. Значение `bool`:
  /// `true` — продвинутый режим («Дополнительные инструменты»),
  /// `false` — стандартный (дефолт).
  static const String _advancedToolsKey = 'journal_advanced_tools_enabled';

  /// ✅ Реактивный флаг — источник правды для всего UI.
  /// `false` — стандартный режим (дефолт, ответ №1).
  /// `true`  — продвинутый (тулбар, фильтры, вид «Лента»).
  ///
  /// Не dispose-ится: живёт всё время работы приложения (как
  /// `GamificationService.achievementsEnabled`).
  static final ValueNotifier<bool> advancedToolsEnabled =
      ValueNotifier<bool>(false);

  /// ✅ Флаг «значение уже загружено с диска» — защита от повторного
  /// чтения SharedPreferences и от перезаписи пользовательского выбора.
  static bool _loaded = false;

  /// ✅ Загружает значение из SharedPreferences один раз.
  ///
  /// Идемпотентно: повторные вызовы — no-op. Безопасно вызывать из
  /// `initState` секции настроек и `JournalTabContent` (даже если
  /// `main()` уже вызвал). Значение по умолчанию при отсутствии ключа —
  /// `false` (стандартный режим).
  static Future<void> load() async {
    if (_loaded) return;
    final prefs = await SharedPreferences.getInstance();
    advancedToolsEnabled.value =
        prefs.getBool(_advancedToolsKey) ?? false;
    _loaded = true;
  }

  /// ✅ Устанавливает значение: обновляет [advancedToolsEnabled]
  /// (мгновенно уведомляет слушателей — «на лету»), затем сохраняет
  /// в SharedPreferences.
  ///
  /// Порядок: сначала notifier, потом запись — UI обновляется
  /// мгновенно, не дожидаясь диска. Если запись упадёт — значение
  /// в памяти останется (лучше UX, чем «залипший» тумблер).
  static Future<void> setAdvancedTools(bool value) async {
    advancedToolsEnabled.value = value;
    _loaded = true;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_advancedToolsKey, value);
  }

  /// ✅ Удобная обёртка «как у GamificationService»:
  /// устанавливает значение и возвращает актуальное (для snackbar’а
  /// в секции настроек). Симметрично `toggleAchievements(value)`.
  static Future<bool> toggleAdvancedTools(bool value) async {
    await setAdvancedTools(value);
    return advancedToolsEnabled.value;
  }
}