// lib/journal/widgets/journal_note_sheet_parts.dart
import 'package:flutter/material.dart';
import '../../database/app_database.dart';
import '../utils/journal_constants.dart';

/// ✅ НОВОЕ: части листа чтения заметки (спека разд. 5) — мета-сетка
/// и быстрые тумблеры. Вынесены, чтобы `journal_note_sheet.dart` (18c)
/// уместился в 180 строк.
///
/// `JournalNoteMetaGrid` — сетка «создана / изменена / раздел»:
/// - Created / Updated: формат «25 дек 2026».
/// - Раздел: цветная точка + эмодзи + имя (передаётся снаружи как
///   `section`, чтобы не искать повторно).
/// - «Сессия» не показывается: в схеме `JournalNotes` поля нет.
///
/// `JournalNoteQuickToggles` — три быстрых тумблера:
/// - 📌 Закрепить (всегда)
/// - ☑ Выполнено (только для task)
/// - 👁 Спойлер (всегда)
///
/// Тумблеры — pure UI; запись в БД делает родитель (18c) через колбэки.
/// Live-обновление — за счёт StreamBuilder в родителе.

/// ✅ Мета-сетка: создана / изменена / раздел.
class JournalNoteMetaGrid extends StatelessWidget {
  final JournalNote note;

  /// Раздел заметки (null → строка раздела не показывается).
  final JournalSection? section;

  const JournalNoteMetaGrid({
    super.key,
    required this.note,
    this.section,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final labelStyle = TextStyle(fontSize: 11, color: cs.onSurfaceVariant);
    final valueStyle = TextStyle(fontSize: 13, color: cs.onSurface);

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest.withValues(alpha: 0.5),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          _row('Создана', _formatDate(note.createdAt), labelStyle, valueStyle),
          _row('Изменена', _formatDate(note.updatedAt), labelStyle, valueStyle),
          if (section != null)
            _sectionRow(section!, labelStyle, valueStyle),
        ],
      ),
    );
  }

  Widget _row(String label, String value, TextStyle labelStyle,
          TextStyle valueStyle) =>
      Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(
              width: 90,
              child: Text(label, style: labelStyle),
            ),
            Expanded(child: Text(value, style: valueStyle)),
          ],
        ),
      );

  Widget _sectionRow(JournalSection s, TextStyle labelStyle,
      TextStyle valueStyle) {
    final color = JournalPalette.byIndex(s.colorIndex);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 3),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(
            width: 90,
            child: Text('Раздел', style: labelStyle),
          ),
          Expanded(
            child: Row(
              children: [
                Container(
                  width: 8,
                  height: 8,
                  decoration: BoxDecoration(
                    color: color,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
                Text(s.emoji, style: const TextStyle(fontSize: 13, height: 1.0)),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    s.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: valueStyle,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  /// «25 дек 2026» — русские сокращения, без intl.
  static String _formatDate(DateTime d) {
    const months = [
      'янв', 'фев', 'мар', 'апр', 'мая', 'июн',
      'июл', 'авг', 'сен', 'окт', 'ноя', 'дек',
    ];
    return '${d.day} ${months[d.month - 1]} ${d.year}';
  }
}

/// ✅ Быстрые тумблеры: 📌 закрепить / ☑ выполнено / 👁 спойлер.
/// ☑ показывается только для задач (`type == task`).
class JournalNoteQuickToggles extends StatelessWidget {
  final JournalNote note;
  final ValueChanged<bool>? onPinnedChanged;
  final ValueChanged<bool>? onCompletedChanged;
  final ValueChanged<bool>? onSpoilerChanged;

  const JournalNoteQuickToggles({
    super.key,
    required this.note,
    this.onPinnedChanged,
    this.onCompletedChanged,
    this.onSpoilerChanged,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final isTask = note.type == JournalNoteType.task;

    return Wrap(
      spacing: 4,
      children: [
        _toggle(
          icon: note.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
          tooltip: note.isPinned ? 'Открепить' : 'Закрепить',
          isActive: note.isPinned,
          activeColor: cs.primary,
          onTap: onPinnedChanged == null
              ? null
              : () => onPinnedChanged!(!note.isPinned),
        ),
        if (isTask)
          _toggle(
            icon: note.isCompleted
                ? Icons.check_circle
                : Icons.check_circle_outline,
            tooltip: note.isCompleted
                ? 'Отметить невыполненной'
                : 'Отметить выполненной',
            isActive: note.isCompleted,
            activeColor: Colors.green,
            onTap: onCompletedChanged == null
                ? null
                : () => onCompletedChanged!(!note.isCompleted),
          ),
        _toggle(
          icon: note.isSpoiler
              ? Icons.visibility_off
              : Icons.visibility_off_outlined,
          tooltip: note.isSpoiler ? 'Скрыть спойлер' : 'Пометить спойлером',
          isActive: note.isSpoiler,
          activeColor: cs.primary,
          onTap: onSpoilerChanged == null
              ? null
              : () => onSpoilerChanged!(!note.isSpoiler),
        ),
      ],
    );
  }

  Widget _toggle({
    required IconData icon,
    required String tooltip,
    required bool isActive,
    required Color activeColor,
    required VoidCallback? onTap,
  }) {
    return IconButton(
      icon: Icon(
        icon,
        size: 22,
        color: isActive ? activeColor : null,
      ),
      tooltip: tooltip,
      onPressed: onTap,
    );
  }
}