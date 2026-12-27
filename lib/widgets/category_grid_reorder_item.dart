// lib/widgets/category_grid_reorder_item.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../database/app_database.dart';
import 'category_card_widget.dart';

/// ✅ НОВОЕ (5b/7, drag-reorder категорий): одна ячейка reorder-режима.
///
/// Содержит:
///  - `Draggable<Category>` (касание = drag, без long press);
///  - `DragTarget<Category>` (drop + подсветка при наведении);
///  - wiggle-анимацию (лёгкая ротация ±1.7°, 350ms, repeat(reverse: true));
///  - `feedback` (приподнятая копия, elevation 12) + `childWhenDragging`
///    (placeholder opacity 0.3).
///
/// Колбэки наружу (обрабатываются в `_CategoryGridWidgetState` — шаг 5d):
///  - [onDragStarted] — начало drag (сброс/установка draggedId);
///  - [onDragUpdate] — позиция пальца (для auto-scroll у краёв);
///  - [onDragEnd] — конец drag (сброс auto-scroll, draggedId);
///  - [onDropped] — drop на эту ячейку: `dragged` (перетаскиваемая) и
///    `targetId` (id этой ячейки) → перестановка в списке.
///
/// `onWillAcceptWithDetails` отклоняет drop на себя (id совпадает) —
/// плитка не подсвечивается и не принимает свою же копию.
class CategoryGridReorderItem extends StatelessWidget {
  final Category category;
  final VoidCallback? onDragStarted;
  final ValueChanged<DragUpdateDetails>? onDragUpdate;
  final VoidCallback? onDragEnd;
  final void Function(Category dragged, int targetId)? onDropped;

  const CategoryGridReorderItem({
    super.key,
    required this.category,
    this.onDragStarted,
    this.onDragUpdate,
    this.onDragEnd,
    this.onDropped,
  });

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final w = constraints.maxWidth;
        final h = constraints.maxHeight;
        return DragTarget<Category>(
          // Не принимаем «себя» — drop на собственную ячейку = no-op.
          onWillAcceptWithDetails: (details) =>
              details.data.id != category.id,
          onAcceptWithDetails: (details) {
            onDropped?.call(details.data, category.id);
          },
          builder: (context, candidate, rejected) {
            final isHovered = candidate.isNotEmpty;
            return Draggable<Category>(
              data: category,
              // При подъёме — карточка «парит» поверх (elevation 12).
              // Размер — как у ячейки (w×h), чтобы не «схлопывалась».
              feedback: Material(
                elevation: 12,
                borderRadius: BorderRadius.circular(16),
                child: SizedBox(width: w, height: h, child: _card()),
              ),
              // Плейсхолдер на месте исходной ячейки, пока тащат.
              childWhenDragging: Opacity(opacity: 0.3, child: _card()),
              onDragStarted: () {
                HapticFeedback.mediumImpact();
                onDragStarted?.call();
              },
              onDragUpdate: onDragUpdate,
              onDragEnd: (_) => onDragEnd?.call(),
              onDraggableCanceled: (_, _) => onDragEnd?.call(),              child: _WiggleBox(isHovered: isHovered, child: _card()),
            );
          },
        );
      },
    );
  }

  /// Карточка категории. onTap/onLongPress — no-op: в reorder-режиме
  /// тап не открывает экран, long-press не открывает sheet.
  Widget _card() {
    return CategoryCardWidget(
      category: category,
      onTap: () {},
      onLongPress: () {},
    );
  }
}

/// ✅ НОВОЕ (5b/7): wiggle-анимация + подсветка цели.
///
/// Wiggle: `AnimationController` (350ms, repeat(reverse: true)),
/// `Transform.rotate` ±1.7° (0.03 рад). Плавная — «плитки дрожат».
///
/// Подсветка: `Border.all(primary, 3)` при `isHovered == true`
/// (палец с перетаскиваемой плиткой наведён на эту ячейку). Плавно
/// (AnimatedContainer, 120ms).
class _WiggleBox extends StatefulWidget {
  final Widget child;
  final bool isHovered;

  const _WiggleBox({required this.child, required this.isHovered});

  @override
  State<_WiggleBox> createState() => _WiggleBoxState();
}

class _WiggleBoxState extends State<_WiggleBox>
    with SingleTickerProviderStateMixin {
  late final AnimationController _ctrl;

  @override
  void initState() {
    super.initState();
    _ctrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 350),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AnimatedBuilder(
      animation: _ctrl,
      builder: (context, child) {
        // _ctrl.value ∈ [0, 1] (repeat(reverse)) → -1..1 → -0.03..0.03 рад → ±1.7°
        final angle = (_ctrl.value * 2 - 1) * 0.03;
        return Transform.rotate(angle: angle, child: child);
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 120),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(16),
          border: widget.isHovered
              ? Border.all(color: theme.colorScheme.primary, width: 3)
              : null,
        ),
        child: widget.child,
      ),
    );
  }
}