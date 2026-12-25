// lib/journal/services/journal_tab_handlers.dart
import 'package:drift/drift.dart' show Value;
import 'package:flutter/material.dart';
import '../../database/app_database.dart';
import 'journal_repository.dart';
import 'journal_undo_service.dart';

/// ✅ НОВОЕ: CRUD-обёртки для таба «Журнал» (шаг 16c).
///
/// Инкапсулируют: запись в БД (через JournalRepository) + undo-тост
/// для деструктивных действий (через JournalUndoService). Не открывают
/// шиты — это делает tab content (16c), т.к. нужен результат шита
/// и BuildContext.
///
/// Состав:
/// - toggleCompleted — чекбокс задачи (не деструктивно, без undo)
/// - deleteNote — удаление + undo-тост
/// - reorderNotesInSection — drag-reorder в пределах раздела
/// - deleteSection — удаление раздела + undo (перенос во «Входящие»
///   или удаление заметок)
/// - swapSectionOrder — порядок разделов (стрелки ↑↓), pass-through
///
/// Создание/обновление заметок и разделов — прямой вызов repo из шитов
/// (не деструктивно, undo не нужен).
class JournalTabHandlers {
  final JournalRepository repo;
  JournalTabHandlers(this.repo);

  // ---------- ЗАМЕТКИ ----------

  /// Переключить чекбокс задачи. Не деструктивно — без undo.
  Future<void> toggleCompleted(int noteId, bool value) {
    return repo.toggleCompleted(noteId, value);
  }

  /// Удалить заметку + undo-тост «Заметка удалена · Отменить» (5 сек).
  Future<bool> deleteNote(BuildContext context, JournalNote note) async {
    final removed = await repo.deleteNoteReturning(note.id);
    if (removed == null) return false;
    if (context.mounted) {
      JournalUndoService.showDeleted(context, onUndo: () async {
        await repo.restoreNote(removed);
      });
    }
    return true;
  }

  /// Переставить заметку в пределах раздела (drag).
  ///
  /// `sectionNotes` — заметки раздела в порядке ДО drag.
  /// `newIndex` — УЖЕ скорректирован (`onReorderItem`, шаг 11).
  /// Перезаписывает `order` для всех заметок раздела.
  ///
  /// Использует `repo.db.transaction` для атомарности. Прямое обращение
  /// к `repo.db` (стандартный Drift-паттерн) — чтобы не расширять
  /// JournalRepository методом `updateNoteOrder`.
  Future<void> reorderNotesInSection({
    required List<JournalNote> sectionNotes,
    required int oldIndex,
    required int newIndex,
  }) async {
    final reordered = List<JournalNote>.from(sectionNotes);
    final moved = reordered.removeAt(oldIndex);
    reordered.insert(newIndex, moved);

    await repo.db.transaction(() async {
      for (int i = 0; i < reordered.length; i++) {
        await (repo.db.update(repo.db.journalNotes)
              ..where((t) => t.id.equals(reordered[i].id)))
            .write(JournalNotesCompanion(
          order: Value(i),
          updatedAt: Value(DateTime.now()),
        ));
      }
    });
  }

  // ---------- РАЗДЕЛЫ ----------

  /// Удалить раздел + undo-тост (5 сек).
  ///
  /// `transferToInbox` — перенести заметки во «Входящие» (true, дефолт
  /// по спеке) или удалить вместе с разделом (false). Оба варианта —
  /// с undo (спека разд. 6).
  ///
  /// Снимок до удаления: заметки в разделе. Undo восстанавливает раздел
  /// (новый id) и возвращает заметки к нему:
  /// - transferToInbox=true → переносит обратно из «Входящих»;
  /// - transferToInbox=false → восстанавливает удалённые заметки.
  Future<void> deleteSection(
    BuildContext context, {
    required JournalSection section,
    required int objectId,
    required bool transferToInbox,
  }) async {
    // Снимок заметок до удаления.
    final allNotes = await repo.getNotesByObject(objectId);
    final snapshotNotes =
        allNotes.where((n) => n.sectionId == section.id).toList();
    final snapshotIds = snapshotNotes.map((n) => n.id).toSet();

    // Удаление.
    await repo.deleteSection(
      section.id,
      objectId: objectId,
      transferToInbox: transferToInbox,
    );

    // Undo-тост.
    if (!context.mounted) return;
    JournalUndoService.show(
      context,
      message: 'Раздел «${section.name}» удалён',
      onUndo: () async {
        // Восстанавливаем раздел с новым id.
        final newSectionId = await repo.createSection(
          objectId: objectId,
          name: section.name,
          emoji: section.emoji,
          colorIndex: section.colorIndex,
        );
        if (transferToInbox) {
          // Заметки сейчас в «Входящих» — переносим обратно.
          final inbox = await repo.ensureInbox(objectId);
          final currentNotes = await repo.getNotesByObject(objectId);
          for (final n in currentNotes) {
            if (n.sectionId == inbox.id && snapshotIds.contains(n.id)) {
              await repo.updateNote(n.id, sectionId: newSectionId);
            }
          }
        } else {
          // Заметки были удалены — восстанавливаем в новый раздел.
          for (final n in snapshotNotes) {
            // Drift copyWith: для non-nullable sectionId param nullable
            // (null = не менять), newSectionId передаётся корректно.
            await repo.restoreNote(n.copyWith(sectionId: newSectionId));
          }
        }
      },
    );
  }

  /// Поменять порядок разделов (стрелки ↑↓). Pass-through в repo.
  Future<void> swapSectionOrder(JournalSection a, JournalSection b) {
    return repo.swapSectionOrder(a, b);
  }
}