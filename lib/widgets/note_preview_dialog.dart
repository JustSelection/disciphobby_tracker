// lib/widgets/note_preview_dialog.dart
import 'package:flutter/material.dart';
import '../database/app_database.dart';
import '../utils/elapsed_time_formatter.dart';

/// ✅ НОВОЕ: всплывающий диалог с полным текстом заметки.
///
/// Используется в `ReviewStepWidget` (ритуал завершения, шаг 1) — тап
/// по мысли в аккордеоне открывает этот диалог. Заголовок — дата/время
/// заметки (как в `ListTile.subtitle`), тело — `note.content` ЦЕЛИКОМ в
/// `SingleChildScrollView` (длинные мысли прокручиваются). Кнопка
/// «Закрыть» + тап по фону закрывают диалог.
///
/// ✅ Высота контента ограничена 50% экрана — кнопка «Закрыть» всегда
/// видна, даже если мысль очень длинная.
///
/// ♻️ ПЕРЕИСПОЛЬЗУЕТСЯ: изначально — `review_step_widget.dart`; позже
/// можно подключить в других местах (хронология, summary, дневник),
/// где мысли показываются превью и нужен просмотр целиком.
Future<void> showNotePreviewDialog(BuildContext context, Note note) {
  return showDialog<void>(
    context: context,
    builder: (dialogContext) {
      final theme = Theme.of(dialogContext);
      return AlertDialog(
        // ✅ Заголовок — дата/время в том же формате, что в ListTile.subtitle.
        title: Text(
          ElapsedTimeFormatter.formatNoteTimestamp(note.createdAt),
          style: theme.textTheme.titleMedium,
        ),
        // ✅ Тело — полный текст заметки в прокручиваемом контейнере.
        // Ограничение по высоте (50% экрана) — кнопка всегда видна.
        content: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(dialogContext).size.height * 0.5,
          ),
          child: SingleChildScrollView(
            child: Text(
              note.content,
              style: theme.textTheme.bodyMedium,
            ),
          ),
        ),
        actions: [
          // ✅ Кнопка «Закрыть» + тап по фону (barrierDismissible по
          // умолчанию true у showDialog) — оба способа закрыть.
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(),
            child: const Text('Закрыть'),
          ),
        ],
      );
    },
  );
}