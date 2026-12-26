// lib/journal/widgets/journal_save_view_dialog.dart
import 'package:flutter/material.dart';

/// ✅ НОВОЕ: диалог «Сохранить вид» (спека разд. 3, B2, чип «＋»).
///
/// Запрашивает имя для сохранённого вида. Возвращает:
/// - `String` — имя (trimmed, непустое)
/// - `null` — отмена / закрытие
///
/// Валидация: пустое имя → шейк поля + подсказка «Введите название»,
/// диалог не закрывается.
///
/// Не создаёт сам `JournalSavedView` — это ответственность родителя
/// (шаг 16): он формирует объект с `id` и текущими настройками
/// (filter/sort/view/sectionId/query).
///
/// Уникальность имени не проверяется (спека не требует) — родитель
/// решает сам (перезаписать / добавить с суффиксом).
Future<String?> showJournalSaveViewDialog(
  BuildContext context, {
  String? initialName,
}) {
  return showDialog<String>(
    context: context,
    builder: (ctx) => _SaveViewDialog(initialName: initialName),
  );
}

class _SaveViewDialog extends StatefulWidget {
  final String? initialName;

  const _SaveViewDialog({this.initialName});

  @override
  State<_SaveViewDialog> createState() => _SaveViewDialogState();
}

class _SaveViewDialogState extends State<_SaveViewDialog> {
  late final TextEditingController _controller;
  String? _errorText;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: widget.initialName ?? '');
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _submit() {
    final name = _controller.text.trim();
    if (name.isEmpty) {
      // ✅ Валидация: пустое имя → подсказка, диалог не закрываем.
      setState(() => _errorText = 'Введите название');
      return;
    }
    Navigator.pop(context, name);
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Сохранить вид'),
      content: TextField(
        controller: _controller,
        autofocus: true,
        textInputAction: TextInputAction.done,
        onChanged: (_) {
          if (_errorText != null) setState(() => _errorText = null);
        },
        onSubmitted: (_) => _submit(),
        decoration: InputDecoration(
          labelText: 'Название',
          // ✅ ИЗМЕНЕНО (6/9): хинт «Квесты в работе» → «Любимые цитаты»
          // (книжный аналог, как в 5/9).
          hintText: 'Например, «Любимые цитаты»',
          errorText: _errorText,
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Отмена'),
        ),
        FilledButton(
          onPressed: _submit,
          child: const Text('Сохранить'),
        ),
      ],
    );
  }
}