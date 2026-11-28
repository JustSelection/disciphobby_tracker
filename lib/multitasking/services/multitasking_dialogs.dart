// lib/multitasking/services/multitasking_dialogs.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// Диалоги подтверждения для режима «Многозадачность».
///
/// Оформлены по образцу _confirmDelete в queue_card_widget.dart:
/// AlertDialog со скруглением 20, title / content / actions.
///
/// Возвращают:
///   true  — пользователь подтвердил,
///   false — отмена (закрытие через системный «назад»/тап по фону),
///   null  — не может быть возвращён (AlertDialog с barrierDismissible
///           всегда возвращает bool? — false при отмене).
class MultitaskingDialogs {
  const MultitaskingDialogs._();

  /// Предупреждение при ВКЛЮЧЕНИИ режима.
  /// Главная цель приложения — «один активный объект» — будет нарушена.
  static Future<bool?> showEnableWarning(BuildContext context) async {
    HapticFeedback.selectionClick();
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final theme = Theme.of(ctx);
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text('Включить многозадачность?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Главная цель приложения — концентрация на одном деле — '
                'будет нарушена.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              Text(
                'Вы сможете вести до 100 активных и до 100 отложенных '
                'объектов одновременно.',
                style: theme.textTheme.bodyMedium,
              ),
              const SizedBox(height: 12),
              Text(
                'При выключении режима все активные и отложенные объекты '
                'вернутся в очередь. История активности сохранится.',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.outline,
                ),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Отмена'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: theme.colorScheme.primary,
              ),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Включить'),
            ),
          ],
        );
      },
    );
    return result ?? false;
  }

  /// Предупреждение при ВЫКЛЮЧЕНИИ режима.
  /// Показывает реальные числа объектов, которые вернутся в очередь.
  static Future<bool?> showDisableWarning(
    BuildContext context, {
    required int activeCount,
    required int deferredCount,
  }) async {
    HapticFeedback.selectionClick();
    final total = activeCount + deferredCount;
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) {
        final theme = Theme.of(ctx);
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text('Выключить многозадачность?'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                total == 0
                    ? 'Сейчас нет активных или отложенных объектов. '
                      'Режим можно выключить без потерь.'
                    : 'В очередь вернутся:',
                style: theme.textTheme.bodyMedium,
              ),
              if (activeCount > 0) ...[
                const SizedBox(height: 8),
                Text(
                  '• Активных: $activeCount',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              if (deferredCount > 0) ...[
                const SizedBox(height: 8),
                Text(
                  '• Отложенных: $deferredCount',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
              if (total > 0) ...[
                const SizedBox(height: 12),
                Text(
                  'История активности сохранится и будет доступна '
                  'в завершённых объектах.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.outline,
                  ),
                ),
              ],
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: const Text('Отмена'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () => Navigator.pop(ctx, true),
              child: const Text('Выключить'),
            ),
          ],
        );
      },
    );
    return result ?? false;
  }
}