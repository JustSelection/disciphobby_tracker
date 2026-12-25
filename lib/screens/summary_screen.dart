// lib/screens/summary_screen.dart
import 'dart:async';
import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import '../database/app_database.dart';
import '../main.dart';
import '../journal/integration/journal_tab_content_factory.dart';
import '../journal/integration/summary_content_sliver.dart';
import '../journal/integration/summary_edit_actions.dart';
import '../journal/services/journal_sheet_orchestrator.dart';
import '../journal/utils/journal_tab_helpers.dart';
import '../journal/widgets/journal_tabs_segment.dart';

/// ✅ ИЗМЕНЕНО (25c): интеграция табов [Итоги][Журнал] (спека A, разд. 11).
///
/// `body` переведён с `SingleChildScrollView` на `CustomScrollView` со
/// slivers: pinned-сегмент `[Итоги][Журнал]` + контент выбранного таба.
///
/// Состав таба:
/// - «Итоги» — `SummaryContentSliver` (25b): имя, рейтинг, статистика,
///   рецензия, хронология (как раньше — содержимое не менялось).
/// - «Журнал» — `JournalTabContentFactory.build(isArchived: true)` (25a):
///   архивный режим (бирюзовая плашка вместо «Продолжить», спека разд. 11).
///
/// FAB «＋» (новая заметка Журнала) — **только на табе «Журнал»**
/// (по спеке разд. 11: «Редактирование разрешено, FAB на месте»).
///
/// `_editRating` / `_editReview` / `_editNote` → `SummaryEditActions.*`
/// (25c-1): логика байт-в-байт, вынесена ради лимита строк.
///
/// ⚠️ Известное несоответствие (компромисс): в 25b `SummaryContentSliver`
/// включает ВСЁ содержимое «Итогов» (шапка + контент) единым sliver'ом,
/// поэтому сегмент `[Итоги][Журнал]` расположен НАД всем содержимым
/// «Итогов», а не под рейтингом (спека A). Работает, но не 100% по спеке.
/// Правильный вариант — разделить 25b на HeroSliver + BodySliver
/// (отдельный мод 25b). Пока оставлено так — не тормозим.
///
/// ⚠️ Отложено в фазу 2 (спека разд. 11): «⋯» в AppBar рядом со звездой
/// → «Вернуть в работу» (меняет `status` объекта на active, трогает
/// данные объекта — отдельным шагом).
class SummaryScreen extends StatefulWidget {
  final HobbyObject object;
  const SummaryScreen({super.key, required this.object});

  @override
  State<SummaryScreen> createState() => _SummaryScreenState();
}

class _SummaryScreenState extends State<SummaryScreen> {
  /// ✅ НОВОЕ (25c): выбранный таб. 0 — Итоги (дефолт), 1 — Журнал.
  int _selectedTab = 0;

  /// ✅ НОВОЕ (25c): число открытых задач — бейдж на табе «Журнал».
  int _openTasksCount = 0;

  /// ✅ НОВОЕ (25c): подписка на заметки Журнала (для бейджа).
  StreamSubscription<List<JournalNote>>? _journalNotesSub;

  /// ✅ НОВОЕ (25c): sliver-контроллер таба «Журнал» (архивный режим).
  /// Создаётся один раз в initState — при setState родителя не
  /// пересоздаётся, значит State `JournalTabContent` сохраняется.
  /// ⚠️ Известное ограничение (как в 24b): при переключении
  /// Итоги → Журнал → Итоги State теряется (sliver не рендерится при
  /// `_selectedTab == 0`). Фикс — отдельным шагом
  /// (SliverVisibility(maintainState: true) в 25c/23).
  Widget? _journalSliver;

  @override
  void initState() {
    super.initState();
    _journalSliver = JournalTabContentFactory.build(
      context: context,
      db: db,
      objectId: widget.object.id,
      isArchived: true, // ✅ архивный режим (спека разд. 11)
    );
    _journalNotesSub = (db.select(db.journalNotes)
          ..where((t) => t.objectId.equals(widget.object.id)))
        .watch()
        .listen((notes) {
      if (!mounted) return;
      final count = JournalTabHelpers.openTasks(notes).length;
      if (count != _openTasksCount) {
        setState(() => _openTasksCount = count);
      }
    });
  }

