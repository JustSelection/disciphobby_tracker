// lib/journal/widgets/journal_note_spoiler_body.dart
import 'dart:ui' as ui;
import 'package:flutter/material.dart';

/// ✅ НОВОЕ (дробление `journal_note_card`, шаг 1/7): тело заметки с
/// поддержкой спойлера. Вынесено из `_SpoilerBody` (был приватным в
/// `journal_note_card.dart`) в публичный виджет — код байт-в-байт.
///
/// Stateful — чтобы перерисовываться при раскрытии спойлера.
/// Состояние «раскрыт» живёт до конца сессии приложения (статический
/// `Set<int>` по note.id) — по спеке разд. 3 B3 и разд. 13.
///
/// Если `isSpoiler == false` или уже раскрыт — просто `Text` тела
/// (maxLines: 3, ellipsis). Если спойлер — `ImageFiltered` (блюр) +
/// пилюля «Спойлер — показать» поверх.
class JournalNoteSpoilerBody extends StatefulWidget {
  final int noteId;
  final String body;
  final bool isSpoiler;
  final Color bodyColor;
  final bool isDone;

  const JournalNoteSpoilerBody({
    super.key,
    required this.noteId,
    required this.body,
    required this.isSpoiler,
    required this.bodyColor,
    required this.isDone,
  });

  @override
  State<JournalNoteSpoilerBody> createState() => _JournalNoteSpoilerBodyState();
}

class _JournalNoteSpoilerBodyState extends State<JournalNoteSpoilerBody> {
  /// Глобальный (на сессию приложения) Set раскрытых спойлеров.
  static final Set<int> _revealed = <int>{};

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: 13,
      color: widget.bodyColor,
      height: 1.3,
      decoration: widget.isDone ? TextDecoration.lineThrough : null,
    );

    final bodyText = Text(
      widget.body,
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
      style: style,
    );

    // Не спойлер или уже раскрыт — просто текст.
    if (!widget.isSpoiler || _revealed.contains(widget.noteId)) {
      return bodyText;
    }

    // Спойлер: блюр + пилюля «Спойлер — показать».
    return Stack(
      alignment: Alignment.center,
      children: [
        ImageFiltered(
          imageFilter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
          child: bodyText,
        ),
        Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => setState(() => _revealed.add(widget.noteId)),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Theme.of(context)
                    .colorScheme
                    .surface
                    .withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
              child: const Text(
                'Спойлер — показать',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ),
      ],
    );
  }
}