// lib/journal/screens/journal_note_sheet.dart
import 'package:flutter/material.dart';
import '../../database/app_database.dart';
import '../services/journal_repository.dart';
import '../widgets/journal_note_sheet_parts.dart';
import '../widgets/journal_note_sheet_body.dart';

/// ✅ НОВОЕ: лист «Заметка» — чтение + быстрые действия (спека разд. 5).
///
/// Состав: `JournalNoteSheetBody` (18b: чипы, заголовок, текст, теги) →
/// `JournalNoteMetaGrid` (18a: создана/изменена/раздел) →
/// `JournalNoteQuickToggles` (18a: 📌/☑/👁) → футер
/// `[Редактировать] [Перенести] [⋯]`.
///
/// Live-обновления: `StreamBuilder` на `note.id` (`watchSingleOrNull`).
/// Тумблеры пишут в БД через `JournalRepository` — поток сам обновит UI.
///
/// Защита: если заметка удалена извне (`snap.hasData && snap.data == null`) —
/// post-frame `Navigator.pop` (закрываем лист, не падаем).
///
/// Колбэки `onEdit`/`onMove`/`onMore` — наружу (родитель 16c знает id,
/// подписан на поток, перечитает актуальное). Лист чужие шиты не открывает.
///
/// ✅ ИЗМЕНЕНО (мод 18c): кнопки футера теперь закрывают лист ПЕРЕД вызовом
/// колбэка (`_popAndCall`). Иначе при `onEdit` → editor или `onMore` →
/// actions_sheet лист чтения оставался под новым листом (UX-баг). Аналог
/// `_popAndCall` в `journal_note_actions_sheet.dart` (шаг 19).
///
/// `initialNote` — fallback до первого emit'а стрима (мгновенный рендер).
Future<void> showJournalNoteSheet(
  BuildContext context, {
  required AppDatabase db,
  required JournalNote note,
  required List<JournalSection> sections,
  VoidCallback? onEdit,
  VoidCallback? onMove,
  VoidCallback? onMore,
}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _NoteSheet(
        db: db,
        initialNote: note,
        sections: sections,
        onEdit: onEdit,
        onMove: onMove,
        onMore: onMore,
      ),
    );

class _NoteSheet extends StatefulWidget {
  final AppDatabase db;
  final JournalNote initialNote;
  final List<JournalSection> sections;
  final VoidCallback? onEdit;
  final VoidCallback? onMove;
  final VoidCallback? onMore;

  const _NoteSheet({
    required this.db,
    required this.initialNote,
    required this.sections,
    this.onEdit,
    this.onMove,
    this.onMore,
  });

  @override
  State<_NoteSheet> createState() => _NoteSheetState();
}

class _NoteSheetState extends State<_NoteSheet> {
  late final JournalRepository _repo;

  @override
  void initState() {
    super.initState();
    _repo = JournalRepository(widget.db);
  }

  JournalSection? _findSection(int? id) {
    if (id == null) return null;
    for (final s in widget.sections) {
      if (s.id == id) return s;
    }
    return null;
  }

  Future<void> _togglePinned(JournalNote note, bool v) =>
      _repo.updateNote(note.id, isPinned: v);

  Future<void> _toggleCompleted(JournalNote note, bool v) =>
      _repo.toggleCompleted(note.id, v);

  Future<void> _toggleSpoiler(JournalNote note, bool v) =>
      _repo.updateNote(note.id, isSpoiler: v);

  /// ✅ НОВОЕ (мод 18c): закрыть лист, затем вызвать колбэк.
  /// Без этого при `onEdit` → editor / `onMore` → actions_sheet
  /// лист чтения остаётся под новым листом.
  void _popAndCall(VoidCallback? cb) {
    Navigator.of(context).pop();
    cb?.call();
  }

  @override
  Widget build(BuildContext context) {
    final stream = (widget.db.select(widget.db.journalNotes)
          ..where((t) => t.id.equals(widget.initialNote.id)))
        .watchSingleOrNull();

    return StreamBuilder<JournalNote?>(
      stream: stream,
      builder: (context, snap) {
        // ✅ Защита: заметка удалена извне (была, стала null) —
        // закрываем лист post-frame, не падаем на mid-build pop.
        if (snap.hasData && snap.data == null) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (mounted) Navigator.of(context).maybePop();
          });
          return const SizedBox.shrink();
        }

        // Fallback на initialNote до первого emit'а стрима.
        final note = snap.hasData ? snap.data! : widget.initialNote;
        final section = _findSection(note.sectionId);

        return SafeArea(
          top: false,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      // Тело: чипы, заголовок, полный текст, теги.
                      JournalNoteSheetBody(note: note, section: section),
                      const SizedBox(height: 16),
                      // Мета-сетка: создана / изменена / раздел.
                      JournalNoteMetaGrid(note: note, section: section),
                      const SizedBox(height: 8),
                      // Быстрые тумблеры: 📌 / ☑ (только задача) / 👁.
                      JournalNoteQuickToggles(
                        note: note,
                        onPinnedChanged: (v) => _togglePinned(note, v),
                        onCompletedChanged: (v) => _toggleCompleted(note, v),
                        onSpoilerChanged: (v) => _toggleSpoiler(note, v),
                      ),
                    ],
                  ),
                ),
              ),
              // ---------- Футер ----------
              Padding(
                padding: const EdgeInsets.fromLTRB(16, 4, 8, 8),
                child: Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        // ✅ _popAndCall: закрыть лист → вызвать onEdit.
                        onPressed: () => _popAndCall(widget.onEdit),
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text('Редактировать'),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: OutlinedButton.icon(
                        // ✅ _popAndCall: закрыть лист → вызвать onMove.
                        onPressed: () => _popAndCall(widget.onMove),
                        icon: const Icon(Icons.drive_file_move_outline,
                            size: 18),
                        label: const Text('Перенести'),
                      ),
                    ),
                    if (widget.onMore != null)
                      IconButton(
                        icon: const Icon(Icons.more_horiz),
                        tooltip: 'Действия',
                        // ✅ _popAndCall: закрыть лист → вызвать onMore.
                        onPressed: () => _popAndCall(widget.onMore),
                      ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}