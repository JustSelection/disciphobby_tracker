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
/// Колбэк onTapObject(HobbyObject) — вызывается при тапе по карточке.
/// Внутри вызывающий покажет меню (buildDeferredObjectMenuContent) и
/// выполнит действие — как в _showDeferredObjectMenu старого слота.
///
/// Пока никем не импортируется; подключение — на шаге K
/// (deferred_slot_widget).
class DeferredObjectsList extends StatelessWidget {
  final List<HobbyObject> deferredObjects;
  final int completedCount;
  final void Function(HobbyObject object) onTapObject;

  const DeferredObjectsList({
    super.key,
    required this.deferredObjects,
    required this.completedCount,
    required this.onTapObject,
  });

  @override
  Widget build(BuildContext context) {
    // Порог разблокировки — та же логика, что в deferred_slot_widget.
    if (completedCount < kDeferredUnlockThreshold) {
      return DeferredLockedWidget(completedCount: completedCount);
    }

    if (deferredObjects.isEmpty) {
      // Пустое состояние в многозадачности: показываем заглушку без
      // кнопки «Отложить» (кнопка «Отложить» — на каждой карточке
      // активного объекта в старом слоте; здесь же просто пусто).
      // Внешний код (deferred_slot_widget) сам решит, показывать ли
      // DeferredEmptyUnlockedWidget, если нужно.
      return const SizedBox.shrink();
    }

    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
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
    );
  }
}