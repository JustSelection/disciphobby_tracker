// lib/journal/utils/journal_tab_helpers.dart
import 'package:flutter/material.dart';
import '../../database/app_database.dart';
import '../models/journal_toolbar_types.dart';
import 'journal_constants.dart';

/// ✅ НОВОЕ: pure-функции фильтрации/сортировки/группировки для таба
/// «Журнал» (шаг 16c). Без состояния, без BuildContext, легко тестируются.
///
/// Все операции — идемпотентные, не мутируют входные списки.
///
/// ✅ ИЗМЕНЕНО (28d): удалён `pluralTasks` — дублирование утилиты
/// `lib/utils/russian_plural.dart` (единый источник плюрализации).
/// Метод не использовался ни в одном файле (проверено при аудите 28d).
///
/// ✅ ИЗМЕНЕНО (фикс напоминаний, шаг 1/2): добавлен `reminderTasks` —
/// для Continue card. `openTasks` оставлен без изменений (все открытые
/// задачи) — используется бейджем на табе и SnackBar «Всё закрыто».
///
/// ✅ ИЗМЕНЕНО (баг 2 — сортировка, шаг 7/7): `sortNotes` — вторичный
/// ключ `id` при равных `createdAt` (или `title`/`body` для alphabet).
/// `List.sort` в Dart нестабильная (Introsort) — при равных датах
/// (точность `CURRENT_TIMESTAMP` в Drift до секунды) порядок был
/// случайным («Новые» вразнобой). Теперь — детерминированный: при
/// равных датах `id` desc для `newest`, `id` asc для `oldest`, `id` asc
/// для `alphabet`.
class JournalTabHelpers {
  JournalTabHelpers._();

  /// Применяет три слоя фильтров: раздел → базовый фильтр → поиск.
  ///
  /// - `sectionId` (nullable): null = все разделы
  /// - `filter`: `JournalFilter` (all/tasks/open/pinned)
  /// - `query`: поиск по title + body + tags (case-insensitive, trimmed)
  static List<JournalNote> filterNotes({
    required List<JournalNote> notes,
    required JournalFilter filter,
    required int? sectionId,
    required String query,
  }) {
    final q = query.trim().toLowerCase();
    return notes.where((n) {
      // Слой 1: раздел.
      if (sectionId != null && n.sectionId != sectionId) return false;

      // Слой 2: базовый фильтр-чип.
      switch (filter) {
        case JournalFilter.all:
          break;
        case JournalFilter.tasks:
          if (n.type != JournalNoteType.task) return false;
          break;
        case JournalFilter.open:
          if (n.type != JournalNoteType.task || n.isCompleted) return false;
          break;
        case JournalFilter.pinned:
          if (!n.isPinned) return false;
          break;
      }

      // Слой 3: поиск (пустой запрос — не фильтрует).
      if (q.isNotEmpty) {
        final title = (n.title ?? '').toLowerCase();
        final body = n.body.toLowerCase();
        final tags = (n.tags ?? '').toLowerCase();
        if (!title.contains(q) && !body.contains(q) && !tags.contains(q)) {
          return false;
        }
      }
      return true;
    }).toList();
  }

  /// Сортировка. Возвращает новый список (не мутирует вход).
  ///
  /// - `manual`: по `order` (пользовательский порядок, драг)
  /// - `newest`: `createdAt` desc, при равенстве — `id` desc
  /// - `oldest`: `createdAt` asc, при равенстве — `id` asc
  /// - `alphabet`: по title (если есть) или body, lowercase-compare,
  ///   при равенстве — `id` asc
  ///
  /// ✅ ИЗМЕНЕНО (баг 2, шаг 7/7): вторичный ключ `id` — фикс
  /// нестабильности `List.sort` при равных `createdAt` (точность до
  /// секунды → несколько заметок с одинаковой датой → случайный порядок).
  static List<JournalNote> sortNotes(
    List<JournalNote> notes,
    JournalSortOption sort,
  ) {
    final copy = List<JournalNote>.from(notes);
    switch (sort) {
      case JournalSortOption.manual:
        copy.sort((a, b) => a.order.compareTo(b.order));
        break;
      case JournalSortOption.newest:
        // ✅ createdat desc → id desc (свежие сверху при равных датах).
        copy.sort((a, b) {
          final c = b.createdAt.compareTo(a.createdAt);
          return c != 0 ? c : b.id.compareTo(a.id);
        });
        break;
      case JournalSortOption.oldest:
        // ✅ createdat asc → id asc (старые сверху при равных датах).
        copy.sort((a, b) {
          final c = a.createdAt.compareTo(b.createdAt);
          return c != 0 ? c : a.id.compareTo(b.id);
        });
        break;
      case JournalSortOption.alphabet:
        // ✅ title/body lowercase asc → id asc (детерминированно).
        copy.sort((a, b) {
          final ta = (a.title ?? a.body).toLowerCase();
          final tb = (b.title ?? b.body).toLowerCase();
          final c = ta.compareTo(tb);
          return c != 0 ? c : a.id.compareTo(b.id);
        });
        break;
    }
    return copy;
  }

