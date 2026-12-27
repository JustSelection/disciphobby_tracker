// lib/widgets/category_grid_widget.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../database/app_database.dart';
import '../main.dart';
import '../repositories/category_repository.dart';
import '../screens/category_screen.dart';
import 'category_actions_menu.dart';
import 'category_card_widget.dart';
import 'category_grid_auto_scroll.dart';
import 'category_grid_controller.dart';
import 'category_grid_reorder_item.dart';

/// Виджет сетки карточек категорий для дашборда.
///
/// ✅ ИЗМЕНЕНО (5d/7): StatelessWidget → StatefulWidget. Reorder-режим
/// (долгое нажатие → sheet → «Переместить» → wiggle + drag + drop).
/// Обычный режим — как раньше (Dismissible + CategoryCardWidget).
///
/// ✅ ИСПРАВЛЕНО (swap): в `_onDropped` — **swap** (обмен местами) вместо
/// shift (сдвиг). Раньше `removeAt` + `insert` сдвигал все промежуточные
/// плитки (выглядело как «по кругу»). Теперь A и B просто меняются местами.
///
/// ✅ ИСПРАВЛЕНО (race): флаг `_isDropping` — пропускаем drop, пока
/// предыдущий `updateCategoriesOrder` не завершён. Раньше при быстрых
/// drop'ах два `updateCategoriesOrder` перезаписывали друг друга
/// (работали на одном `widget.categories` — stream не успевал эмитнуть).
class CategoryGridWidget extends StatefulWidget {
  final List<Category> categories;
  final VoidCallback onRefresh;
  final CategoryGridController? controller;
  final ValueChanged<bool>? onReorderModeChanged;

  const CategoryGridWidget({
    super.key,
    required this.categories,
    required this.onRefresh,
    this.controller,
    this.onReorderModeChanged,
  });

  @override
  State<CategoryGridWidget> createState() => _CategoryGridWidgetState();
}

class _CategoryGridWidgetState extends State<CategoryGridWidget> {
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _viewportKey = GlobalKey();
  late final CategoryGridAutoScroll _autoScroll;
  bool _reorderMode = false;
  // ✅ НОВОЕ (fix-race): защита от параллельных drop'ов.
  bool _isDropping = false;

  @override
  void initState() {
    super.initState();
    _autoScroll = CategoryGridAutoScroll(
      scrollController: _scrollController,
      viewportKey: _viewportKey,
    );
    widget.controller?.attach(_exitReorderMode);
  }

  @override
  void didUpdateWidget(covariant CategoryGridWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller?.detach();
      widget.controller?.attach(_exitReorderMode);
    }
  }

  @override
  void dispose() {
    widget.controller?.detach();
    _autoScroll.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _enterReorderMode() {
    if (_reorderMode) return;
    setState(() => _reorderMode = true);
    widget.onReorderModeChanged?.call(true);
  }

  void _exitReorderMode() {
    if (!_reorderMode) return;
    _autoScroll.reset();
    setState(() => _reorderMode = false);
    widget.onReorderModeChanged?.call(false);
  }

  void _onDragUpdate(DragUpdateDetails details) {
    _autoScroll.updatePosition(details.globalPosition);
  }

  void _onDragEnd() {
    _autoScroll.reset();
  }

  /// ✅ ИСПРАВЛЕНО (swap + race): обмен местами + защита от параллельных drop'ов.
  ///
  /// Было: `removeAt` + `insert` (shift — все промежуточные сдвигались,
  /// выглядело как «по кругу»). Стало: **swap** — dragged и target
  /// меняются местами, промежуточные на месте.
  ///
  /// Было: race — два drop'а подряд работали на одном `widget.categories`
  /// (stream не успевал эмитнуть) → перезапись. Стало: `_isDropping`
  /// блокирует новый drop, пока предыдущий `updateCategoriesOrder` не
  /// завершён (`try/finally` — сброс всегда).
  Future<void> _onDropped(Category dragged, int targetId) async {
    if (_isDropping) return;
    final list = List<Category>.from(widget.categories);
    final fromIdx = list.indexWhere((c) => c.id == dragged.id);
    final toIdx = list.indexWhere((c) => c.id == targetId);
    if (fromIdx == -1 || toIdx == -1 || fromIdx == toIdx) return;

    _isDropping = true;
    try {
      // ✅ SWAP: dragged ↔ target (обмен местами). Промежуточные на месте.
      final temp = list[fromIdx];
      list[fromIdx] = list[toIdx];
      list[toIdx] = temp;
      await CategoryRepository(db).updateCategoriesOrder(
        list.map((c) => c.id).toList(),
      );
    } finally {
      _isDropping = false;
    }
  }

  void _openCategory(Category category) {
    HapticFeedback.lightImpact();
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => CategoryScreen(category: category),
      ),
    );
  }

  void _openActionsSheet(Category category) {
    showCategoryActionsSheet(
      context: context,
      category: category,
      onRefresh: widget.onRefresh,
      canReorder: widget.categories.length >= 2,
      onStartReorder: _enterReorderMode,
    );
  }

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: SizedBox(
        key: _viewportKey,
        child: GridView.builder(
          controller: _scrollController,
          itemCount: widget.categories.length,
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 2,
            crossAxisSpacing: 12,
            mainAxisSpacing: 12,
            childAspectRatio: 0.8,
          ),
          itemBuilder: (context, index) {
            final category = widget.categories[index];
            if (_reorderMode) {
              return CategoryGridReorderItem(
                key: ValueKey('reorder_${category.id}'),
                category: category,
                onDragUpdate: _onDragUpdate,
                onDragEnd: _onDragEnd,
                onDropped: _onDropped,
              );
            }
            return Dismissible(
              key: ValueKey(category.id),
              direction: DismissDirection.endToStart,
              background: Container(
                alignment: Alignment.centerRight,
                padding: const EdgeInsets.only(right: 20),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(16),
                ),
                child: const Icon(Icons.delete, color: Colors.white),
              ),
              confirmDismiss: (_) async => false,
              onDismissed: (_) => _openActionsSheet(category),
              child: CategoryCardWidget(
                category: category,
                onTap: () => _openCategory(category),
                onLongPress: () => _openActionsSheet(category),
              ),
            );
          },
        ),
      ),
    );
  }
}