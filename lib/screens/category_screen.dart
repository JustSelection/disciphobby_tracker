// lib/screens/category_screen.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../database/app_database.dart';
import '../multitasking/services/multitasking_service.dart';
import '../repositories/hobby_object_repository.dart';
import '../services/export_service.dart';
import '../widgets/add_object_dialog.dart';
import '../widgets/category_app_bar.dart';
import '../widgets/category_body_sliver.dart';
import '../widgets/edit_category_dialog.dart';
// ✅ НОВОЕ (5/5): диалог опций экспорта (чекбоксы «Мысли»/«Журнал» + копировать/поделиться).
import '../widgets/export_options_dialog.dart';
import '../main.dart';

/// Экран категории — центр управления хобби (Сцена 3).
///
/// Рефакторинг: AppBar и тело (SliverList) вынесены в отдельные модули:
///   - category_app_bar.dart (CategoryAppBar);
///   - category_body_sliver.dart (CategoryBodySliver).
class CategoryScreen extends StatefulWidget {
  final Category category;
  const CategoryScreen({super.key, required this.category});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  late final HobbyObjectRepository _objectRepo;

  @override
  void initState() {
    super.initState();
    _objectRepo = HobbyObjectRepository(db);
  }

  Future<void> _showAddObjectDialog() async {
    HapticFeedback.selectionClick();
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => AddObjectDialog(categoryId: widget.category.id),
    );
  }

  Future<void> _editCategory() async {
    HapticFeedback.selectionClick();
    final success = await showDialog<bool>(
      context: context,
      builder: (_) => EditCategoryDialog(category: widget.category),
    );
    if (success == true && mounted) {
      HapticFeedback.mediumImpact();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Категория успешно обновлена'), duration: Duration(seconds: 1)),
      );
    }
  }

  /// ✅ ИЗМЕНЕНО (5/5): сначала диалог опций экспорта (чекбоксы
  /// «Мысли из дневника» / «Журнал» + выбор «Копировать» или «Поделиться»).
  /// При отмене (тап по фону / «Отмена») — ничего не происходит.
  /// При «Поделиться» — `ExportService.exportCategory` (файл + Share).
  /// При «Копировать» — `copyCategoryReportToClipboard` + snackbar.
  /// При дефолтных чекбоксах (выкл) — отчёт **байт-в-байт** как раньше.
  Future<void> _exportCategory(List<HobbyObject> allObjects) async {
    HapticFeedback.mediumImpact();

    // ✅ НОВОЕ (5/5): диалог опций. null — отмена.
    final result = await showExportOptionsDialog(context);
    if (result == null || !mounted) return;

    try {
      if (result.action == ExportAction.copy) {
        // ✅ Копировать в буфер (без файла и без Share).
        await ExportService.copyCategoryReportToClipboard(
          widget.category,
          allObjects,
          db: db,
          includeNotes: result.includeNotes,
          includeJournal: result.includeJournal,
        );
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Отчёт скопирован в буфер обмена')),
          );
        }
      } else {
        // ✅ Поделиться файлом (как раньше + флаги).
        await ExportService.exportCategory(
          widget.category,
          allObjects,
          db: db,
          includeNotes: result.includeNotes,
          includeJournal: result.includeJournal,
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Ошибка при экспорте'), backgroundColor: Colors.red),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<List<HobbyObject>>(
      stream: _objectRepo.watchObjectsByCategory(widget.category.id),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(body: Center(child: CircularProgressIndicator()));
        }
        if (snapshot.hasError) {
          return Scaffold(body: Center(child: Text('Ошибка загрузки: ${snapshot.error}')));
        }

        final allObjects = snapshot.data ?? [];

        // Вспомогательная функция для фильтрации и сортировки.
        // queued — FIFO: старые сверху, новые в конце.
        // Остальные статусы — DESC: новые сверху (как раньше).
        List<HobbyObject> getByStatus(HobbyObjectStatus status) {
          final list = allObjects.where((o) => o.status == status).toList();
          if (status == HobbyObjectStatus.completed) {
            list.sort((a, b) =>
                (b.endDate ?? DateTime(0)).compareTo(a.endDate ?? DateTime(0)));
          } else if (status == HobbyObjectStatus.queued) {
            list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
          } else {
            list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
          }
          return list;
        }

        final active = getByStatus(HobbyObjectStatus.active);
        final queued = getByStatus(HobbyObjectStatus.queued);
        final deferred = getByStatus(HobbyObjectStatus.deferred);
        final completed = getByStatus(HobbyObjectStatus.completed);

        // ✅ Оборачиваем в ValueListenableBuilder, чтобы переключение режима
        // «Многозадачность» сразу перестраивало экран (без перезапуска).
        return ValueListenableBuilder<bool>(
          valueListenable: MultitaskingService.enabled,
          builder: (context, isMultitasking, _) {
            return Scaffold(
              appBar: CategoryAppBar(
                category: widget.category,
                onEdit: _editCategory,
                onExport: () => _exportCategory(allObjects),
              ),
              body: RefreshIndicator(
                onRefresh: () async {
                  await Future.delayed(const Duration(milliseconds: 300));
                },
                child: CustomScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  slivers: [
                    CategoryBodySliver(
                      category: widget.category,
                      active: active,
                      queued: queued,
                      deferred: deferred,
                      completed: completed,
                      onAddObject: _showAddObjectDialog,
                    ),
                  ],
                ),
              ),
              floatingActionButton: FloatingActionButton.extended(
                heroTag: 'add_object_fab_${widget.category.id}',
                onPressed: _showAddObjectDialog,
                icon: const Icon(Icons.add),
                label: const Text('В очередь'),
              ),
            );
          },
        );
      },
    );
  }
}