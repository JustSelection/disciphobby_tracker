// lib/journal/widgets/journal_continue_card.dart
import 'dart:async';
import 'package:flutter/material.dart';
import '../../database/app_database.dart';
import 'journal_continue_rows.dart';

/// ✅ НОВОЕ: карточка «Продолжить» (спека разд. 3, B1).
///
/// Показывается только для активного объекта, если есть открытые задачи
/// или напоминания-факты. Янтарная подложка, заголовок, бейдж «N задач»,
/// подзаголовок, строки задач и 📌-фактов, шеврон сворачивания.
///
/// Ключевой механизм — анимация закрытия задачи:
/// 1. Тап по чекбоксу → задача помечается pending (`Set<int>`).
/// 2. В UI передаётся `displayNote = note.copyWith(isCompleted: true)` —
///    `JournalContinueTaskRow` (шаг 15a) анимирует `AnimatedOpacity`
///    за 200ms до 0.35 + зачёркивание.
/// 3. Через 250ms (буфер над анимацией) вызывается `onCheckboxToggle`
///    → родитель пишет в БД → поток обновляет `openTasks`.
/// 4. Если пользователь тапнул ещё раз до 250ms — pending отменяется
///    (uncheck без записи в БД, ничего не теряем).
///
/// Видимость: `openTasks.isNotEmpty || factReminders.isNotEmpty ||
/// pending.isNotEmpty`. Иначе — `SizedBox.shrink()`.
/// Переход «было > 0 → стало 0» родитель ловит для SnackBar
/// «Всё закрыто, чистая голова ✓» — карточка сама тост не показывает.
///
/// Свёрнутость приходит снаружи (`isCollapsed` / `onToggleCollapse`) —
/// хранилище на стороне родителя (шаг 16).
class JournalContinueCard extends StatefulWidget {
  /// Открытые задачи: `type == task && !isCompleted`. Родитель фильтрует.
  final List<JournalNote> openTasks;

  /// Факты-напоминания: `type == fact && isReminder`. Родитель передаёт
  /// уже обрезанный список (1–2 шт, по спеке B1).
  final List<JournalNote> factReminders;

  final bool isCollapsed;
  final VoidCallback onToggleCollapse;

  final ValueChanged<JournalNote>? onTaskTap;
  final void Function(JournalNote, bool)? onCheckboxToggle;
  final ValueChanged<JournalNote>? onFactTap;

  const JournalContinueCard({
    super.key,
    required this.openTasks,
    required this.factReminders,
    required this.isCollapsed,
    required this.onToggleCollapse,
    this.onTaskTap,
    this.onCheckboxToggle,
    this.onFactTap,
  });

  @override
  State<JournalContinueCard> createState() => _JournalContinueCardState();
}

class _JournalContinueCardState extends State<JournalContinueCard> {
  /// Задержка перед записью в БД — буфер над 200ms-анимацией.
  static const Duration _commitDelay = Duration(milliseconds: 250);

  /// id задач, которые анимируются к закрытию (визуально уже выполнены).
  final Set<int> _pendingCompleted = <int>{};

  /// Таймеры коммита: id → Timer (для отмены при повторном тапе).
  final Map<int, Timer> _pendingTimers = <int, Timer>{};

  @override
  void dispose() {
    for (final t in _pendingTimers.values) {
      t.cancel();
    }
    _pendingTimers.clear();
    super.dispose();
  }

