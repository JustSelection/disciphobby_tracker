// lib/widgets/category_body_sliver.dart
import 'package:flutter/material.dart';
import '../database/app_database.dart';
import 'active_object_block.dart';
import 'deferred_slot_widget.dart';
import 'queue_list_widget.dart';
import 'completed_preview_widget.dart';

/// Тело экрана категории (SliverList с блоками).
///
/// Вынесено из category_screen.dart (рефакторинг: лимит 180 строк).
/// Байт-в-байт содержит прежние блоки:
///   - ActiveObjectBlock(activeObjects, categoryId, onObjectChanged);
///   - DeferredSlotWidget(deferredObjects, activeObjects, completedCount,
///     categoryId, onObjectChanged);
///   - QueueListWidget(queuedObjects, categoryId, onObjectChanged, onAddObject);
///   - CompletedPreviewWidget(completedObjects, categoryId, categoryName).
///
/// Спейсеры (SizedBox) и отступы — как в оригинале.
class CategoryBodySliver extends StatelessWidget {
  final Category category;
  final List<HobbyObject> active;
  final List<HobbyObject> queued;
  final List<HobbyObject> deferred;
  final List<HobbyObject> completed;
  final VoidCallback onAddObject;

  const CategoryBodySliver({
    super.key,
    required this.category,
    required this.active,
    required this.queued,
    required this.deferred,
    required this.completed,
    required this.onAddObject,
  });

  @override
  Widget build(BuildContext context) {
    return SliverPadding(
      padding: const EdgeInsets.all(16),
      sliver: SliverList(
        delegate: SliverChildListDelegate([
          ActiveObjectBlock(
            activeObjects: active,
            categoryId: category.id,
            onObjectChanged: () {},
          ),
          const SizedBox(height: 16),
          DeferredSlotWidget(
            deferredObjects: deferred,
            activeObjects: active,
            completedCount: completed.length,
            categoryId: category.id,
            onObjectChanged: () {},
          ),
          const SizedBox(height: 16),
          QueueListWidget(
            queuedObjects: queued,
            categoryId: category.id,
            onObjectChanged: () {},
            onAddObject: onAddObject,
          ),
          const SizedBox(height: 16),
          CompletedPreviewWidget(
            completedObjects: completed,
            categoryId: category.id,
            categoryName: category.name,
          ),
          const SizedBox(height: 32),
        ]),
      ),
    );
  }
}