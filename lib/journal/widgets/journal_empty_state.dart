// lib/journal/widgets/journal_empty_state.dart
import 'package:flutter/material.dart';

/// ✅ НОВОЕ: универсальный виджет пустого состояния для Журнала.
///
/// Спека (разд. 3, «Пустые состояния»):
/// - Журнал пуст: «Выгрузи всё, что держишь в голове» + «Первая заметка»
/// - Фильтр пуст: «Ничего не нашлось» + «Сбросить фильтры»
/// - Раздел пуст: «Пусто» + «Добавить заметку»
///
/// Иллюстрация — эмодзи в круге с подложкой primaryContainer
/// (в стилистике проекта, не тянет новые ассеты).
class JournalEmptyState extends StatelessWidget {
  /// Эмодзи-иллюстрация в круге.
  final String emoji;

  /// Заголовок (основной текст).
  final String title;

  /// Подзаголовок (опционально).
  final String? subtitle;

  /// Подпись основной кнопки. Null → кнопка не показывается.
  final String? actionLabel;

  /// Колбэк основной кнопки. Обязателен, если actionLabel != null.
  final VoidCallback? onAction;

  /// Основная кнопка — FilledButton (true) или TextButton (false).
  /// По умолчанию true — для «Первая заметка» и «Добавить заметку»;
  /// для «Сбросить фильтры» фабрика выставляет false.
  final bool isPrimaryAction;

  const JournalEmptyState({
    super.key,
    required this.emoji,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    this.isPrimaryAction = true,
  });

  /// ✅ Фабрика: журнал пуст — сцена B «Пустые состояния».
  factory JournalEmptyState.journalIsEmpty({
    Key? key,
    required VoidCallback onAdd,
  }) {
    return JournalEmptyState(
      key: key,
      emoji: '📖',
      // ✅ ИЗМЕНЕНО (8/9): «Выгрузи из головы всё, что держишь» →
      // «Выгрузи всё, что держишь в голове».
      title: 'Выгрузи всё, что держишь в голове',
      actionLabel: 'Первая заметка',
      onAction: onAdd,
    );
  }

  /// ✅ Фабрика: фильтр пуст — сцена B.
  factory JournalEmptyState.filterIsEmpty({
    Key? key,
    required VoidCallback onReset,
  }) {
    return JournalEmptyState(
      key: key,
      emoji: '🔍',
      title: 'Ничего не нашлось',
      actionLabel: 'Сбросить фильтры',
      onAction: onReset,
      isPrimaryAction: false,
    );
  }

  /// ✅ Фабрика: раздел пуст — сцена B.
  factory JournalEmptyState.sectionIsEmpty({
    Key? key,
    required VoidCallback onAdd,
  }) {
    return JournalEmptyState(
      key: key,
      emoji: '📁',
      title: 'Пусто',
      actionLabel: 'Добавить заметку',
      onAction: onAdd,
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 32, vertical: 24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // Иллюстрация: эмодзи в круге с полупрозрачной подложкой.
            Container(
              width: 96,
              height: 96,
              decoration: BoxDecoration(
                // ✅ withValues(alpha: …): withOpacity deprecated (Flutter 3.27+)
                color: cs.primaryContainer.withValues(alpha: 0.5),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Text(
                emoji,
                style: const TextStyle(fontSize: 40, height: 1.0),
              ),
            ),
            const SizedBox(height: 20),
            Text(
              title,
              style: theme.textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.center,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: 8),
              Text(
                subtitle!,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: cs.onSurfaceVariant,
                ),
                textAlign: TextAlign.center,
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: 20),
              if (isPrimaryAction)
                FilledButton(
                  onPressed: onAction,
                  child: Text(actionLabel!),
                )
              else
                TextButton(
                  onPressed: onAction,
                  child: Text(actionLabel!),
                ),
            ],
          ],
        ),
      ),
    );
  }
}