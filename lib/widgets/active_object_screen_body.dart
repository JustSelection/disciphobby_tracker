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

  /// ✅ НОВОЕ (Журнал): выбранный таб.
  /// 0 — Дневник (по умолчанию, старое поведение), 1 — Журнал.
  final int selectedTab;

  /// ✅ НОВОЕ (Журнал): делегат pinned-сегмента [Дневник/Журнал] под
  /// хедером (`JournalTabsSegmentDelegate`, шаг 22a). Null → сегмент
  /// не показывается (старое поведение, обратная совместимость).
  final SliverPersistentHeaderDelegate? tabsDelegate;

  /// ✅ НОВОЕ (Журнал): sliver-контент таба «Журнал» (`JournalTabContent`,
  /// шаг 16c-2b). Показывается только при `selectedTab == 1`.
  /// ⚠️ Ожидается sliver-виджет (JournalTabContent возвращает
  /// `SliverMainAxisGroup`), не обычный Widget — вставляется прямо в
  /// `CustomScrollView.slivers`.
  final Widget? journalSliver;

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
    // ✅ новые параметры — с дефолтами, обратная совместимость
    this.selectedTab = 0,
    this.tabsDelegate,
    this.journalSliver,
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
          // ✅ НОВОЕ (Журнал): pinned-сегмент под хедером.
          // Прилипает при скролле (спека A). Если tabsDelegate == null —
          // не рисуется (старое поведение).
          if (tabsDelegate != null)
            SliverPersistentHeader(
              pinned: true,
              delegate: tabsDelegate!,
            ),
          // ✅ ИЗМЕНЕНО (Журнал): контент зависит от выбранного таба.
          // При selectedTab == 0 (Дневник, дефолт) — как раньше.
          // При selectedTab == 1 (Журнал) — journalSliver, если передан.
          if (selectedTab == 0)
            ActiveObjectNotesListWidget(
              notes: notes,
              onNoteTap: onNoteTap,
              onNoteDeleted: onNoteDeleted,
            )
          else
            // ✅ use_null_aware_elements: else if (x != null) x → ?x
            // (Dart 3.8+, доступно в проекте, SDK ^3.11.5).
            // Семантика идентична: null → элемент не добавляется.
            ?journalSliver,
          const SliverToBoxAdapter(child: SizedBox(height: 150)),
        ],
      ),
    );
  }
}