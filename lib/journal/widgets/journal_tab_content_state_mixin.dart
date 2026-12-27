// lib/journal/widgets/journal_tab_content_state_mixin.dart
//
// ✅ НОВОЕ (5/4-1, дробление `journal_tab_content.dart` + интеграция
//    фичи «Дополнительные инструменты»):
//    mixin с UI-состоянием таба «Журнал» + подписка на флаг
//    `JournalSettingsService.advancedToolsEnabled` + сброс к стандартному
//    режиму при выключении «Дополнительных инструментов».
//
// ✅ Этот файл — `part of 'journal_tab_content.dart'`. Импорты наследуются
//    от родителя (см. journal_tab_content.dart). Приватные поля доступны
//    между part-файлами одной библиотеки — сохраняем инкапсуляцию.
//
// Разбивка логики по mixin'ам (см. план дробления):
//   - `_JournalTabContentStateMixin` (этот файл) — UI-поля + флаг + reset;
//   - `_JournalTabContentHandlersMixin` — UI-хендлеры (on*);
//   - `_JournalTabContentEmitsMixin` — emit-обработчики + visibleSections.
part of 'journal_tab_content.dart';

/// ✅ НОВОЕ: mixin с UI-состоянием таба «Журнал» + флагом «Дополнительные
/// инструменты» (`_showAdvancedTools`).
///
/// Поля (перенесены из `_JournalTabContentState` без изменений):
///  - `_searchQuery` — поиск (в стандартном режиме всегда `''`);
///  - `_sort` — сортировка (в стандартном — `manual`);
///  - `_viewMode` — вид (в стандартном — `sections`);
///  - `_filter` — фильтр-чип (в стандартном — `all`);
///  - `_selectedSectionId` — выбранный раздел в рейле (в стандартном — `null`);
///  - `_activeSavedViewId` — активный сохранённый вид;
///  - `_savedViews` — список сохранённых видов;
///  - `_collapsedSectionIds` — свёрнутые разделы (контролирует пользователь,
///    НЕ сбрасывается при выключении «Доп. инструментов»);
///  - `_continueCollapsed` — свёрнута ли Continue card (аналогично — не сбрасывается);
///  - `_firstSectionsEmit` — первый emit разделов (для авто-сворачивания).
///
/// ✅ НОВОЕ поле:
///  - `_showAdvancedTools` — продвинутый режим (флаг из SharedPreferences
///    через `JournalSettingsService.advancedToolsEnabled`). Дефолт `false`
///    (стандартный режим — ответ №1). Реактивно обновляется «на лету».
///
/// Методы (только этот файл):
///  - `_initAdvancedToolsSubscription()` — подписка + первичная загрузка;
///  - `_disposeAdvancedToolsSubscription()` — отписка;
///  - `_onAdvancedToolsChanged()` — реакция на изменение флага «на лету»;
///  - `_resetToStandard()` — сброс UI-состояния к стандартному режиму.
///
/// UI-хендлеры (`_onSearchChanged`, `_onFilterChanged` и т.п.) — в
/// `journal_tab_content_handlers_mixin.dart`.
/// Emit-обработчики (`_onSectionsEmit`, `_onNotesEmit`) — в
/// `journal_tab_content_emits_mixin.dart`.
mixin _JournalTabContentStateMixin on State<JournalTabContent> {
  // ---------- UI-поля (перенесены из оригинала без изменений) ----------

  String _searchQuery = '';
  JournalSortOption _sort = JournalSortOption.manual;
  JournalViewMode _viewMode = JournalViewMode.sections;
  JournalFilter _filter = JournalFilter.all;
  int? _selectedSectionId;
  String? _activeSavedViewId;
  final List<JournalSavedView> _savedViews = [];
  final Set<int> _collapsedSectionIds = {};
  bool _continueCollapsed = false;

  // ✅ ИЗМЕНЕНО (4/9): флаг «первый emit разделов».
  // При первом emit — все разделы сворачиваются (по спеке: пользователь
  // открывает нужную категорию по необходимости, а не закрывает все).
  bool _firstSectionsEmit = true;

  // ---------- ✅ НОВОЕ: флаг «Дополнительные инструменты» ----------

  /// ✅ НОВОЕ: флаг продвинутого режима («Дополнительные инструменты»).
  ///
  /// Дефолт `false` — стандартный режим (только разделы + заметки),
  /// ответ №1. Значение читается из [JournalSettingsService] в
  /// [_initAdvancedToolsSubscription] и обновляется «на лету» через
  /// listener.
  bool _showAdvancedTools = false;

  /// ✅ Слушатель `JournalSettingsService.advancedToolsEnabled` — для
  /// корректной отписки в `dispose`. Null — подписки нет.
  VoidCallback? _advancedToolsListener;

  /// ✅ Подписка на флаг «Дополнительные инструменты».
  ///
  /// Вызывается из `initState` (родитель — `_JournalTabContentState`).
  /// Идемпотентно: `JournalSettingsService.load()` — no-op, если значение
  /// уже загружено (`main()` или секция настроек уже вызвали).
  ///
  /// ⚠️ Важно: `JournalTabContent` пересоздаётся при переключении табов
  /// (известное ограничение — `SliverVisibility` в фазе 2). Поэтому флаг
  /// читается в КАЖДОМ `initState`, а не один раз при старте приложения
  /// (по инфe — см. «Открытые вопросы» п. 6).
  void _initAdvancedToolsSubscription() {
    // 1) Читаем текущее in-memory значение (дефолт false — стандартный).
    _showAdvancedTools = JournalSettingsService.advancedToolsEnabled.value;
    // 2) Подтянуть с диска, если ещё не загружено (no-op если main загрузил).
    //    Не await — UI перестроится сам через listener (если значение
    //    изменится при загрузке).
    JournalSettingsService.load();
    // 3) Подписаться на изменения «на лету» (ответ №4).
    _advancedToolsListener = _onAdvancedToolsChanged;
    JournalSettingsService.advancedToolsEnabled
        .addListener(_advancedToolsListener!);
  }

  /// ✅ Отписка от флага. Вызывается из `dispose`.
  void _disposeAdvancedToolsSubscription() {
    if (_advancedToolsListener != null) {
      JournalSettingsService.advancedToolsEnabled
          .removeListener(_advancedToolsListener!);
      _advancedToolsListener = null;
    }
  }

  /// ✅ Реакция на изменение флага «на лету».
  ///
  /// При **включении** — просто обновляем `_showAdvancedTools` (UI
  /// перестроится: `JournalTabShell` покажет тулбар/фильтры/«Лента»).
  ///
  /// При **выключении** — сбрасываем UI-состояние к стандартному
  /// (ответ №3): поиск, фильтр, сорт, вид, раздел, активный сохранённый
  /// вид. Свёрнутость разделов и `_savedViews` — не трогаем (пользователь
  /// контролирует сам; сохранённые виды — персистентная сущность).
  void _onAdvancedToolsChanged() {
    final newValue = JournalSettingsService.advancedToolsEnabled.value;
    if (newValue == _showAdvancedTools) return;
    if (!mounted) return;
    setState(() {
      _showAdvancedTools = newValue;
      if (!newValue) {
        // Выключили — форсируем стандартный режим (ответ №3).
        _resetToStandard();
      }
    });
  }

  /// ✅ Сброс UI-состояния к стандартному режиму.
  ///
  /// Вызывается при выключении «Дополнительных инструментов» (см.
  /// [_onAdvancedToolsChanged]). В стандартном режиме:
  ///  - поиск → `''`;
  ///  - фильтр → `all`;
  ///  - сортировка → `manual` (ручной порядок остаётся — это не
  ///    «доп. инструмент», а базовая функциональность);
  ///  - вид → `sections` (только разделы, без «Ленты»);
  ///  - выбранный раздел → `null` (все разделы видны);
  ///  - активный сохранённый вид → `null`.
  ///
  /// НЕ трогает: `_collapsedSectionIds`, `_continueCollapsed`, `_savedViews`.
  void _resetToStandard() {
    _searchQuery = '';
    _sort = JournalSortOption.manual;
    _viewMode = JournalViewMode.sections;
    _filter = JournalFilter.all;
    _selectedSectionId = null;
    _activeSavedViewId = null;
  }
}