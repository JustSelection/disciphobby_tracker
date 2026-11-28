// lib/widgets/active_object_notes_list_widget.dart
import 'package:flutter/material.dart';
import '../database/app_database.dart';
import '../screens/note_delete_action.dart';
import 'diary_zero_state.dart';
import 'note_card_widget.dart';

/// Виджет списка заметок активного объекта или заглушка, если их нет.
///
/// Если onNoteDeleted передан — каждая карточка оборачивается в Dismissible
/// (свайп справа налево) с диалогом подтверждения (deleteNoteWithConfirm).
/// Если onNoteDeleted == null — старое поведение (без свайпа).
class ActiveObjectNotesListWidget extends StatelessWidget {
  final List<Note> notes;
  final ValueChanged<Note> onNoteTap;

  /// Колбэк уведомления об удалении (для UI/аналитики).
  /// Если null — свайп-удаление отключено (обратная совместимость).
  final void Function(Note note)? onNoteDeleted;

  const ActiveObjectNotesListWidget({
    super.key,
    required this.notes,
    required this.onNoteTap,
    this.onNoteDeleted,
  });

  @override
  Widget build(BuildContext context) {
    if (notes.isEmpty) {
      return const SliverToBoxAdapter(
        child: DiaryZeroState(),
      );
    }

    final canDelete = onNoteDeleted != null;

    return SliverPadding(
      padding: const EdgeInsets.symmetric(horizontal: 16.0),
      sliver: SliverList(
        delegate: SliverChildBuilderDelegate(
          (context, index) {
            final note = notes[index];
            final card = NoteCardWidget(
              note: note,
              onTap: () => onNoteTap(note),
            );

            if (!canDelete) return card;

            return Dismissible(
              key: ValueKey('note_${note.id}'),
              direction: DismissDirection.endToStart,
              background: Container(
                margin: const EdgeInsets.only(bottom: 12),
                padding: const EdgeInsets.symmetric(horizontal: 20),
                alignment: Alignment.centerRight,
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(
                  Icons.delete_outline,
                  color: Colors.white,
                  size: 28,
                ),
              ),
              // confirmDismiss удаляет из БД и показывает диалог.
              // Если true — Dismissible анимирует исчезновение.
              // StreamBuilder в ActiveObjectScreen перестроит список
              // (элемента в БД уже не будет).
              confirmDismiss: (_) => deleteNoteWithConfirm(
                context: context,
                note: note,
                onDataChanged: () => onNoteDeleted?.call(note),
              ),
              onDismissed: (_) {
                // Ничего: onDataChanged внутри deleteNoteWithConfirm уже
                // перестроил список через StreamBuilder.
                // onDismissed обязателен для Dismissible, но здесь no-op.
              },
              child: card,
            );
          },
          childCount: notes.length,
        ),
      ),
    );
  }
}