// lib/journal/screens/journal_editor_sheet.dart
import 'package:flutter/material.dart';
import '../../database/app_database.dart';
import '../widgets/journal_editor_fields.dart';
import '../widgets/journal_editor_footer.dart';
import 'journal_editor_actions.dart';

/// ✅ НОВОЕ: лист «Новая заметка / Редактировать» (спека разд. 4).
/// Собирает `JournalEditorFields` (17d-2) + `JournalEditorFooter` (17d-3),
/// валидация (шейк через GlobalKey), save/delete через `JournalEditorActions`.
/// Drag handle — встроенный (`showDragHandle: true`).
///
/// ⚠️ Родитель (16c) обязан вызвать `repo.ensureInbox(objectId)` до показа,
/// если у объекта нет разделов — иначе `sections` пуст и `_sectionId = 0`.
Future<void> showJournalEditorSheet(
  BuildContext context, {
  required AppDatabase db,
  required int objectId,
  required List<JournalSection> sections,
  JournalNote? editing,
  int? preselectedSectionId,
  JournalNoteType? preselectedType,
  bool autofocus = true,
}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _EditorSheet(
        db: db,
        objectId: objectId,
        sections: sections,
        editing: editing,
        preselectedSectionId: preselectedSectionId,
        preselectedType: preselectedType,
        autofocus: autofocus,
      ),
    );

class _EditorSheet extends StatefulWidget {
  final AppDatabase db;
  final int objectId;
  final List<JournalSection> sections;
  final JournalNote? editing;
  final int? preselectedSectionId;
  final JournalNoteType? preselectedType;
  final bool autofocus;

  const _EditorSheet({
    required this.db,
    required this.objectId,
    required this.sections,
    this.editing,
    this.preselectedSectionId,
    this.preselectedType,
    this.autofocus = true,
  });

  @override
  State<_EditorSheet> createState() => _EditorSheetState();
}

class _EditorSheetState extends State<_EditorSheet> {
  late final TextEditingController _body, _title, _tags;
  final GlobalKey<JournalEditorFieldsState> _fieldsKey = GlobalKey();
  late JournalNoteType _type;
  late int _sectionId;
  bool _pinned = false, _reminder = false, _spoiler = false;
  String? _err;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    final e = widget.editing;
    _body = TextEditingController(text: e?.body ?? '');
    _title = TextEditingController(text: e?.title ?? '');
    _tags = TextEditingController(text: e?.tags ?? '');
    _type = e?.type ?? widget.preselectedType ?? JournalNoteType.fact;
    _sectionId = e?.sectionId ?? widget.preselectedSectionId ??
        (widget.sections.isNotEmpty ? widget.sections.first.id : 0);
    _pinned = e?.isPinned ?? false;
    _reminder = e?.isReminder ?? false;
    _spoiler = e?.isSpoiler ?? false;
    _body.addListener(() {
      if (_err != null) setState(() => _err = null);
    });
  }

  @override
  void dispose() {
    _body.dispose();
    _title.dispose();
    _tags.dispose();
    super.dispose();
  }

  Future<void> _save({required bool andMore}) async {
    if (_busy) return;
    final body = _body.text.trim();
    if (body.isEmpty) {
      setState(() => _err = 'Введите текст');
      _fieldsKey.currentState?.shakeBody();
      return;
    }
    setState(() { _busy = true; _err = null; });

    // ✅ control_flow_in_finally: убран `return` из `finally`.
    // Теперь try/catch: при ошибке — сброс `_busy`, лист остаётся
    // открытым (данные не теряются). После блока — обычный сценарий.
    try {
      await JournalEditorActions.save(
        db: widget.db, objectId: widget.objectId, sectionId: _sectionId,
        type: _type, body: body, title: _title.text.trim(),
        tags: _tags.text.trim(), isPinned: _pinned, isReminder: _reminder,
        isSpoiler: _spoiler, editing: widget.editing,
      );
    } catch (_) {
      if (mounted) setState(() => _busy = false);
      return;
    }

    if (!mounted) return;
    if (andMore) {
      _body.clear(); _title.clear(); _tags.clear();
      setState(() {
        _pinned = false; _reminder = false; _spoiler = false; _busy = false;
      });
    } else {
      Navigator.of(context).pop();
    }
  }

  Future<void> _delete() async {
    final e = widget.editing;
    if (e == null) return;
    await JournalEditorActions.delete(context, widget.db, e);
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
                isEdit ? 'Редактировать' : 'Новая заметка',
                style: Theme.of(context).textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
              ),
            ),
            const SizedBox(height: 8),
            Flexible(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: JournalEditorFields(
                  key: _fieldsKey,
                  bodyController: _body,
                  titleController: _title,
                  tagsController: _tags,
                  type: _type,
                  onTypeChanged: (t) => setState(() => _type = t),
                  sections: widget.sections,
                  sectionId: _sectionId,
                  onSectionChanged: (id) => setState(() => _sectionId = id),
                  isPinned: _pinned,
                  onPinnedChanged: (v) => setState(() => _pinned = v),
                  isReminder: _reminder,
                  onReminderChanged: (v) => setState(() => _reminder = v),
                  isSpoiler: _spoiler,
                  onSpoilerChanged: (v) => setState(() => _spoiler = v),
                  autofocus: widget.autofocus,
                  bodyErrorText: _err,
                ),
              ),
            ),
            JournalEditorFooter(
              onSave: () => _save(andMore: false),
              onSaveAndMore: isEdit ? null : () => _save(andMore: true),
              onDelete: isEdit ? _delete : null,
            ),
          ],
        ),
      ),
    );
  }
}