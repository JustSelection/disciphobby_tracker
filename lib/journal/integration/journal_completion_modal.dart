// lib/journal/integration/journal_completion_modal.dart
import 'package:flutter/material.dart';
import '../../database/app_database.dart';
import '../services/journal_repository.dart';

/// ✅ НОВОЕ: выбор действия с открытыми задачами при завершении объекта
/// (спека разд. 10, «Сцена I»).
///
/// - `markAllDone` — все открытые задачи помечаются выполненными (дефолт).
/// - `leaveAsIs` — ничего не меняем (задачи остаются открытыми в архиве).
/// - `convertToFacts` — задачи становятся фактами (чекбокс уходит).
enum CompletionTaskChoice { markAllDone, leaveAsIs, convertToFacts }

/// ✅ НОВОЕ: модалка «Завершить объект?» (спека разд. 10, «Сцена I»).
///
/// Показывается ПЕРЕД `CompletionFlowScreen`. Родитель (26b, mod
/// `active_object_screen_actions.dart`) вызывает:
/// 1. `showJournalCompletionModal(...)` → выбор или null (отмена).
/// 2. `applyJournalCompletionChoice(...)` → применить выбор к БД.
/// 3. Открыть `CompletionFlowScreen` (как раньше).
///
/// Содержимое:
/// - Заголовок «Завершить объект?».
/// - Мини-статистика: дней · заметок · открытых задач.
/// - Если открытые задачи есть — превью (до 3) + радио с 3 опциями.
/// - Строка-успокоение: «Журнал переедет в архив вместе с объектом.
///   Ничего не потеряется».
/// - `[Отмена] [Завершить ✓]`.
///
/// Без открытых задач (`openTasksCount == 0`): только заголовок,
/// статистика, успокоение, кнопки — без радио и превью. Возвращает
/// `leaveAsIs` (нечего менять).
Future<CompletionTaskChoice?> showJournalCompletionModal(
  BuildContext context, {
  required int openTasksCount,
  required List<JournalNote> previewTasks,
  required int daysActive,
  required int notesCount,
}) => showDialog<CompletionTaskChoice>(
  context: context,
  builder: (_) => _Modal(
    openTasksCount: openTasksCount,
    previewTasks: previewTasks,
    daysActive: daysActive,
    notesCount: notesCount,
  ),
);

/// ✅ НОВОЕ: применить выбор пользователя к БД.
/// Вызывается ПОСЛЕ модалки (если вернулся не null), ДО CompletionFlowScreen.
///
/// - `markAllDone` → `isCompleted = true` для всех открытых задач.
/// - `leaveAsIs` → no-op.
/// - `convertToFacts` → `type = fact` для всех открытых задач.
///   `isCompleted` уже false (open = !isCompleted), сбрасывать не нужно.
Future<void> applyJournalCompletionChoice({
  required AppDatabase db,
  required int objectId,
  required CompletionTaskChoice choice,
}) async {
  if (choice == CompletionTaskChoice.leaveAsIs) return;
  final repo = JournalRepository(db);
  final open = (await repo.getNotesByObject(objectId))
      .where((n) => n.type == JournalNoteType.task && !n.isCompleted)
      .toList();
  for (final n in open) {
    if (choice == CompletionTaskChoice.markAllDone) {
      await repo.toggleCompleted(n.id, true);
    } else if (choice == CompletionTaskChoice.convertToFacts) {
      await repo.updateNote(n.id, type: JournalNoteType.fact);
    }
  }
}

// --- Внутренний виджет модалки ---

class _Modal extends StatefulWidget {
  final int openTasksCount;
  final List<JournalNote> previewTasks;
  final int daysActive;
  final int notesCount;
  const _Modal({
    required this.openTasksCount,
    required this.previewTasks,
    required this.daysActive,
    required this.notesCount,
  });
  @override
  State<_Modal> createState() => _ModalState();
}

class _ModalState extends State<_Modal> {
  CompletionTaskChoice _choice = CompletionTaskChoice.markAllDone;
  bool get _hasOpen => widget.openTasksCount > 0;

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return AlertDialog(
      title: const Text('Завершить объект?'),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Row(children: [
              _stat('${widget.daysActive}', 'дней'),
              const SizedBox(width: 14),
              _stat('${widget.notesCount}', 'заметок'),
              const SizedBox(width: 14),
              _stat('${widget.openTasksCount}', 'открытых'),
            ]),
            if (_hasOpen) ...[
              const SizedBox(height: 12),
              Text('Открытые задачи (${widget.openTasksCount})',
                  style: const TextStyle(fontSize: 12, fontWeight: FontWeight.w600)),
              ...widget.previewTasks.take(3).map((n) => Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Text(
                      '• ${n.title?.isNotEmpty == true ? n.title : n.body}',
                      maxLines: 1, overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
                    ),
                  )),
              if (widget.openTasksCount > 3)
                Text('…и ещё ${widget.openTasksCount - 3}',
                    style: TextStyle(fontSize: 10, color: cs.onSurfaceVariant)),
              const SizedBox(height: 6),
              _opt(CompletionTaskChoice.markAllDone, 'Отметить все выполненными'),
              _opt(CompletionTaskChoice.leaveAsIs, 'Оставить как есть'),
              _opt(CompletionTaskChoice.convertToFacts, 'Превратить задачи в факты'),
            ],
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: cs.surfaceContainerHighest.withValues(alpha: 0.5),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Text(
                'Журнал переедет в архив вместе с объектом. Ничего не потеряется',
                style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant, height: 1.3),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Отмена'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(context).pop(
            _hasOpen ? _choice : CompletionTaskChoice.leaveAsIs,
          ),
          child: const Text('Завершить ✓'),
        ),
      ],
    );
  }

  Widget _opt(CompletionTaskChoice v, String label) {
    final sel = _choice == v;
    return ListTile(
      leading: Icon(
        sel ? Icons.radio_button_checked : Icons.radio_button_unchecked,
        size: 20, color: sel ? Theme.of(context).colorScheme.primary : null,
      ),
      title: Text(label, style: const TextStyle(fontSize: 12)),
      onTap: () => setState(() => _choice = v),
      dense: true, contentPadding: EdgeInsets.zero,
      visualDensity: VisualDensity.compact,
    );
  }

  Widget _stat(String v, String l) => Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    mainAxisSize: MainAxisSize.min,
    children: [
      Text(v, style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
      Text(l, style: const TextStyle(fontSize: 10, color: Colors.grey)),
    ],
  );
}