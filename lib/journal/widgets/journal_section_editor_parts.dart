// lib/journal/widgets/journal_section_editor_parts.dart
import 'package:flutter/material.dart';
import '../utils/journal_constants.dart';

/// ✅ НОВОЕ: сетка из 8 цветов раздела (спека разд. 6, «сетка цветов»).
///
/// Источник цветов — `JournalPalette.colors`. Активный подсвечен
/// кольцом `onSurface` + галочкой. Тап → `onSelected(index)`.
/// Тап-таргет 40×40 + InkWell (стандарт Material, ≥ 44pt с учётом
/// ripple-зоны).
class JournalColorPickerGrid extends StatelessWidget {
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  const JournalColorPickerGrid({
    super.key,
    required this.selectedIndex,
    required this.onSelected,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 12,
      runSpacing: 12,
      children: List.generate(JournalPalette.colors.length, (i) {
        final color = JournalPalette.colors[i];
        final selected = i == selectedIndex;
        return InkWell(
          onTap: () => onSelected(i),
          customBorder: const CircleBorder(),
          child: Container(
            width: 40,
            height: 40,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
              border: selected
                  ? Border.all(color: cs.onSurface, width: 3)
                  : null,
            ),
            child: selected
                ? const Icon(Icons.check, color: Colors.white, size: 20)
                : null,
          ),
        );
      }),
    );
  }
}

/// ✅ НОВОЕ: живое превью чипа раздела (спека разд. 6, «живое превью»).
///
/// Показывает, как раздел будет выглядеть в рейле/чипах: цветная точка,
/// эмодзи, имя. Если имя пустое — плейсхолдер «Новый раздел».
/// Обновляется по мере ввода имени/выбора эмодзи/цвета (родитель 20c
/// перерисовывает превью в setState).
class JournalSectionPreview extends StatelessWidget {
  final int colorIndex;
  final String emoji;
  final String name;

  const JournalSectionPreview({
    super.key,
    required this.colorIndex,
    required this.emoji,
    required this.name,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dotColor = JournalPalette.byIndex(colorIndex);
    final displayName = name.trim().isEmpty ? 'Новый раздел' : name.trim();

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      decoration: BoxDecoration(
        color: cs.primaryContainer,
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
          Text(emoji, style: const TextStyle(fontSize: 14, height: 1.0)),
          const SizedBox(width: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 200),
            child: Text(
              displayName,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: cs.onPrimaryContainer,
              ),
            ),
          ),
        ],
      ),
    );
  }
}