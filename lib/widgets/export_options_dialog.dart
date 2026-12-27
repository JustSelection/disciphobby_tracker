// lib/widgets/export_options_dialog.dart
import 'package:flutter/material.dart';

/// ✅ НОВОЕ (4/5): действие, выбранное пользователем в диалоге экспорта.
///  - `copy`  — скопировать отчёт в буфер обмена (без файла/Share);
///  - `share` — сохранить файл и открыть системное меню «Поделиться».
enum ExportAction { copy, share }

/// ✅ НОВОЕ (4/5): результат диалога экспорта — что включить и куда
/// отправить. `null` от [showExportOptionsDialog] означает «Отмена».
class ExportOptionsResult {
  /// «Выгрузить мысли» (дневник) — `notes`.
  final bool includeNotes;

  /// «Выгрузить журнал» — `journal_notes` + `journal_sections`.
  final bool includeJournal;

  /// Куда: копировать в буфер или поделиться файлом.
  final ExportAction action;

  const ExportOptionsResult({
    required this.includeNotes,
    required this.includeJournal,
    required this.action,
  });
}

/// ✅ НОВОЕ (4/5): показывает диалог опций экспорта категории.
///
/// Возвращает [ExportOptionsResult] при подтверждении (любая из кнопок
/// «Копировать»/«Поделиться»), или `null` при отмене (кнопка «Отмена»
/// или тап по фону).
///
/// Чекбоксы по умолчанию `false` — при отмене/подтверждении без
/// изменений отчёт **байт-в-байт** как раньше (без секций мыслей/журнала).
Future<ExportOptionsResult?> showExportOptionsDialog(BuildContext context) {
  return showDialog<ExportOptionsResult>(
    context: context,
    builder: (_) => const _ExportOptionsDialog(),
  );
}

class _ExportOptionsDialog extends StatefulWidget {
  const _ExportOptionsDialog();

  @override
  State<_ExportOptionsDialog> createState() => _ExportOptionsDialogState();
}

class _ExportOptionsDialogState extends State<_ExportOptionsDialog> {
  bool _includeNotes = false;
  bool _includeJournal = false;

  /// Закрывает диалог с результатом [action].
  void _close(ExportAction action) {
    Navigator.of(context).pop(
      ExportOptionsResult(
        includeNotes: _includeNotes,
        includeJournal: _includeJournal,
        action: action,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      title: const Text('Экспорт категории'),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Что включить в отчёт?',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.outline,
            ),
          ),
          const SizedBox(height: 8),
          // ✅ «Выгрузить мысли» — notes (дневник).
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: _includeNotes,
            onChanged: (v) => setState(() => _includeNotes = v ?? false),
            title: const Text('Мысли из дневника'),
            subtitle: Text(
              'Записи по каждому объекту (по порядку, с датами)',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
            secondary: const Icon(Icons.edit_note_outlined),
          ),
          // ✅ «Выгрузить журнал» — journal_notes + journal_sections.
          CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            value: _includeJournal,
            onChanged: (v) => setState(() => _includeJournal = v ?? false),
            title: const Text('Журнал'),
            subtitle: Text(
              'Задачи и факты по разделам каждого объекта',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
            secondary: const Icon(Icons.menu_book_outlined),
          ),
        ],
      ),
      actions: [
        // Отмена — возвращает null (showDialog закроется, результат null).
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Отмена'),
        ),
        // Вторичное действие — копирование в буфер.
        TextButton(
          onPressed: () => _close(ExportAction.copy),
          child: const Text('Копировать'),
        ),
        // Primary — сохранить файл + «Поделиться».
        FilledButton(
          onPressed: () => _close(ExportAction.share),
          child: const Text('Поделиться'),
        ),
      ],
    );
  }
}