// lib/journal/widgets/journal_continue_rows.dart
import 'package:flutter/material.dart';
import '../../database/app_database.dart';

/// ✅ НОВОЕ: строки карточки «Продолжить» (спека разд. 3, B1).
///
/// Два виджета:
/// - `JournalContinueTaskRow` — задача: чекбокс + текст (2 строки),
///   плавное затухание при выполнении (`AnimatedOpacity`).
/// - `JournalContinueFactRow` — факт-напоминание: 📌 + текст (2 строки).
///
/// Оба — без собственного state (кроме AnimatedOpacity, который
/// перерисовывается по значению извне). Логика (какие ноты показывать,
/// отложенное удаление после выполнения) — на карточке (шаг 15b).
///
/// Тап по строке задачи (не по чекбоксу) → `onTap` (лист заметки).
/// Тап по чекбоксу → `onCheckboxToggle(!currentValue)`.
/// Тап по факту → `onTap`.
class JournalContinueTaskRow extends StatelessWidget {
  final JournalNote note;
  final VoidCallback? onTap;
  final ValueChanged<bool>? onCheckboxToggle;

  const JournalContinueTaskRow({
    super.key,
    required this.note,
    this.onTap,
    this.onCheckboxToggle,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isDone = note.isCompleted;
    final text = _displayText(note);

    return Semantics(
      label: 'Задача: $text${isDone ? ", выполнена" : ", не выполнена"}',
      button: onTap != null,
      child: AnimatedOpacity(
        opacity: isDone ? 0.35 : 1.0,
        duration: const Duration(milliseconds: 200),
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 44),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: 4),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Checkbox(
                    value: isDone,
                    onChanged: onCheckboxToggle == null
                        ? null
                        : (v) => onCheckboxToggle!(v ?? false),
                    // ✅ Зелёный чек для выполненной задачи (спека B1).
                    activeColor: Colors.green,
                    visualDensity: VisualDensity.compact,
                    materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        text,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 13,
                          color: cs.onSurface,
                          height: 1.3,
                          decoration: isDone
                              ? TextDecoration.lineThrough
                              : null,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  /// Приоритет: заголовок → тело. Если заголовка нет, показываем тело.
  static String _displayText(JournalNote n) {
    if (n.title != null && n.title!.trim().isNotEmpty) return n.title!;
    return n.body;
  }
}

/// ✅ НОВОЕ: строка факта-напоминания (`isReminder == true`) в «Продолжить».
/// По спеке B1: 📌 + текст (2 строки). Тап → лист заметки.
class JournalContinueFactRow extends StatelessWidget {
  final JournalNote note;
  final VoidCallback? onTap;

  const JournalContinueFactRow({
    super.key,
    required this.note,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final text = _displayText(note);

    return Semantics(
      label: 'Напоминание: $text',
      button: onTap != null,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 6),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Padding(
                  padding: EdgeInsets.only(top: 2),
                  child: Text('📌', style: TextStyle(fontSize: 14, height: 1.0)),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    text,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      color: cs.onSurface,
                      height: 1.3,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  static String _displayText(JournalNote n) {
    if (n.title != null && n.title!.trim().isNotEmpty) return n.title!;
    return n.body;
  }
}