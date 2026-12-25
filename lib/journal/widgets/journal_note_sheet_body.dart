// lib/journal/widgets/journal_note_sheet_body.dart
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../../database/app_database.dart';
import '../utils/journal_constants.dart';

/// ✅ НОВОЕ: тело листа чтения заметки (спека разд. 5).
///
/// Состав:
/// - Чипы: раздел (цветная точка + эмодзи + имя) и тип (📌 Факт / ☑ Задача).
/// - Заголовок (если непустой, `headlineSmall` bold).
/// - Полный текст (без `maxLines`, без обрезки).
/// - Теги (Wrap чипов `#tag`).
///
/// Спойлер: если `note.isSpoiler` — тело заблюрено + пилюля
/// «Спойлер — показать». Раскрытие — локально в этом виджете (Stateful),
/// НЕ синхронизировано с `_SpoilerBody._revealed` из карточки (шаг 9).
/// Спека разд. 13: «раскрытие на сессию приложения» — в карточке это
/// уже реализовано; в листе — свой локальный флаг. Если нужна общая
/// синхронизация — вынесем `_revealed` в сервис (правка шага 9 + 18b).
class JournalNoteSheetBody extends StatelessWidget {
  final JournalNote note;

  /// Раздел заметки. Null → чип раздела не рисуется (битые данные).
  final JournalSection? section;

  const JournalNoteSheetBody({
    super.key,
    required this.note,
    this.section,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    final hasTitle = note.title != null && note.title!.trim().isNotEmpty;
    final tags = _parseTags(note.tags ?? '');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // ---------- Чипы: раздел + тип ----------
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            if (section != null) _sectionChip(section!, cs),
            _typeChip(note.type, cs),
          ],
        ),
        const SizedBox(height: 16),

        // ---------- Заголовок (если есть) ----------
        if (hasTitle) ...[
          Text(
            note.title!,
            style: theme.textTheme.headlineSmall?.copyWith(
              fontWeight: FontWeight.w700,
              height: 1.25,
            ),
          ),
          const SizedBox(height: 12),
        ],

        // ---------- Полный текст (без обрезки, с опцией спойлера) ----------
        _BodyText(note: note),
        const SizedBox(height: 16),

        // ---------- Теги ----------
        if (tags.isNotEmpty) ...[
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: tags
                .map((t) => Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 8,
                        vertical: 3,
                      ),
                      decoration: BoxDecoration(
                        color: cs.secondaryContainer.withValues(alpha: 0.6),
                        borderRadius: BorderRadius.circular(6),
                      ),
                      child: Text(
                        '#$t',
                        style: TextStyle(
                          fontSize: 12,
                          color: cs.onSecondaryContainer,
                          height: 1.2,
                        ),
                      ),
                    ))
                .toList(),
          ),
        ],
      ],
    );
  }

  Widget _sectionChip(JournalSection s, ColorScheme cs) {
    final color = JournalPalette.byIndex(s.colorIndex);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: cs.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(14),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
          const SizedBox(width: 6),
          Text(s.emoji, style: const TextStyle(fontSize: 13, height: 1.0)),
          const SizedBox(width: 6),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 180),
            child: Text(
              s.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w600,
                color: cs.onSurface,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _typeChip(JournalNoteType type, ColorScheme cs) {
    final isTask = type == JournalNoteType.task;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: isTask
            ? cs.tertiaryContainer.withValues(alpha: 0.7)
            : cs.secondaryContainer.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Text(
        isTask ? '☑ Задача' : '📌 Факт',
        style: TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: isTask ? cs.onTertiaryContainer : cs.onSecondaryContainer,
        ),
      ),
    );
  }

  /// Парсинг тегов (как в JournalTagsField, шаг 17c):
  /// split(',') → trim → not empty → уникальные (порядок).
  static List<String> _parseTags(String raw) {
    final set = <String>{};
    for (final part in raw.split(',')) {
      final t = part.trim();
      if (t.isNotEmpty) set.add(t);
    }
    return set.toList();
  }
}

/// ✅ Полный текст заметки. Спойлер — блюр + пилюля «Спойлер — показать»,
/// раскрытие локальное (до конца жизни листа / сессии — по факту до
/// закрытия листа, т.к. State живёт, пока лист открыт).
/// Если захотим синхронизацию с карточкой — вынесем Set в сервис.
class _BodyText extends StatefulWidget {
  final JournalNote note;

  const _BodyText({required this.note});

  @override
  State<_BodyText> createState() => _BodyTextState();
}

class _BodyTextState extends State<_BodyText> {
  bool _revealed = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final style = theme.textTheme.bodyLarge?.copyWith(
      height: 1.45,
      color: theme.colorScheme.onSurface,
      decoration: widget.note.isCompleted
          ? TextDecoration.lineThrough
          : null,
    );

    final textWidget = Text(widget.note.body, style: style);

    if (!widget.note.isSpoiler || _revealed) {
      return textWidget;
    }

    return Stack(
      alignment: Alignment.center,
      children: [
        ImageFiltered(
          imageFilter: ui.ImageFilter.blur(sigmaX: 7, sigmaY: 7),
          child: textWidget,
        ),
        Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(18),
            onTap: () => setState(() => _revealed = true),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: theme.colorScheme.surface.withValues(alpha: 0.92),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(
                  color: theme.colorScheme.outlineVariant,
                ),
              ),
              child: const Text(
                'Спойлер — показать',
                style: TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ),
      ],
    );
  }
}