// lib/journal/widgets/journal_tags_field.dart
import 'package:flutter/material.dart';

/// ✅ НОВОЕ: поле тегов заметки + превью-чипы (спека разд. 4, поле 5).
///
/// Ввод через запятую. Превью под полем: каждое значение → чип `#tag`,
/// пустые/пробельные отбрасываются, дубликаты схлопываются
/// (через LinkedHashSet — сохраняет порядок первого вхождения).
///
/// Контроллер — от родителя (17d), чтобы читать значение при сохранении
/// и заполнять поле при редактировании. Программные изменения текста
/// (например, «Сохранить и ещё» сбрасывает теги) тоже отражаются в превью
/// через `addListener`.
///
/// Пустой текст → превью не рисуется (`SizedBox.shrink`).
class JournalTagsField extends StatefulWidget {
  final TextEditingController controller;

  /// Опционально — если родитель хочет реагировать на каждый ввод.
  final ValueChanged<String>? onChanged;

  const JournalTagsField({
    super.key,
    required this.controller,
    this.onChanged,
  });

  @override
  State<JournalTagsField> createState() => _JournalTagsFieldState();
}

class _JournalTagsFieldState extends State<JournalTagsField> {
  @override
  void initState() {
    super.initState();
    // ✅ Слушаем контроллер, чтобы превью обновлялось и при программных
    // изменениях текста (не только по вводу пользователя).
    widget.controller.addListener(_onControllerChanged);
  }

  @override
  void didUpdateWidget(covariant JournalTagsField oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller.removeListener(_onControllerChanged);
      widget.controller.addListener(_onControllerChanged);
    }
  }

  @override
  void dispose() {
    widget.controller.removeListener(_onControllerChanged);
    super.dispose();
  }

  void _onControllerChanged() {
    if (mounted) setState(() {});
  }

  /// Парсинг тегов: split(',') → trim → not empty → уникальные (порядок).
  List<String> _parseTags(String raw) {
    final set = <String>{};
    for (final part in raw.split(',')) {
      final t = part.trim();
      if (t.isNotEmpty) set.add(t);
    }
    return set.toList();
  }

  @override
  Widget build(BuildContext context) {
    final tags = _parseTags(widget.controller.text);
    final cs = Theme.of(context).colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: widget.controller,
          onChanged: widget.onChanged,
          textInputAction: TextInputAction.done,
          decoration: const InputDecoration(
            labelText: 'Теги',
            hintText: 'Через запятую (необязательно)',
            isDense: true,
            border: OutlineInputBorder(),
          ),
        ),
        if (tags.isNotEmpty) ...[
          const SizedBox(height: 8),
          // ✅ Превью-чипы: каждое значение → «#tag».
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
}