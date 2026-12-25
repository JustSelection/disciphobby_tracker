// lib/journal/services/journal_undo_service.dart
import 'package:flutter/material.dart';

/// ✅ НОВОЕ: единая точка undo-тостов Журнала.
///
/// Спека (разд. 13): все деструктивные действия аддона дают undo-тост
/// на 5 секунд. Без двойных подтверждений (исключение — удаление раздела
/// с заметками, там подтверждение в UI).
class JournalUndoService {
  JournalUndoService._();

  /// Дефолтное окно undo по спеке — 5 секунд.
  static const Duration defaultDuration = Duration(seconds: 5);

  /// Подпись кнопки action по спеке.
  static const String undoLabel = 'Отменить';

  /// Базовый вызов. Показывает SnackBar с текстом [message] и кнопкой
  /// [undoLabel], по тапу — вызывает [onUndo].
  ///
  /// Безопасно: если контекст уже размонтирован или нет ScaffoldMessenger —
  /// молча выходит (undo недоступен, но приложение не падает).
  static void show(
    BuildContext context, {
    required String message,
    required VoidCallback onUndo,
    Duration duration = defaultDuration,
  }) {
    if (!context.mounted) return;
    final messenger = ScaffoldMessenger.maybeOf(context);
    if (messenger == null) return;

    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        content: Text(message),
        duration: duration,
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: undoLabel,
          onPressed: onUndo,
        ),
      ),
    );
  }

  /// «Заметка удалена · Отменить» — сцена D (спека разд. 5).
  static void showDeleted(
    BuildContext context, {
    String message = 'Заметка удалена',
    required VoidCallback onUndo,
  }) {
    show(context, message: message, onUndo: onUndo);
  }

  /// «Удалено N · Отменить» — bulk (спека разд. 7).
  static void showBulkDeleted(
    BuildContext context, {
    required int count,
    required VoidCallback onUndo,
  }) {
    show(context, message: 'Удалено $count', onUndo: onUndo);
  }

  /// «Объект завершён · Отменить» — сцена I (спека разд. 10).
  static void showCompleted(
    BuildContext context, {
    required VoidCallback onUndo,
  }) {
    show(context, message: 'Объект завершён', onUndo: onUndo);
  }

  /// «Восстановлено» — на случай, когда undo-тост нужен на позитивном
  /// действии (спека разд. 6).
  static void showRestored(
    BuildContext context, {
    String message = 'Восстановлено',
    required VoidCallback onUndo,
  }) {
    show(context, message: message, onUndo: onUndo);
  }
}