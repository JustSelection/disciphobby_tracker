// lib/journal/screens/journal_section_editor_sheet.dart
import 'package:flutter/material.dart';
import '../../database/app_database.dart';
import '../services/journal_repository.dart';
import '../utils/journal_constants.dart';
import '../widgets/journal_section_editor_form.dart';
import '../widgets/journal_section_editor_parts.dart';

/// ✅ НОВОЕ: лист создания/редактирования раздела (спека разд. 6).
///
/// Входы: «＋» в рейле (create) или карандаш в управлении разделами (edit).
/// Собирает: имя (обязательное, автофокус), эмодзи (дефолт `📁`,
/// тап → полный Unicode-пикер через `EmojiPickerService`), сетка цветов (8),
/// живое превью чипа, кнопка «Создать» / «Сохранить».
///
/// Валидация: пустое имя → подсказка под полем, лист не закрывается.
/// Сохранение: create → `repo.createSection`, edit → `repo.updateSection`.
Future<void> showJournalSectionEditorSheet(
  BuildContext context, {
  required AppDatabase db,
  required int objectId,
  JournalSection? editing,
}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _SectionEditorSheet(
        db: db,
        objectId: objectId,
        editing: editing,
      ),
    );

class _SectionEditorSheet extends StatefulWidget {
  final AppDatabase db;
  final int objectId;
  final JournalSection? editing;

  const _SectionEditorSheet({
    required this.db,
    required this.objectId,
    this.editing,
  });

  @override
  State<_SectionEditorSheet> createState() => _SectionEditorSheetState();
}

class _SectionEditorSheetState extends State<_SectionEditorSheet> {
  late final TextEditingController _nameController;
  late final JournalRepository _repo;
  late String _emoji;
  late int _colorIndex;
  String? _errorText;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _repo = JournalRepository(widget.db);
    final e = widget.editing;
    _nameController = TextEditingController(text: e?.name ?? '');
    _emoji = e?.emoji ?? JournalSectionDefaults.emoji;
    _colorIndex = e?.colorIndex ?? JournalSectionDefaults.colorIndex;
    _nameController.addListener(() {
      if (_errorText != null) setState(() => _errorText = null);
    });
  }

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_busy) return;
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _errorText = 'Введите название');
      return;
    }
    setState(() { _busy = true; _errorText = null; });
    try {
      final e = widget.editing;
      if (e != null) {
        await _repo.updateSection(
          e.id,
          name: name,
          emoji: _emoji,
          colorIndex: _colorIndex,
        );
      } else {
        await _repo.createSection(
          objectId: widget.objectId,
          name: name,
          emoji: _emoji,
          colorIndex: _colorIndex,
        );
      }
    } catch (_) {
      if (mounted) setState(() => _busy = false);
      return;
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final isEdit = widget.editing != null;
    return Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Text(
                isEdit ? 'Редактировать раздел' : 'Создать раздел',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
            const SizedBox(height: 8),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    JournalSectionNameField(
                      controller: _nameController,
                      errorText: _errorText,
                    ),
                    const SizedBox(height: 16),
                    JournalEmojiRow(
                      emoji: _emoji,
                      onChanged: (e) => setState(() => _emoji = e),
                    ),
                    const SizedBox(height: 16),
                    const Text('Цвет раздела'),
                    const SizedBox(height: 8),
                    JournalColorPickerGrid(
                      selectedIndex: _colorIndex,
                      onSelected: (i) => setState(() => _colorIndex = i),
                    ),
                    const SizedBox(height: 16),
                    const Text('Превью'),
                    const SizedBox(height: 8),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: JournalSectionPreview(
                        colorIndex: _colorIndex,
                        emoji: _emoji,
                        name: _nameController.text,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
              child: Row(
                children: [
                  const Spacer(),
                  TextButton(
                    onPressed: () => Navigator.of(context).pop(),
                    child: const Text('Отмена'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    onPressed: _busy ? null : _save,
                    child: Text(isEdit ? 'Сохранить' : 'Создать'),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}