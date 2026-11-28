// lib/widgets/active_object_screen_body.dart
import 'package:flutter/material.dart';
import '../database/app_database.dart';
import 'active_object_header_widget.dart';
import 'active_object_notes_list_widget.dart';

/// Виджет тела экрана активного объекта (отвечает только за UI).
class ActiveObjectScreenBody extends StatelessWidget {
  final bool isLoading;
  final List<Note> notes;
  final HobbyObject object;

  final Future<void> Function() onRefresh;
  final VoidCallback onEmojiTap;
  final VoidCallback onNameTap;
  final Function(Note) onNoteTap;

  /// Колбэк удаления заметки. Если null — свайп-удаление отключено
  /// (обратная совместимость для старых вызовов).
  final void Function(Note note)? onNoteDeleted;

  const ActiveObjectScreenBody({
    super.key,
    required this.isLoading,
    required this.notes,
    required this.object,
    required this.onRefresh,
    required this.onEmojiTap,
    required this.onNameTap,
    required this.onNoteTap,
    this.onNoteDeleted,
  });

  @override
  Widget build(BuildContext context) {
    if (isLoading) {
      return const Center(child: CircularProgressIndicator());
    }

    return RefreshIndicator(
      onRefresh: onRefresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          SliverToBoxAdapter(
            child: ActiveObjectHeaderWidget(
              object: object,
              notesCount: notes.length,
              onEmojiTap: onEmojiTap,
              onNameTap: onNameTap,
            ),
          ),
          ActiveObjectNotesListWidget(
            notes: notes,
            onNoteTap: onNoteTap,
            onNoteDeleted: onNoteDeleted,
          ),
          const SliverToBoxAdapter(child: SizedBox(height: 150)),
        ],
      ),
    );
  }
}