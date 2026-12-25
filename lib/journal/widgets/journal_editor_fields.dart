// lib/journal/widgets/journal_editor_fields.dart
import 'package:flutter/material.dart';
import '../../database/app_database.dart';
import 'journal_type_selector.dart';
import 'journal_section_picker_chips.dart';
import 'journal_tags_field.dart';

/// ✅ НОВОЕ: все поля формы редактора заметки одним виджетом
/// (спека разд. 4, поля 1–6). Собирает:
/// - JournalTypeSelector (17a)
/// - JournalSectionPickerChips (17b)
/// - TextField «Текст» (обязательное, автофокус, шейк при ошибке)
/// - TextField «Заголовок» (опциональное)
/// - JournalTagsField (17c)
/// - 3 тумблера: Закрепить / Напомнить при старте / Спойлер
///
/// Шейк при пустом теле: метод `shakeBody()` (на State). Вызывается
/// через GlobalKey из родителя (17d-4) при провале валидации.
/// Ошибка отображается через `bodyErrorText` (тоже от родителя;
/// родитель очищает при первом вводе в поле).
///
/// Все контроллеры — от родителя (единый источник правды для save/reset).
class JournalEditorFields extends StatefulWidget {
  final TextEditingController bodyController;
  final TextEditingController titleController;
  final TextEditingController tagsController;

  final JournalNoteType type;
  final ValueChanged<JournalNoteType> onTypeChanged;

  final List<JournalSection> sections;
  final int sectionId;
  final ValueChanged<int> onSectionChanged;

  final bool isPinned;
  final ValueChanged<bool> onPinnedChanged;
  final bool isReminder;
  final ValueChanged<bool> onReminderChanged;
  final bool isSpoiler;
  final ValueChanged<bool> onSpoilerChanged;

  /// Автофокус на поле «Текст». По спеке — да (клавиатура сразу).
  final bool autofocus;

  /// Текст ошибки под полем «Текст». Null → нет ошибки.
  /// Родитель выставляет при провале валидации и очищает при вводе.
  final String? bodyErrorText;

  const JournalEditorFields({
    super.key,
    required this.bodyController,
    required this.titleController,
    required this.tagsController,
    required this.type,
    required this.onTypeChanged,
    required this.sections,
    required this.sectionId,
    required this.onSectionChanged,
    required this.isPinned,
    required this.onPinnedChanged,
    required this.isReminder,
    required this.onReminderChanged,
    required this.isSpoiler,
    required this.onSpoilerChanged,
    this.autofocus = true,
    this.bodyErrorText,
  });

  @override
  State<JournalEditorFields> createState() => JournalEditorFieldsState();
}

class JournalEditorFieldsState extends State<JournalEditorFields>
    with SingleTickerProviderStateMixin {
  late final AnimationController _shake;
  late final Animation<double> _shakeAnim;

  @override
  void initState() {
    super.initState();
    _shake = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    );
    // ✅ Шейк: 0 → -8 → +8 → -4 → 0 (затухающие колебания).
    _shakeAnim = TweenSequence<double>([
      TweenSequenceItem(tween: Tween(begin: 0.0, end: -8.0), weight: 1),
      TweenSequenceItem(tween: Tween(begin: -8.0, end: 8.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: 8.0, end: -4.0), weight: 2),
      TweenSequenceItem(tween: Tween(begin: -4.0, end: 0.0), weight: 1),
    ]).animate(_shake);
  }

  @override
  void dispose() {
    _shake.dispose();
    super.dispose();
  }

  /// Запустить шейк поля «Текст». Вызывается из родителя (17d-4)
  /// через GlobalKey при провале валидации.
  void shakeBody() => _shake.forward(from: 0);

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        // Поле 1: тип (Факт / Задача).
        JournalTypeSelector(
          value: widget.type,
          onChanged: widget.onTypeChanged,
        ),
        const SizedBox(height: 16),
        // Поле 2: раздел.
        JournalSectionPickerChips(
          sections: widget.sections,
          selectedId: widget.sectionId,
          onSelected: widget.onSectionChanged,
        ),
        const SizedBox(height: 16),
        // Поле 3: тело (обязательное, автофокус, шейк).
        AnimatedBuilder(
          animation: _shakeAnim,
          builder: (_, child) => Transform.translate(
            offset: Offset(_shakeAnim.value, 0),
            child: child,
          ),
          child: TextField(
            controller: widget.bodyController,
            autofocus: widget.autofocus,
            minLines: 3,
            maxLines: 8,
            decoration: InputDecoration(
              labelText: 'Текст *',
              hintText: 'Что нужно запомнить?',
              border: const OutlineInputBorder(),
              alignLabelWithHint: true,
              errorText: widget.bodyErrorText,
            ),
          ),
        ),
        const SizedBox(height: 12),
        // Поле 4: заголовок (опционально).
        TextField(
          controller: widget.titleController,
          decoration: const InputDecoration(
            labelText: 'Заголовок',
            hintText: 'Заголовок (необязательно)',
            border: OutlineInputBorder(),
            isDense: true,
          ),
        ),
        const SizedBox(height: 12),
        // Поле 5: теги (ввод через запятую + превью-чипы).
        JournalTagsField(controller: widget.tagsController),
        const SizedBox(height: 8),
        // Поле 6: тумблеры.
        _toggle(
          icon: Icons.push_pin_outlined,
          label: 'Закрепить',
          value: widget.isPinned,
          onChanged: widget.onPinnedChanged,
        ),
        _toggle(
          icon: Icons.notifications_active_outlined,
          label: 'Напомнить при старте сессии',
          value: widget.isReminder,
          onChanged: widget.onReminderChanged,
        ),
        _toggle(
          icon: Icons.visibility_off_outlined,
          label: 'Спойлер',
          value: widget.isSpoiler,
          onChanged: widget.onSpoilerChanged,
        ),
      ],
    );
  }

  Widget _toggle({
    required IconData icon,
    required String label,
    required bool value,
    required ValueChanged<bool> onChanged,
  }) {
    return SwitchListTile(
      title: Text(label, style: const TextStyle(fontSize: 13)),
      secondary: Icon(icon, size: 20),
      value: value,
      onChanged: onChanged,
      dense: true,
      contentPadding: EdgeInsets.zero,
    );
  }
}