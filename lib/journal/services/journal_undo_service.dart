// lib/journal/services/journal_undo_service.dart
import 'package:flutter/material.dart';

/// ✅ НОВОЕ: единая точка undo-тостов Журнала.
///
/// Спека (разд. 13): все деструктивные действия аддона дают undo-тост
/// на 5 секунд. Без двойных подтверждений (исключение — удаление раздела
/// с заметками, там подтверждение в UI).
///
/// ✅ ИЗМЕНЕНО (фикс бага «undo висит вечно»): к стандартному SnackBar
/// добавлен страховочный таймер — принудительно скрывает тост через
/// `duration + 100ms`, если тот ещё не закрыт. Причина: `SnackBar` с
/// `SnackBarAction` во Flutter не исчезает автоматически по таймеру,
/// если включён accessibility (`MediaQuery.accessibleNavigation` —
/// TalkBack / Screen Reader / Voice Access). В этом случае `duration: 5s`
/// игнорируется — тост висит, пока юзер сам не свайпнёт / не нажмёт
/// «Отменить».
///
/// Алгоритм `show`:
/// 1. `hideCurrentSnackBar()` (как было).
/// 2. `controller = showSnackBar(...)` — сохраняем контроллер.
/// 3. `controller.closed.then(...)` — флаг `wasClosed` (юзер нажал
///    «Отменить» / свайпнул / встроенный таймер сработал / вытеснен
///    следующим `show`).
/// 4. `Future.delayed(duration + 100ms)` — если `wasClosed == false`,
///    принудительно закрываем через `controller.close()`.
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

    // ✅ Сохраняем контроллер — для принудительного скрытия по таймеру.
    final controller = messenger.showSnackBar(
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

    // ✅ Страховочный таймер (фикс бага «висит вечно»).
    //
    // `controller.closed` резолвится, когда SnackBar закрыт:
    // - action (юзер нажал «Отменить»),
    // - swipe (свайпнул вниз),
    // - timeout (встроенный таймер сработал),
    // - hide (вызван `hideCurrentSnackBar` другим `show()`).
    // Если встроенный таймер НЕ сработал (accessibility) — `wasClosed`
    // останется false, и через `duration + 100ms` принудительно закроем.
    var wasClosed = false;
    controller.closed.then((_) => wasClosed = true);
    Future<void>.delayed(duration + const Duration(milliseconds: 100), () {
      if (wasClosed) return;
      controller.close();
    });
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