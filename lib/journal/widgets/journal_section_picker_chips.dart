// lib/journal/widgets/journal_section_picker_chips.dart
import 'package:flutter/material.dart';
import '../../database/app_database.dart';
import '../utils/journal_constants.dart';

/// ✅ НОВОЕ: горизонтальные чипы разделов для выбора в листе редактора
/// заметки (спека разд. 4, поле 2).
///
/// Активный чип подсвечен `primaryContainer`, неактивный —
/// `surfaceContainerHighest`. Тап → `onSelected(section.id)`.
///
/// Родитель (17d) обязан вызвать `repo.ensureInbox(objectId)` до показа
/// листа — иначе `sections` может быть пустым. На пустом списке
/// возвращаем `SizedBox.shrink()` (защита, не падаем).
///
/// Длинные имена обрезаются (`maxWidth: 160` + ellipsis), цветная точка
/// соответствует цвету раздела в рейле/корешках карточек.
class JournalSectionPickerChips extends StatelessWidget {
  final List<JournalSection> sections;
  final int selectedId;
  final ValueChanged<int> onSelected;

  const JournalSectionPickerChips({
    super.key,
    required this.sections,
    required this.selectedId,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    if (sections.isEmpty) return const SizedBox.shrink();

    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        children: sections
            .map((s) => Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: _SectionPickChip(
                    section: s,
                    isSelected: s.id == selectedId,
                    onTap: () => onSelected(s.id),
                  ),
                ))
            .toList(),
      ),
    );
  }
}

/// ✅ Чип раздела для выбора.
class _SectionPickChip extends StatelessWidget {
  final JournalSection section;
  final bool isSelected;
  final VoidCallback onTap;

  const _SectionPickChip({
    required this.section,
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
              color: isSelected
                  ? cs.primaryContainer
                  : cs.surfaceContainerHighest,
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
                  constraints: const BoxConstraints(maxWidth: 160),
                  child: Text(
                    section.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isSelected
                          ? cs.onPrimaryContainer
                          : cs.onSurface,
                    ),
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