// lib/journal/models/journal_toolbar_types.dart

/// ✅ НОВОЕ: режимы сортировки заметок Журнала (спека B2).
///
/// - manual   — «Вручную» (пользовательский order, драг в разделах)
/// - newest   — «Новые» (createdAt desc)
/// - oldest   — «Старые» (createdAt asc)
/// - alphabet — «А-Я» (по заголовку, потом по телу)
enum JournalSortOption {
  manual,
  newest,
  oldest,
  alphabet,
}

extension JournalSortOptionLabel on JournalSortOption {
  /// Подпись для меню сортировки (спека B2).
  String get label {
    switch (this) {
      case JournalSortOption.manual:
        return 'Вручную';
      case JournalSortOption.newest:
        return 'Новые';
      case JournalSortOption.oldest:
        return 'Старые';
      case JournalSortOption.alphabet:
        return 'А-Я';
    }
  }
}

/// ✅ НОВОЕ: режимы отображения списка (спека B2, переключатель вида).
///
/// - sections — «Разделы» (секции с заголовками, драг в пределах раздела)
/// - flat     — «Лента» (плоский список, метка раздела на карточке)
enum JournalViewMode { sections, flat }

/// ✅ НОВОЕ: базовые фильтры-чипы (спека B2, строка 2).
///
/// - all     — «Все» (без фильтра)
/// - tasks   — «Задачи» (только type == task)
/// - open    — «Открытые» (задачи, isCompleted == false)
/// - pinned  — «Закреплённые» (isPinned == true)
enum JournalFilter { all, tasks, open, pinned }

extension JournalFilterLabel on JournalFilter {
  /// Подпись для чипа (спека B2).
  String get label {
    switch (this) {
      case JournalFilter.all:
        return 'Все';
      case JournalFilter.tasks:
        return 'Задачи';
      case JournalFilter.open:
        return 'Открытые';
      case JournalFilter.pinned:
        return 'Закреплённые';
    }
  }
}

/// ✅ НОВОЕ: именованный сохранённый вид (спека B2, чип «＋»).
///
/// Комбинация: фильтр + сортировка + вид + раздел + поисковый запрос.
/// Immutable. Сериализация через `toJson`/`fromJson` — на будущее
/// для персистентности (скорее всего SharedPreferences per-object,
/// отложено до шага 16 / отдельного сервиса).
///
/// Поля:
/// - [id]        — уникальный идентификатор (uuid или timestamp-based)
/// - [label]     — отображаемое имя (вводит пользователь)
/// - [filter]    — базовый фильтр-чип
/// - [sort]      — режим сортировки
/// - [view]      — режим отображения
/// - [sectionId] — фильтр по разделу (null = все)
/// - [query]     — поисковый запрос на момент сохранения
class JournalSavedView {
  final String id;
  final String label;
  final JournalFilter filter;
  final JournalSortOption sort;
  final JournalViewMode view;
  final int? sectionId;
  final String query;

  const JournalSavedView({
    required this.id,
    required this.label,
    required this.filter,
    required this.sort,
    required this.view,
    this.sectionId,
    this.query = '',
  });

  /// Сериализация для персистентности.
  Map<String, dynamic> toJson() => {
        'id': id,
        'label': label,
        'filter': filter.name,
        'sort': sort.name,
        'view': view.name,
        'sectionId': sectionId,
        'query': query,
      };

  /// Десериализация. Возвращает null при битом/устаревшем формате —
  /// вызывающий код пропускает сломанные записи (не роняем UI).
  ///
  /// `sectionId` — через `as num?` (JSON может прийти как double).
  /// Неизвестные enum-значения ловятся `values.byName` → try/catch → null.
  static JournalSavedView? fromJson(Map<String, dynamic> j) {
    try {
      return JournalSavedView(
        id: j['id'] as String,
        label: j['label'] as String,
        filter: JournalFilter.values.byName(j['filter'] as String),
        sort: JournalSortOption.values.byName(j['sort'] as String),
        view: JournalViewMode.values.byName(j['view'] as String),
        sectionId: (j['sectionId'] as num?)?.toInt(),
        query: (j['query'] as String?) ?? '',
      );
    } catch (_) {
      return null;
    }
  }
}