// lib/multitasking/widgets/deferred_objects_list.dart
import 'package:flutter/material.dart';
import '../../database/app_database.dart';
import '../../widgets/deferred_filled_widget.dart';
import '../../widgets/deferred_locked_widget.dart';

/// Вертикальный список отложенных объектов (режим многозадачности).
///
/// Переиспользует DeferredFilledWidget без изменений: каждый элемент —
/// та же карточка с меню «Сделать активным», что и в одиночном слоте.
///
/// Порог разблокировки (kDeferredUnlockThreshold) сохраняется: пока
/// completedCount < порог — показываем DeferredLockedWidget.
///
/// onTapObject(HobbyObject) — вызывается при тапе по карточке.
///
/// onDeferActive (опциональный) — кнопка «Отложить активный» внизу списка.
/// Если null — кнопки нет. Показывается и при непустом списке отложенных
/// (L.2b-2: закрывает невозможность отложить второй объект).
class DeferredObjectsList extends StatelessWidget {
  final List<HobbyObject> deferredObjects;
  final int completedCount;
  final void Function(HobbyObject object) onTapObject;
  final VoidCallback? onDeferActive;

  const DeferredObjectsList({
    super.key,
    required this.deferredObjects,
    required this.completedCount,
    required this.onTapObject,
    this.onDeferActive,
  });

  @override
  Widget build(BuildContext context) {
    // Порог разблокировки — та же логика, что в deferred_slot_widget.
    if (completedCount < kDeferredUnlockThreshold) {
      return DeferredLockedWidget(completedCount: completedCount);
    }

    final theme = Theme.of(context);
    final hasObjects = deferredObjects.isNotEmpty;

    // Пустой список и нет кнопки — ничего (внешний код сам решит, что показать).
    if (!hasObjects && onDeferActive == null) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (hasObjects) ...[
          Padding(
            padding: const EdgeInsets.only(bottom: 8, left: 4),
            child: Text(
              'Отложенные (${deferredObjects.length})',
              style: theme.textTheme.titleSmall?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
          ),
          ...deferredObjects.map(
            (obj) => Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: DeferredFilledWidget(
                key: ValueKey('deferred_${obj.id}'),
                deferredObject: obj,
                onTap: () => onTapObject(obj),
              ),
            ),
          ),
        ],
        if (onDeferActive != null) ...[
          const SizedBox(height: 4),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: onDeferActive,
              icon: const Icon(Icons.pause_circle_outline),
              label: const Text('Отложить активный'),
            ),
          ),
        ],
      ],
    );
  }
}