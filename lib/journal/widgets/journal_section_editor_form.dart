// lib/journal/widgets/journal_section_editor_form.dart
import 'package:flutter/material.dart';
import '../../services/emoji_picker_service.dart';

/// ✅ НОВОЕ: поле имени раздела (спека разд. 6).
///
/// Обязательное, автофокус (по спеке — клавиатура сразу).
/// Ошибка приходит от родителя (`errorText`), очищается при вводе —
/// родитель (20c) подписан на контроллер и сбрасывает.
class JournalSectionNameField extends StatelessWidget {
  final TextEditingController controller;
  final String? errorText;
  final ValueChanged<String>? onChanged;

  const JournalSectionNameField({
    super.key,
    required this.controller,
    this.errorText,
    this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      autofocus: true,
      onChanged: onChanged,
      textInputAction: TextInputAction.done,
      decoration: InputDecoration(
        labelText: 'Название раздела',
        // ✅ ИЗМЕНЕНО (5/9): хинт «Тайники» → «Цитаты» (книжный аналог).
        hintText: 'Например, «Цитаты»',
        border: const OutlineInputBorder(),
        isDense: true,
        errorText: errorText,
      ),
    );
  }
}

/// ✅ НОВОЕ: строка выбора эмодзи раздела (спека разд. 6).
///
/// Кнопка с текущим эмодзи + подсказка. Тап открывает полный
/// Unicode-пикер через `EmojiPickerService.show(context)` — тот же,
/// что в остальном приложении. Дефолт эмодзи — `JournalSectionDefaults.emoji`
/// (`📁`), задаёт родитель (20c) при инициализации состояния.
///
/// Если пользователь закрыл пикер без выбора (`null`) — эмодзи не меняется.
class JournalEmojiRow extends StatelessWidget {
  final String emoji;
  final ValueChanged<String> onChanged;

  const JournalEmojiRow({
    super.key,
    required this.emoji,
    required this.onChanged,
  });

  Future<void> _pick(BuildContext context) async {
    final picked = await EmojiPickerService.show(context);
    if (picked != null && picked.isNotEmpty) {
      onChanged(picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Row(
      children: [
        // Кнопка с текущим эмодзи.
        InkWell(
          onTap: () => _pick(context),
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 56,
            height: 56,
            decoration: BoxDecoration(
              color: cs.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: cs.outlineVariant),
            ),
            alignment: Alignment.center,
            child: Text(emoji, style: const TextStyle(fontSize: 28, height: 1.0)),
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                'Эмодзи раздела',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: cs.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                // ✅ ИЗМЕНЕНО (5/9): убрано «из всех Unicode».
                'Тап — выбрать эмодзи',
                style: TextStyle(
                  fontSize: 11,
                  color: cs.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}