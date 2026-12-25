// lib/journal/widgets/journal_section_header.dart
import 'package:flutter/material.dart';
import '../../database/app_database.dart';

/// ✅ НОВОЕ: заголовок секции раздела в виде «Разделы» (спека разд. 3, B3).
///
/// Состав:
/// - цветная полоска слева (цвет раздела, [color]);
/// - эмодзи раздела;
/// - имя раздела;
/// - счётчик заметок (пилюля);
/// - шеврон сворачивания (▼/▶);
/// - «＋» — быстрая заметка в этот раздел.
///
/// Состояние свёрнутости приходит снаружи (`isCollapsed`) и меняется
/// через `onToggleCollapse`. Хранилище — на стороне родителя
/// (`journal_sections_list.dart` + persistent на объект, спека B3).
///
/// Тап по всей строке = сворачивание (по умолчанию). Если нужна другая
/// реакция — задать `onHeaderTap`.
class JournalSectionHeader extends StatelessWidget {
  final JournalSection section;

  /// Число заметок в разделе (для пилюли-счётчика).
  final int noteCount;

  /// Свёрнут ли раздел.
  final bool isCollapsed;

  /// Колбэк сворачивания/разворачивания. Обязателен по смыслу —
  /// если null, шеврон disabled (не кликается).
  final VoidCallback? onToggleCollapse;

  /// «＋» — быстрая заметка в этот раздел. Null → кнопка скрыта.
  final VoidCallback? onAddNote;

  /// Тап по строке целиком. По умолчанию = onToggleCollapse.
  final VoidCallback? onHeaderTap;

  /// Цвет раздела (полоска слева).
  final Color color;

  const JournalSectionHeader({
    super.key,
    required this.section,
    required this.noteCount,
    required this.isCollapsed,
    required this.onToggleCollapse,
    this.onAddNote,
    this.onHeaderTap,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final effectiveTap = onHeaderTap ?? onToggleCollapse;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        onTap: effectiveTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 44), // тап-таргет ≥ 44pt
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: Row(
              children: [
                // Цветная полоска раздела (ассоциация с корешками карточек).
                Container(
                  width: 3,
                  height: 20,
                  decoration: BoxDecoration(
                    color: color,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(width: 8),
                Text(
                  section.emoji,
                  style: const TextStyle(fontSize: 18, height: 1.0),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    section.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // Пилюля-счётчик заметок в разделе.
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 2),
                  decoration: BoxDecoration(
                    color: cs.secondaryContainer.withValues(alpha: 0.7),
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '$noteCount',
                    style: TextStyle(
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                      color: cs.onSecondaryContainer,
                      height: 1.2,
                    ),
                  ),
                ),
                const SizedBox(width: 4),
                // Шеврон сворачивания.
                IconButton(
                  icon: Icon(
                    isCollapsed ? Icons.expand_more : Icons.expand_less,
                    size: 20,
                  ),
                  visualDensity: VisualDensity.compact,
                  padding: EdgeInsets.zero,
                  constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                  onPressed: onToggleCollapse,
                  tooltip: isCollapsed ? 'Развернуть' : 'Свернуть',
                ),
                // «＋» — быстрая заметка в этот раздел.
                if (onAddNote != null)
                  IconButton(
                    icon: const Icon(Icons.add, size: 20),
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
                    onPressed: onAddNote,
                    tooltip: 'Добавить заметку',
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}