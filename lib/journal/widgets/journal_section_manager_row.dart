// lib/journal/widgets/journal_section_manager_row.dart
import 'package:flutter/material.dart';
import '../../database/app_database.dart';
import '../utils/journal_constants.dart';

/// ✅ НОВОЕ: строка раздела в листе «Управление разделами» (спека разд. 6).
///
/// Состав: цветная точка, эмодзи, имя (ellipsis), счётчик заметок,
/// ↑ / ↓ (перестановка порядка стрелками — спека: «Порядок — стрелками,
/// не драгом»), ✏ (редактирование), 🗑 (удаление с выбором).
///
/// Колбэки nullable: у первой строки `onMoveUp = null` (кнопка disabled),
/// у последней — `onMoveDown = null`. Родитель (21c) передаёт `null`
/// для крайних случаев.
///
/// 🗑 → `onDelete` → родитель покажет лист-выбор «Перенести N заметок
/// во "Входящие" / Удалить вместе с заметками» (`showJournalDeleteSectionSheet`).
class JournalSectionManagerRow extends StatelessWidget {
  final JournalSection section;
  final int noteCount;
  final VoidCallback? onMoveUp;
  final VoidCallback? onMoveDown;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  const JournalSectionManagerRow({
    super.key,
    required this.section,
    required this.noteCount,
    this.onMoveUp,
    this.onMoveDown,
    required this.onEdit,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dotColor = JournalPalette.byIndex(section.colorIndex);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 2),
      child: Row(
        children: [
          // Цветная точка раздела.
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          // Эмодзи раздела.
          Text(section.emoji, style: const TextStyle(fontSize: 16, height: 1.0)),
          const SizedBox(width: 8),
          // Имя раздела (flex, ellipsis).
          Expanded(
            child: Text(
              section.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: cs.onSurface,
              ),
            ),
          ),
          const SizedBox(width: 4),
          // Счётчик заметок в разделе.
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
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
          // ↑↓ — перестановка порядка стрелками (не драгом, спека).
          _iconBtn(Icons.arrow_upward, 'Выше', onMoveUp),
          _iconBtn(Icons.arrow_downward, 'Ниже', onMoveDown),
          // ✏ — редактирование раздела.
          _iconBtn(Icons.edit_outlined, 'Редактировать', onEdit),
          // 🗑 — удаление (лист-выбор покажет родитель).
          _iconBtn(
            Icons.delete_outline,
            'Удалить',
            onDelete,
            color: cs.error,
          ),
        ],
      ),
    );
  }

  Widget _iconBtn(
    IconData icon,
    String tooltip,
    VoidCallback? onTap, {
    Color? color,
  }) {
    return IconButton(
      icon: Icon(icon, size: 18, color: color),
      tooltip: tooltip,
      padding: EdgeInsets.zero,
      constraints: const BoxConstraints(minWidth: 36, minHeight: 36),
      visualDensity: VisualDensity.compact,
      onPressed: onTap,
    );
  }
}