  /// Группировка заметок по `sectionId` — для вида «Разделы».
  static Map<int, List<JournalNote>> groupBySection(List<JournalNote> notes) {
    final map = <int, List<JournalNote>>{};
    for (final n in notes) {
      map.putIfAbsent(n.sectionId, () => <JournalNote>[]).add(n);
    }
    return map;
  }

  /// Счётчики для чипов рейла: sectionId → число заметок в разделе.
  static Map<int, int> noteCountsBySection(List<JournalNote> notes) {
    final map = <int, int>{};
    for (final n in notes) {
      map[n.sectionId] = (map[n.sectionId] ?? 0) + 1;
    }
    return map;
  }

  /// Открытые задачи (все, независимо от `isReminder`).
  /// Спека: `type == task && !isCompleted`.
  ///
  /// Используется: бейдж на табе «Журнал» (спека разд. 2 — «число открытых
  /// задач»), SnackBar «Всё закрыто» (16c-2b).
  ///
  /// ⚠️ Для Continue card (B1) используется `reminderTasks` — только
  /// задачи с `isReminder` (фикс напоминаний, шаг 1/2).
  static List<JournalNote> openTasks(List<JournalNote> notes) {
    return notes
        .where((n) => n.type == JournalNoteType.task && !n.isCompleted)
        .toList();
  }

  /// ✅ НОВОЕ (фикс напоминаний, шаг 1/2): задачи-напоминания для
  /// Continue card (B1).
  ///
  /// Спека: `type == task && !isCompleted && isReminder` — такое же
  /// поведение, как у фактов (`factReminders`): поставил маркер
  /// «Напомнить при старте» → задача в «Продолжить»; снял маркер →
  /// пропала; выполнил → пропала.
  ///
  /// Используется: `JournalTabShell` (16c-1, Continue card).
  /// Для бейджа и SnackBar остаётся `openTasks` (все открытые задачи).
  static List<JournalNote> reminderTasks(List<JournalNote> notes) {
    return notes
        .where((n) =>
            n.type == JournalNoteType.task &&
            !n.isCompleted &&
            n.isReminder)
        .toList();
  }

  /// Факты-напоминания для карточки «Продолжить» (B1).
  /// Спека: `type == fact && isReminder` (см. анализ шага 15b — 📌 = isReminder).
  static List<JournalNote> factReminders(List<JournalNote> notes) {
    return notes
        .where((n) => n.type == JournalNoteType.fact && n.isReminder)
        .toList();
  }

  /// sectionId → Color для карточек/корешков/рейла.
  static Map<int, Color> colorsBySectionId(List<JournalSection> sections) {
    return {
      for (final s in sections) s.id: JournalPalette.byIndex(s.colorIndex),
    };
  }

  /// Есть ли активные фильтры (для пустого состояния «Ничего не нашлось»
  /// и для определения доступности drag-reorder в «Разделах»).
  static bool hasActiveFilters({
    required JournalFilter filter,
    required int? sectionId,
    required String query,
  }) {
    return filter != JournalFilter.all ||
        sectionId != null ||
        query.trim().isNotEmpty;
  }

  // ✅ УДАЛЕНО (28d): `pluralTasks` (10 строк) + doc-комментарий.
  // Причина: дублирование `pluralTasks` из lib/utils/russian_plural.dart
  // (шаг 28a). Метод не использовался ни в одном файле Журнала
  // (проверено при аудите: journal_tab_shell / journal_tab_ui_actions /
  // journal_tab_content / шиты / карточки — вызовов нет).
}