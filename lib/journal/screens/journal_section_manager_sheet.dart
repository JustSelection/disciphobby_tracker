// lib/journal/screens/journal_section_manager_sheet.dart
import 'dart:async';
import 'package:drift/drift.dart' show OrderingTerm;
import 'package:flutter/material.dart';
import '../../database/app_database.dart';
import '../services/journal_repository.dart';
import '../services/journal_tab_handlers.dart';
import '../widgets/journal_delete_section_sheet.dart';
import '../widgets/journal_section_manager_row.dart';
import 'journal_section_editor_sheet.dart';

/// ✅ НОВОЕ: лист «Управление разделами» (спека разд. 6, «⚙» в рейле).
///
/// Строки: цветная точка, эмодзи, имя, счётчик, ↑↓ (перестановка стрелками),
/// ✏ (редактировать), 🗑 (удалить с выбором).
///
/// Live-обновления: две подписки на drift-потоки (разделы + заметки объекта),
/// храним в state — не пересоздаём stream на rebuild.
///
/// Обработчики:
/// - ↑↓ → `repo.swapSectionOrder` (порядок меняется в БД → поток обновит UI)
/// - ✏ → `showJournalSectionEditorSheet(editing: section)`
/// - 🗑 → `showJournalDeleteSectionSheet` → `JournalTabHandlers.deleteSection`
///   (undo-тост показывает сам handlers)
/// - «Новый раздел» → `showJournalSectionEditorSheet()` (create)
Future<void> showJournalSectionManagerSheet(
  BuildContext context, {
  required AppDatabase db,
  required int objectId,
}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      showDragHandle: true,
      builder: (_) => _ManagerSheet(db: db, objectId: objectId),
    );

class _ManagerSheet extends StatefulWidget {
  final AppDatabase db;
  final int objectId;
  const _ManagerSheet({required this.db, required this.objectId});

  @override
  State<_ManagerSheet> createState() => _ManagerSheetState();
}

class _ManagerSheetState extends State<_ManagerSheet> {
  late final JournalRepository _repo;
  StreamSubscription<List<JournalSection>>? _sectionsSub;
  StreamSubscription<List<JournalNote>>? _notesSub;
  List<JournalSection>? _sections;
  List<JournalNote>? _notes;

  @override
  void initState() {
    super.initState();
    _repo = JournalRepository(widget.db);
    _sectionsSub = (widget.db.select(widget.db.journalSections)
          ..where((t) => t.objectId.equals(widget.objectId))
          ..orderBy([
            (t) => OrderingTerm(expression: t.order),
            (t) => OrderingTerm(expression: t.createdAt),
          ]))
        .watch()
        .listen((v) {
      if (mounted) setState(() => _sections = v);
    });
    _notesSub = (widget.db.select(widget.db.journalNotes)
          ..where((t) => t.objectId.equals(widget.objectId)))
        .watch()
        .listen((v) {
      if (mounted) setState(() => _notes = v);
    });
  }

  @override
  void dispose() {
    _sectionsSub?.cancel();
    _notesSub?.cancel();
    super.dispose();
  }

  int _countFor(int sectionId) => (_notes ?? const <JournalNote>[])
      .where((n) => n.sectionId == sectionId)
      .length;

  Future<void> _move(int index, int delta, List<JournalSection> sections) async {
    final target = index + delta;
    if (target < 0 || target >= sections.length) return;
    await _repo.swapSectionOrder(sections[index], sections[target]);
  }

  Future<void> _delete(JournalSection s, int count) async {
    final choice = await showJournalDeleteSectionSheet(
      context, section: s, noteCount: count);
    if (choice == null || !mounted) return;
    final handlers = JournalTabHandlers(_repo);
    await handlers.deleteSection(
      context,
      section: s,
      objectId: widget.objectId,
      transferToInbox: choice == SectionDeleteChoice.transferToInbox,
    );
  }

  @override
  Widget build(BuildContext context) {
    final sections = _sections ?? const <JournalSection>[];
    final theme = Theme.of(context);

    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Text(
              'Управление разделами',
              style: theme.textTheme.titleLarge?.copyWith(
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          if (sections.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 24),
              child: Text(
                'Пока нет разделов',
                style: TextStyle(color: theme.colorScheme.onSurfaceVariant),
              ),
            )
          else
            Flexible(
              child: ListView.separated(
                shrinkWrap: true,
                itemCount: sections.length,
                // ✅ unnecessary_underscores: (_, __) → (_, _) (Dart 3.7+
                // wildcard-параметр _ можно использовать несколько раз).
                separatorBuilder: (_, _) => const Divider(height: 1),
                itemBuilder: (_, i) {
                  final s = sections[i];
                  return JournalSectionManagerRow(
                    section: s,
                    noteCount: _countFor(s.id),
                    onMoveUp: i == 0 ? null : () => _move(i, -1, sections),
                    onMoveDown: i == sections.length - 1
                        ? null
                        : () => _move(i, 1, sections),
                    onEdit: () => showJournalSectionEditorSheet(
                      context,
                      db: widget.db,
                      objectId: widget.objectId,
                      editing: s,
                    ),
                    onDelete: () => _delete(s, _countFor(s.id)),
                  );
                },
              ),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
            child: SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () => showJournalSectionEditorSheet(
                  context,
                  db: widget.db,
                  objectId: widget.objectId,
                ),
                icon: const Icon(Icons.add, size: 18),
                label: const Text('Новый раздел'),
              ),
            ),
          ),
        ],
      ),
    );
  }
}