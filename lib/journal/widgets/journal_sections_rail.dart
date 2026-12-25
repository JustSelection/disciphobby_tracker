// lib/journal/widgets/journal_sections_rail.dart
import 'package:flutter/material.dart';
import '../../database/app_database.dart';
import '../utils/journal_constants.dart';

/// ✅ НОВОЕ: горизонтальный рейл разделов (спека разд. 3, B2, строка 3).
///
/// Структура: [Все] → [чипы разделов] → [＋] [⚙]
/// - Все: снимает фильтр по разделу (`selectedSectionId == null`)
/// - Чип раздела: цветная точка, эмодзи, имя, счётчик
/// - Тап по чипу: фильтр; повторный тап — снять фильтр (→ "Все")
/// - ＋: создать раздел (`onAddSection`)
/// - ⚙: управление разделами (`onManageSections`)
///
/// Тап-таргет ≥ 44pt: `InkWell` с `ConstrainedBox(minHeight: 44)`,
/// визуально чип ~32pt.
///
/// ⚠️ Родитель (шаг 16) должен сбрасывать `selectedSectionId` в `null`
/// при удалении раздела, иначе «Все» не подсветится (id не совпадёт).
class JournalSectionsRail extends StatelessWidget {
  final List<JournalSection> sections;

  /// Выбранный раздел. Null = "Все" (без фильтра).
  final int? selectedSectionId;

  /// Число заметок по sectionId (для счётчика на чипе).
  final Map<int, int> noteCounts;

  /// Колбэк выбора раздела. Null = снять фильтр ("Все").
  final ValueChanged<int?> onSelectSection;

  final VoidCallback onAddSection;
  final VoidCallback onManageSections;

  const JournalSectionsRail({
    super.key,
    required this.sections,
    required this.selectedSectionId,
    required this.noteCounts,
    required this.onSelectSection,
    required this.onAddSection,
    required this.onManageSections,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 8),
        children: [
          _AllChip(
            isSelected: selectedSectionId == null,
            onTap: () => onSelectSection(null),
          ),
          const SizedBox(width: 4),
          ...sections.map((s) {
            final isSelected = selectedSectionId == s.id;
            return Padding(
              padding: const EdgeInsets.only(right: 4),
              child: _SectionChip(
                section: s,
                count: noteCounts[s.id] ?? 0,
                isSelected: isSelected,
                onTap: () {
                  // ✅ Спека B2: повторный тап по активному чипу снимает фильтр.
                  onSelectSection(isSelected ? null : s.id);
                },
              ),
            );
          }),
          _IconChip(
            icon: Icons.add,
            tooltip: 'Новый раздел',
            onTap: onAddSection,
          ),
          _IconChip(
            icon: Icons.settings_outlined,
            tooltip: 'Управление разделами',
            onTap: onManageSections,
          ),
        ],
      ),
    );
  }
}

/// ✅ «Все» — снимает фильтр по разделу.
class _AllChip extends StatelessWidget {
  final bool isSelected;
  final VoidCallback onTap;

  const _AllChip({required this.isSelected, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: isSelected ? cs.primaryContainer : cs.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              'Все',
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isSelected ? cs.onPrimaryContainer : cs.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// ✅ Чип раздела: цветная точка, эмодзи, имя, счётчик.
class _SectionChip extends StatelessWidget {
  final JournalSection section;
  final int count;
  final bool isSelected;
  final VoidCallback onTap;

  const _SectionChip({
    required this.section,
    required this.count,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dotColor = JournalPalette.byIndex(section.colorIndex);

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              color: isSelected ? cs.primaryContainer : cs.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                // Цветная точка раздела.
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: dotColor,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  section.emoji,
                  style: const TextStyle(fontSize: 14, height: 1.0),
                ),
                const SizedBox(width: 6),
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 120),
                  child: Text(
                    section.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isSelected ? cs.onPrimaryContainer : cs.onSurface,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Text(
                  '$count',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: isSelected
                        ? cs.onPrimaryContainer.withValues(alpha: 0.8)
                        : cs.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// ✅ Иконка-кнопка рейла (＋ / ⚙). Тап-таргет 44×44.
class _IconChip extends StatelessWidget {
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  const _IconChip({
    required this.icon,
    required this.tooltip,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return IconButton(
      icon: Icon(icon, size: 20),
      onPressed: onTap,
      tooltip: tooltip,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 44, minHeight: 44),
    );
  }
}