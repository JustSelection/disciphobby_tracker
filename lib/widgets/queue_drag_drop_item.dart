// lib/widgets/queue_drag_drop_item.dart
import 'package:flutter/material.dart';

/// Обёртка для drag-and-drop перемещения карточки очереди на ±1 позицию.
///
/// Drag запускается только с drag-handle (две полоски). Вся карточка
/// остаётся внутри [DragTarget] и принимает дроп.
///
/// Якорь драга считается относительно всей карточки (через Builder-контекст),
/// а не относительно маленькой иконки-хендла. Иначе feedback (полная карточка)
/// позиционировался бы верхним левым углом под палец и уезжал бы за экран.
class QueueDragDropItem extends StatelessWidget {
  final int index;
  final void Function(int sourceIndex) onMoveUp;
  final void Function(int sourceIndex) onMoveDown;
  final Widget feedback;
  final Widget Function(Widget dragHandle) cardBuilder;

  const QueueDragDropItem({
    super.key,
    required this.index,
    required this.onMoveUp,
    required this.onMoveDown,
    required this.feedback,
    required this.cardBuilder,
  });

  bool _isAdjacent(int source) => (source - index).abs() == 1;

  void _handleDrop(int source) {
    if (!_isAdjacent(source)) return;
    if (source > index) {
      onMoveUp(source);
    } else {
      onMoveDown(source);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return DragTarget<int>(
      onWillAcceptWithDetails: (d) => d.data != index && _isAdjacent(d.data),
      onAcceptWithDetails: (d) => _handleDrop(d.data),
      builder: (context, candidate, rejected) {
        final isTargeted = candidate.isNotEmpty;
        return AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          decoration: isTargeted
              ? BoxDecoration(
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(
                    color: theme.colorScheme.primary,
                    width: 2,
                  ),
                )
              : null,
          child: Builder(
            builder: (cardContext) {
              // Якорь = позиция пальца относительно левого-верхнего угла
              // всей карточки. feedback встаёт ровно на место оригинала.
              Offset cardAnchor(
                Draggable<Object> draggable,
                BuildContext _,
                Offset position,
              ) {
                final box =
                    cardContext.findRenderObject() as RenderBox?;
                if (box == null) return Offset.zero;
                return position - box.localToGlobal(Offset.zero);
              }

              return cardBuilder(
                Draggable<int>(
                  data: index,
                  dragAnchorStrategy: cardAnchor,
                  feedback: Material(
                    color: Colors.transparent,
                    elevation: 6,
                    borderRadius: BorderRadius.circular(12),
                    child: ConstrainedBox(
                      constraints: BoxConstraints(
                        maxWidth:
                            MediaQuery.of(context).size.width - 32,
                      ),
                      child: feedback,
                    ),
                  ),
                  childWhenDragging: Opacity(
                    opacity: 0.3,
                    child: Icon(
                      Icons.drag_handle,
                      color: theme.colorScheme.outline,
                      size: 20,
                    ),
                  ),
                  child: MouseRegion(
                    cursor: SystemMouseCursors.grab,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 4,
                        vertical: 4,
                      ),
                      child: Icon(
                        Icons.drag_handle,
                        color: theme.colorScheme.outline,
                        size: 20,
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }
}