  void _onCheckboxToggle(JournalNote note, bool value) {
    if (value) {
      // ✅ Пометка на закрытие: анимируем, потом коммитим в БД.
      _pendingTimers[note.id]?.cancel();
      setState(() => _pendingCompleted.add(note.id));
      _pendingTimers[note.id] = Timer(_commitDelay, () {
        if (!mounted) return;
        widget.onCheckboxToggle?.call(note, true);
        setState(() {
          _pendingCompleted.remove(note.id);
          _pendingTimers.remove(note.id);
        });
      });
    } else {
      // ✅ Отмена закрытия (пользователь передумал до коммита).
      _pendingTimers[note.id]?.cancel();
      _pendingTimers.remove(note.id);
      if (_pendingCompleted.remove(note.id)) {
        setState(() {});
      }
      // Запись «снять выполнено» — no-op, если задача ещё не была
      // закрыта в БД (родитель просто обновит note).
      widget.onCheckboxToggle?.call(note, false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tasks = widget.openTasks;
    final facts = widget.factReminders;

    // ✅ Видимость: есть что показать или идёт анимация закрытия.
    final hasContent = tasks.isNotEmpty ||
        facts.isNotEmpty ||
        _pendingCompleted.isNotEmpty;
    if (!hasContent) return const SizedBox.shrink();

    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;
    // Янтарная подложка: разные оттенки для light/dark — контраст.
    final amberBackground =
        isDark ? const Color(0xFF3A2F0E) : const Color(0xFFFFF6DD);
    final amberAccent =
        isDark ? const Color(0xFFFFCA28) : const Color(0xFFB77A00);

    // Счётчик в бейдже: исключаем pending — обновляется сразу при тапе.
    final taskCount = tasks
        .where((t) => !_pendingCompleted.contains(t.id))
        .length;

    return Card(
      color: amberBackground,
      elevation: 0,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ---------- Шапка ----------
            Row(
              children: [
                Text(
                  'Продолжить',
                  style: theme.textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.w700,
                    color: amberAccent,
                  ),
                ),
                if (taskCount > 0) ...[
                  const SizedBox(width: 8),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 7,
                      vertical: 2,
                    ),
                    decoration: BoxDecoration(
                      color: amberAccent.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Text(
                      '$taskCount ${_pluralTasks(taskCount)}',
                      style: TextStyle(
                        fontSize: 11,
                        fontWeight: FontWeight.w600,
                        color: amberAccent,
                        height: 1.2,
                      ),
                    ),
                  ),
                ],
                const Spacer(),
                IconButton(
                  icon: Icon(
                    widget.isCollapsed
                        ? Icons.expand_more
                        : Icons.expand_less,
                    size: 20,
                  ),
                  tooltip:
                      widget.isCollapsed ? 'Развернуть' : 'Свернуть',
                  padding: EdgeInsets.zero,
                  constraints:
                      const BoxConstraints(minWidth: 36, minHeight: 36),
                  visualDensity: VisualDensity.compact,
                  onPressed: widget.onToggleCollapse,
                ),
              ],
            ),
            // ---------- Подзаголовок ----------
            Padding(
              padding: const EdgeInsets.only(bottom: 4),
              child: Text(
                'Ты сам оставил себе это в прошлый раз',
                style: TextStyle(
                  fontSize: 11,
                  color: cs.onSurfaceVariant,
                  fontStyle: FontStyle.italic,
                  height: 1.2,
                ),
              ),
            ),
            // ---------- Контент (развёрнуто) ----------
            if (!widget.isCollapsed) ...[
              ...tasks.map((t) {
                // ✅ displayNote: если задача pending — показываем её как
                // выполненную (AnimatedOpacity в 15a сам анимирует 200ms).
                final displayNote = _pendingCompleted.contains(t.id)
                    ? t.copyWith(isCompleted: true)
                    : t;
                return JournalContinueTaskRow(
                  key: ValueKey('task_${t.id}'),
                  note: displayNote,
                  onTap: widget.onTaskTap == null
                      ? null
                      : () => widget.onTaskTap!(t),
                  onCheckboxToggle: widget.onCheckboxToggle == null
                      ? null
                      : (v) => _onCheckboxToggle(t, v),
                );
              }),
              if (facts.isNotEmpty) ...[
                const SizedBox(height: 4),
                ...facts.map((f) => JournalContinueFactRow(
                      key: ValueKey('fact_${f.id}'),
                      note: f,
                      onTap: widget.onFactTap == null
                          ? null
                          : () => widget.onFactTap!(f),
                    )),
              ],
            ],
          ],
        ),
      ),
    );
  }

  /// Русская плюрализация: 1 задача / 2 задачи / 5 задач.
  /// TODO: заменить на `lib/utils/russian_plural.dart` после
  /// уточнения API (см. анализ шага).
  static String _pluralTasks(int n) {
    final mod10 = n % 10;
    final mod100 = n % 100;
    if (mod10 == 1 && mod100 != 11) return 'задача';
    if (mod10 >= 2 && mod10 <= 4 && (mod100 < 12 || mod100 > 14)) {
      return 'задачи';
    }
    return 'задач';
  }
}