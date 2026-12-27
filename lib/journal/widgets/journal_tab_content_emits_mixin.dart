// lib/journal/widgets/journal_tab_content_emits_mixin.dart
//
// ✅ НОВОЕ (5/4-3, дробление `journal_tab_content.dart`):
//    mixin с drift-подписками и emit-обработчиками таба «Журнал»:
//    - поля данных `_sections`, `_notes`, `_prevOpenCount`;
//    - `_onSectionsEmit` (первый emit сворачивает все разделы; далее —
//      только очистка удалённых);
//    - `_onNotesEmit` (обновляет `_notes`, детектит «Всё закрыто» → SnackBar);
//    - `_visibleSections` (скрытие пустого «Входящих»).
//
// ✅ Этот файл — `part of 'journal_tab_content.dart'`. Импорты и приватные
//    поля наследуются от родителя (общая библиотека).
//
// ✅ ИЗМЕНЕНО (fix-on): `on`-clause — `on State<JournalTabContent>,
//    _JournalTabContentStateMixin`. Mixin видит `_selectedSectionId`,
//    `_collapsedSectionIds`, `_firstSectionsEmit` из state_mixin.
//    Без этого анализатор ругался `undefined_identifier` на эти поля.
//
// ✅ Интеграция с фичей «Дополнительные инструменты»:
//    НЕТ. Emit-обработчики работают ОДИНАКОВО в обоих режимах — данные
//    приходят из БД независимо от UI-режима. Свёрнутость разделов при
//    первом emit (все свёрнуты) — остаётся в обоих режимах (ответ №2:
//    «как сейчас»).
part of 'journal_tab_content.dart';

/// ✅ НОВОЕ: mixin с drift-подписками и emit-обработчиками таба «Журнал».
///
/// Перенесены из `_JournalTabContentState` без изменения логики.
///
/// Требует от родителя (`_JournalTabContentState`):
///  - `widget` (`State<JournalTabContent>`) — для `widget.isArchived`;
///  - поля из `_JournalTabContentStateMixin` (через `on`):
///    `_selectedSectionId`, `_collapsedSectionIds`, `_firstSectionsEmit`.
mixin _JournalTabContentEmitsMixin
    on State<JournalTabContent>, _JournalTabContentStateMixin {
  // ---------- Поля данных (перенесены из оригинала) ----------

  List<JournalSection>? _sections;
  List<JournalNote>? _notes;
  int _prevOpenCount = 0;

  // ---------- Emit-обработчики ----------

  /// Очищает невалидные id при изменении разделов (удалён раздел).
  /// ✅ ИЗМЕНЕНО (4/9): первый emit — все разделы сворачиваются;
  /// последующие — только очистка удалённых (новые разделы развёрнуты).
  void _onSectionsEmit(List<JournalSection> v) {
    if (!mounted) return;
    setState(() {
      _sections = v;
      if (_selectedSectionId != null &&
          !v.any((s) => s.id == _selectedSectionId)) {
        _selectedSectionId = null;
      }
      if (_firstSectionsEmit) {
        _firstSectionsEmit = false;
        // ✅ Первый emit: все разделы свёрнуты.
        _collapsedSectionIds.addAll(v.map((s) => s.id));
      } else {
        // ✅ Удаляем из свёрнутых только те, что исчезли из БД.
        // Новые разделы (созданные после первого emit) не попадают
        // в свёрнутые → развёрнуты по умолчанию (пользователь только что
        // создал раздел — видит его пустым + «Добавить заметку»).
        _collapsedSectionIds.removeWhere((id) => !v.any((s) => s.id == id));
      }
    });
  }

  /// Обновляет заметки + детектит «Всё закрыто» → SnackBar.
  void _onNotesEmit(List<JournalNote> v) {
    if (!mounted) return;
    final open = JournalTabHelpers.openTasks(v).length;
    final prev = _prevOpenCount;
    _prevOpenCount = open;
    setState(() => _notes = v);
    if (prev > 0 && open == 0 && !widget.isArchived) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ScaffoldMessenger.maybeOf(context)?.showSnackBar(const SnackBar(
          content: Text('Всё закрыто, чистая голова ✓'),
          duration: Duration(seconds: 2),
        ));
      });
    }
  }

  // ---------- Видимые разделы (скрытие пустого Inbox) ----------

  /// ✅ НОВОЕ (4/9): видимые разделы для rail/списка.
  ///
  /// Логика:
  /// - Если разделов ≤ 1 — показываем как есть (единственный Inbox
  ///   показывается, иначе — пустота).
  /// - Иначе: пустой Inbox (0 заметок) — скрываем (не мозолит глаза).
  ///   Непустой Inbox — показываем (там данные).
  ///   Обычные разделы — показываем всегда.
  List<JournalSection> _visibleSections(
    List<JournalSection> sections,
    List<JournalNote> notes,
  ) {
    if (sections.length <= 1) return sections;
    final noteCounts = JournalTabHelpers.noteCountsBySection(notes);
    return sections.where((s) {
      final isInbox =
          s.name == JournalInbox.name && s.emoji == JournalInbox.emoji;
      if (!isInbox) return true;
      return (noteCounts[s.id] ?? 0) > 0;
    }).toList();
  }
}