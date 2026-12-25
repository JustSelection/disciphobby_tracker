// lib/journal/widgets/journal_completion_tasks_sheet.dart
import 'package:flutter/material.dart';
import '../../database/app_database.dart';
// ✅ НОВОЕ (29a): утилита плюрализации — заменяет `JournalTabHelpers.pluralTasks`
// (удалён в 28d как дубликат). Единый источник — lib/utils/russian_plural.dart.
import '../../utils/russian_plural.dart';
// ✅ УДАЛЕНО (29a): import '../utils/journal_tab_helpers.dart'; — был нужен
// только для pluralTasks, больше не используется в этом файле.

/// ✅ НОВОЕ (26a): выбор судьбы открытых задач Журнала при завершении
/// объекта (спека, сцена I). Используется completion_flow_screen (26b).
/// markDone — «Отметить все выполненными» (дефолт), keep — «Оставить как
/// есть», toFacts — «Превратить задачи в факты».
enum JournalTasksFinishChoice { markDone, keep, toFacts }

/// ✅ НОВОЕ (26a): лист «Завершить объект?» с опциями задач.
/// Чистый UI: возвращает выбор, в БД НЕ пишет — применяет вызывающая
/// сторона (26b) через JournalRepository. Отмена/закрытие → null
/// (завершение не продолжается). Показывается только при открытых задачах.
Future<JournalTasksFinishChoice?> showJournalCompletionTasksSheet(
  BuildContext context, {
  required List<JournalNote> openTasks,
}) =>
    showModalBottomSheet<JournalTasksFinishChoice>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _CompletionTasksSheet(openTasks: openTasks),
    );

class _CompletionTasksSheet extends StatefulWidget {
  final List<JournalNote> openTasks;
  const _CompletionTasksSheet({required this.openTasks});

  @override
  State<_CompletionTasksSheet> createState() => _CompletionTasksSheetState();
}

class _CompletionTasksSheetState extends State<_CompletionTasksSheet> {
  /// Дефолт по спеке — «Отметить все выполненными».
  JournalTasksFinishChoice _choice = JournalTasksFinishChoice.markDone;

  /// Превью: до 5 задач, остальные — строкой «…и ещё N».
  static const int _previewLimit = 5;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final tasks = widget.openTasks;
    final preview = tasks.take(_previewLimit).toList();
    final rest = tasks.length - preview.length;

    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Завершить объект?', style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold)),
                const SizedBox(height: 4),
                Text(
                  // ✅ ИЗМЕНЕНО (29a): JournalTabHelpers.pluralTasks → pluralTasks
                  // (из lib/utils/russian_plural.dart, шаг 28a).
                  'Осталось ${tasks.length} ${pluralTasks(tasks.length)}',
                  style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
          Flexible(
            child: SingleChildScrollView(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  ...preview.map((t) => _previewRow(t, cs)),
                  if (rest > 0)
                    Text('…и ещё $rest', style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                  const SizedBox(height: 12),
                  _option(JournalTasksFinishChoice.markDone, 'Отметить все выполненными', 'Задачи закроются, журнал сохранится'),
                  _option(JournalTasksFinishChoice.keep, 'Оставить как есть', 'Незакрытые задачи останутся в архиве'),
                  _option(JournalTasksFinishChoice.toFacts, 'Превратить задачи в факты', 'Станут справкой без чекбоксов'),
                  const SizedBox(height: 12),
                  // Строка-успокоение (спека, сцена I).
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(Icons.inventory_2_outlined, size: 16, color: cs.onSurfaceVariant),
                      const SizedBox(width: 8),
                      Expanded(
                        child: Text(
                          'Журнал переедет в архив вместе с объектом. Ничего не потеряется.',
                          style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant, height: 1.3),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: Row(
              children: [
                const Spacer(),
                TextButton(onPressed: () => Navigator.pop(context), child: const Text('Отмена')),
                const SizedBox(width: 8),
                FilledButton.icon(
                  onPressed: () => Navigator.pop(context, _choice),
                  icon: const Icon(Icons.check, size: 18),
                  label: const Text('Завершить'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// Строка превью задачи: иконка + заголовок (или тело), 1 строка.
  Widget _previewRow(JournalNote t, ColorScheme cs) {
    final text = (t.title != null && t.title!.trim().isNotEmpty) ? t.title! : t.body;
    return Padding(
      padding: const EdgeInsets.only(bottom: 4),
      child: Row(
        children: [
          Icon(Icons.check_circle_outline, size: 16, color: cs.onSurfaceVariant),
          const SizedBox(width: 8),
          Expanded(child: Text(text, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13))),
        ],
      ),
    );
  }

  /// Тайл-опция с радио-иконкой (без RadioListTile — без deprecated API).
  Widget _option(JournalTasksFinishChoice value, String title, String subtitle) {
    final cs = Theme.of(context).colorScheme;
    final selected = _choice == value;
    return InkWell(
      onTap: () => setState(() => _choice = value),
      borderRadius: BorderRadius.circular(12),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 4),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                size: 20, color: selected ? cs.primary : cs.onSurfaceVariant),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: TextStyle(fontSize: 14, fontWeight: FontWeight.w600, color: selected ? cs.onSurface : cs.onSurfaceVariant)),
                  Text(subtitle, style: TextStyle(fontSize: 12, color: cs.onSurfaceVariant)),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}