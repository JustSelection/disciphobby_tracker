// lib/screens/active_object_screen.dart
import 'dart:async';
import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import '../database/app_database.dart';
import '../main.dart';
import '../widgets/active_object_screen_body.dart';
import 'active_object_screen_actions.dart';
import '../journal/integration/journal_tab_content_factory.dart';
import '../journal/services/journal_sheet_orchestrator.dart';
import '../journal/utils/journal_tab_helpers.dart';
import '../journal/widgets/journal_tabs_segment.dart';

class ActiveObjectScreen extends StatefulWidget {
  final HobbyObject object;
  const ActiveObjectScreen({super.key, required this.object});

  @override
  State<ActiveObjectScreen> createState() => _ActiveObjectScreenState();
}

class _ActiveObjectScreenState extends State<ActiveObjectScreen> {
  /// ✅ НОВОЕ (Журнал): выбранный таб. 0 — Дневник (дефолт), 1 — Журнал.
  int _selectedTab = 0;

  /// ✅ НОВОЕ (Журнал): число открытых задач объекта — для бейджа на табе.
  int _openTasksCount = 0;

  /// ✅ НОВОЕ (Журнал): подписка на заметки Журнала (для бейджа).
  StreamSubscription<List<JournalNote>>? _journalNotesSub;

  /// ✅ НОВОЕ (Журнал): sliver-контроллер таба «Журнал».
  /// Создаётся ОДИН РАЗ в initState — при setState родителя не пересоздаётся,
  /// значит State `JournalTabContent` (поиск/фильтры/сорт/…) сохраняется.
  /// ⚠️ Известное ограничение: при переключении Дневник → Журнал → Дневник
  /// State теряется (sliver не рендерится при `selectedTab == 0`). Фикс —
  /// отдельным шагом (SliverVisibility(maintainState: true) в 23).
  Widget? _journalSliver;

  @override
  void initState() {
    super.initState();
    // ✅ Sliver Журнала: создаём один раз — state сохраняется между setState.
    _journalSliver = JournalTabContentFactory.build(
      context: context,
      db: db,
      objectId: widget.object.id,
    );
    // ✅ Подписка на заметки Журнала — только для подсчёта открытых задач.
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
  void didUpdateWidget(covariant ActiveObjectScreen oldWidget) {
    super.didUpdateWidget(oldWidget);
    // ✅ Если виджет пересоздан для другого объекта — пересоздаём sliver
    // и переподписываемся. (Обычно ActiveObjectScreen живёт для одного
    // объекта, но на всякий случай.)
    if (oldWidget.object.id != widget.object.id) {
      _journalNotesSub?.cancel();
      _journalSliver = JournalTabContentFactory.build(
        context: context,
        db: db,
        objectId: widget.object.id,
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
    // Реактивный поток для самого объекта (имя, эмодзи, даты)
    final objectStream = (db.select(db.hobbyObjects)
          ..where((t) => t.id.equals(widget.object.id)))
        .watchSingle();

    return StreamBuilder<HobbyObject>(
      stream: objectStream,
      builder: (context, objSnapshot) {
        if (!objSnapshot.hasData) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        final currentObject = objSnapshot.data!;

        // Реактивный поток для заметок этого объекта
        final notesStream = (db.select(db.notes)
              ..where((t) => t.objectId.equals(widget.object.id))
              ..orderBy([(t) => drift.OrderingTerm(expression: t.createdAt, mode: drift.OrderingMode.desc)]))
            .watch();

        return StreamBuilder<List<Note>>(
          stream: notesStream,
          builder: (context, notesSnapshot) {
            final notes = notesSnapshot.data ?? [];

            // ✅ Делегат pinned-сегмента [Дневник][Журнал] (создаётся в build —
            // лёгкий, shouldRebuild не даст лишних перестроений SliverPersistentHeader).
            final tabsDelegate = JournalTabsSegmentDelegate(
              selectedTab: _selectedTab,
              onChanged: (i) => setState(() => _selectedTab = i),
              firstLabel: 'Дневник',
              openTasksCount: _openTasksCount,
            );

            return Scaffold(
              appBar: AppBar(
                title: const Text('Активный объект', overflow: TextOverflow.ellipsis),
              ),
              body: ActiveObjectScreenBody(
                isLoading: false, // Stream управляет состоянием загрузки
                notes: notes,
                object: currentObject,
                // ✅ НОВОЕ (Журнал): табы
                selectedTab: _selectedTab,
                tabsDelegate: tabsDelegate,
                journalSliver: _journalSliver,
                onRefresh: () async {
                  // Stream обновляется автоматически, задержка только для UX индикатора
                  await Future.delayed(const Duration(milliseconds: 300));
                },
                onEmojiTap: () => changeEmoji(
                  context: context,
                  currentObject: currentObject,
                  onDataChanged: () {}, // Stream сделает обновление автоматически
                ),
                onNameTap: () => editObjectName(
                  context: context,
                  currentObject: currentObject,
                  onDataChanged: () {},
                ),
                onNoteTap: (note) => editNote(
                  context: context,
                  note: note,
                  onDataChanged: () {},
                ),
                // ✅ Свайп-удаление: непустой колбэк включает Dismissible
                // в ActiveObjectNotesListWidget. Само удаление делает
                // deleteNoteWithConfirm (внутри confirmDismiss Dismissible),
                // а StreamBuilder выше перестроит список автоматически
                // (запись уже удалена из БД).
                onNoteDeleted: (_) {
                  // no-op: обновление через StreamBuilder.
                },
              ),
              // ✅ ИЗМЕНЕНО (Журнал): FAB переключается по табу.
              // Дневник → extended «Записать мысль» (как раньше).
              // Журнал → обычный FAB «＋» — редактор новой заметки (спека B4).
              floatingActionButton: _selectedTab == 0
                  ? FloatingActionButton.extended(
                      onPressed: () => showAddNoteDialog(
                        context: context,
                        objectId: widget.object.id,
                        onDataChanged: () {},
                      ),
                      icon: const Icon(Icons.add),
                      label: const Text('Записать мысль'),
                    )
                  : FloatingActionButton(
                      onPressed: () => JournalSheetOrchestrator.openEditor(
                        context,
                        db: db,
                        objectId: widget.object.id,
                      ),
                      tooltip: 'Новая заметка',
                      child: const Icon(Icons.add),
                    ),
              // Нижняя кнопка «Завершить объект» — не меняется на табах (спека A).
              bottomNavigationBar: Padding(
                padding: const EdgeInsets.all(16.0),
                child: FilledButton.icon(
                  onPressed: () => startCompletionFlow(
                    context: context,
                    currentObject: currentObject,
                  ),
                  icon: const Icon(Icons.check_circle),
                  label: const Text('Завершить объект'),
                  style: FilledButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 16),
                  ),
                ),
              ),
            );
          },
        );
      },
    );
  }
}