  @override
  void didUpdateWidget(covariant SummaryScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // ✅ На случай смены объекта (обычно SummaryScreen живёт для одного).
    if (oldWidget.object.id != widget.object.id) {
      _journalNotesSub?.cancel();
      _journalSliver = JournalTabContentFactory.build(
        context: context,
        db: db,
        objectId: widget.object.id,
        isArchived: true,
      );
      _journalNotesSub = (db.select(db.journalNotes)
            ..where((t) => t.objectId.equals(widget.object.id)))
          .watch()
          .listen((notes) {
        if (!mounted) return;
        final count = JournalTabHelpers.openTasks(notes).length;
        if (count != _openTasksCount) {
          setState(() => _openTasksCount = count);
        }
      });
    }
  }

  @override
  void dispose() {
    _journalNotesSub?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final objectStream = (db.select(db.hobbyObjects)
          ..where((t) => t.id.equals(widget.object.id)))
        .watchSingle();

    return StreamBuilder<HobbyObject>(
      stream: objectStream,
      builder: (context, objSnapshot) {
        if (!objSnapshot.hasData) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final obj = objSnapshot.data!;

        final notesStream = (db.select(db.notes)
              ..where((t) => t.objectId.equals(widget.object.id))
              ..orderBy([(t) => drift.OrderingTerm(expression: t.createdAt, mode: drift.OrderingMode.desc)]))
            .watch();

        return StreamBuilder<List<Note>>(
          stream: notesStream,
          builder: (context, notesSnapshot) {
            final notes = notesSnapshot.data ?? [];

            // ✅ Делегат pinned-сегмента [Итоги][Журнал].
            final tabsDelegate = JournalTabsSegmentDelegate(
              selectedTab: _selectedTab,
              onChanged: (i) => setState(() => _selectedTab = i),
              firstLabel: 'Итоги',
              openTasksCount: _openTasksCount,
            );

            return Scaffold(
              appBar: AppBar(
                title: const Text('Завершенный объект'),
                actions: [
                  IconButton(
                    icon: const Icon(Icons.star_border),
                    tooltip: 'Редактировать оценку',
                    // ✅ через SummaryEditActions (25c-1) — логика байт-в-байт
                    onPressed: () => SummaryEditActions.editRating(context, db, obj),
                  ),
                ],
              ),
              // ✅ ИЗМЕНЕНО (25c): SingleChildScrollView → CustomScrollView
              // со slivers: pinned-сегмент + контент выбранного таба.
              // ⚠️ Компромисс: сегмент над всем содержимым «Итогов» (см. doc).
              body: CustomScrollView(
                slivers: [
                  SliverPersistentHeader(
                    pinned: true,
                    delegate: tabsDelegate,
                  ),
                  if (_selectedTab == 0)
                    SummaryContentSliver(
                      object: obj,
                      notes: notes,
                      onEditRating: () =>
                          SummaryEditActions.editRating(context, db, obj),
                      onEditReview: () =>
                          SummaryEditActions.editReview(context, db, obj),
                      onNoteTap: (note) =>
                          SummaryEditActions.editNote(context, db, note),
                    )
                  else
                    // ✅ null-aware element (Dart 3.8+) — как в 23.
                    ?_journalSliver,
                ],
              ),
              // ✅ FAB «＋» — только на табе «Журнал» (спека разд. 11:
              // «Редактирование разрешено, FAB на месте»). На «Итогах» —
              // как раньше (FAB не было).
              floatingActionButton: _selectedTab == 1
                  ? FloatingActionButton(
                      onPressed: () => JournalSheetOrchestrator.openEditor(
                        context,
                        db: db,
                        objectId: widget.object.id,
                      ),
                      tooltip: 'Новая заметка',
                      child: const Icon(Icons.add),
                    )
                  : null,
            );
          },
        );
      },
    );
  }
}