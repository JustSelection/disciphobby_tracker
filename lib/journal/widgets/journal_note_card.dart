// lib/journal/widgets/journal_note_card.dart
import 'package:flutter/material.dart';
import '../../database/app_database.dart';
// ✅ ИЗМЕНЕНО (дробление, шаг 4/7): dart:ui убран (блюр переехал в 1/7);
// добавлены импорты вынесенных виджетов (шаги 1–3).
import 'journal_note_spoiler_body.dart';
import 'journal_note_card_leading.dart';
import 'journal_note_card_meta.dart';

/// ✅ НОВОЕ: карточка заметки Журнала (спека разд. 3, B3).
///
/// Состав:
/// - цветной корешок слева (`sectionColor`);
/// - чекбокс (задача) или иконка-закладка (факт) — `JournalNoteLeadingIcon`;
/// - заголовок (если есть) + тело 3 строки с обрезкой — `JournalNoteSpoilerBody`;
/// - теги (чипы, если есть) — `JournalNoteTags`;
/// - мета: дата · 📌 (если isReminder) — `JournalNoteMetaRow`;
/// - опционально ручка драга (`dragHandle`).
///
/// Тап → `onTap` (лист чтения). Долгий тап → `onLongPress` (меню действий).
///
/// Спойлер: тело заблюрено, поверх — пилюля «Спойлер — показать»
/// (внутри `JournalNoteSpoilerBody`). Раскрытие — до конца сессии
/// приложения (статический Set по note.id).
///
/// Выполненная задача: текст зачёркнут + приглушён + зелёный чекбокс.
///
/// Ручку драга НЕ создаёт сам — принимает готовый `dragHandle` от
/// вызывающего (например, обёрнутый в `ReorderableDragStartListener`).
///
/// ✅ ИЗМЕНЕНО (дробление `journal_note_card`, шаг 4/7): вынесены
/// `JournalNoteSpoilerBody` (1/7), `JournalNoteLeadingIcon` (2/7),
/// `JournalNoteTags` + `JournalNoteMetaRow` + `formatJournalMetaDate` (3/7).
///
/// ✅ ИЗМЕНЕНО (фикс вёрстки, баг 1): внутренний `Row` —
/// `crossAxisAlignment: center` (было `start`). Иконка слева, ручка
/// драга теперь центрируются по вертикали карточки (раньше прижаты
/// к верху). У bookmark в `JournalNoteLeadingIcon` убран `Padding(top: 4)`.
///
/// ✅ ИЗМЕНЕНО (замена «⋯» на долгий тап): поле `onMore` удалено,
/// кнопка `IconButton(more_horiz)` из `build` убрана. Меню действий
/// вызывается через `onLongPress` (пробрасывается из списков:
/// `JournalSectionsList` / `JournalFlatList`).
///
/// ✅ СОХРАНЕНО (фикс layout-бага B): `Container` с `Border(left: 4px)`
/// вместо `Row(stretch)` — работает в unbounded height (SliverToBoxAdapter).
class JournalNoteCard extends StatelessWidget {
  final JournalNote note;

  /// Цвет раздела (для корешка). Передаётся вызывающим — карточка не
  /// знает про JournalPalette.
  final Color sectionColor;

  final VoidCallback? onTap;                  // тап → лист чтения
  final ValueChanged<bool>? onCheckboxToggle; // чекбокс задачи
  final VoidCallback? onLongPress;            // долгий тап → меню действий

  /// Готовая строка даты для меты. Если null — форматируем createdAt
  /// через `formatJournalMetaDate` (внутри `JournalNoteMetaRow`).
  final String? metaDate;

  /// Ручка драга (уже обёрнутая в ReorderableDragStartListener).
  /// Null → не показывается.
  final Widget? dragHandle;

  const JournalNoteCard({
    super.key,
    required this.note,
    required this.sectionColor,
    this.onTap,
    this.onCheckboxToggle,
    this.onLongPress,
    this.metaDate,
    this.dragHandle,
  });

  bool get _isTask => note.type == JournalNoteType.task;
  bool get _isDone => _isTask && note.isCompleted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    // Цвет текста тела/заголовка: приглушаем выполненную задачу.
    final Color bodyColor = _isDone ? cs.onSurfaceVariant : cs.onSurface;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        // ✅ СОХРАНЕНО (фикс B): Container с Border(left) вместо
        // Row(stretch) + Container(spine). В unbounded height не падает.
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(color: sectionColor, width: 4),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 4, 8),
            child: Row(
              // ✅ ИЗМЕНЕНО (баг 1): center — leading-иконка и ручка
              // драга центрируются по вертикали карточки (было start —
              // прижаты к верху).
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                // ✅ ИЗМЕНЕНО (дробление, шаг 2/7): _buildLeadingIcon →
                // JournalNoteLeadingIcon.
                JournalNoteLeadingIcon(
                  note: note,
                  onCheckboxToggle: onCheckboxToggle,
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (note.title != null && note.title!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 2),
                          child: Text(
                            note.title!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: bodyColor,
                              decoration: _isDone
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                        ),
                      // ✅ ИЗМЕНЕНО (дробление, шаг 1/7): _SpoilerBody →
                      // JournalNoteSpoilerBody.
                      JournalNoteSpoilerBody(
                        noteId: note.id,
                        body: note.body,
                        isSpoiler: note.isSpoiler,
                        bodyColor: bodyColor,
                        isDone: _isDone,
                      ),
                      if (note.tags != null && note.tags!.trim().isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          // ✅ ИЗМЕНЕНО (дробление, шаг 3/7): _buildTags →
                          // JournalNoteTags.
                          child: JournalNoteTags(rawTags: note.tags!),
                        ),
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        // ✅ ИЗМЕНЕНО (дробление, шаг 3/7): _buildMeta →
                        // JournalNoteMetaRow (metaDate пробрасываем).
                        child: JournalNoteMetaRow(
                          note: note,
                          metaDate: metaDate,
                        ),
                      ),
                    ],
                  ),
                ),
                // ✅ УДАЛЕНО (замена «⋯» на долгий тап): IconButton
                // more_horiz больше не рисуется — меню действий через
                // onLongPress (InkWell.onLongPress).
                // ✅ use_null_aware_elements: if (x != null) x → ?x
                ?dragHandle,
              ],
            ),
          ),
        ),
      ),
    );
  }
}