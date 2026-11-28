// lib/multitasking/integration/active_block_adapter.dart
import 'package:flutter/material.dart';
import '../../database/app_database.dart';
import '../../widgets/active_object_empty_block.dart';
import '../../widgets/active_object_filled_block.dart';
import '../services/multitasking_service.dart';
import '../widgets/active_objects_carousel.dart';

/// Адаптер между старым UI активного блока и режимом многозадачности.
///
/// Единая точка решения «карусель или одиночный блок»:
///   - MultitaskingService.isEnabled == false → старый одиночный блок
///     (activeObjects.first, как в active_object_block сейчас);
///   - MultitaskingService.isEnabled == true  → карусель (N активных).
///
/// Подписывается на MultitaskingService.enabled через ValueListenableBuilder,
/// поэтому при переключении режима UI реагирует сразу, без перезапуска.
///
/// Колбэки:
///   - onTapObject(HobbyObject)     — тап по активному (открыть экран);
///   - onFinishObject(HobbyObject)  — «Завершить объект»;
///   - onChooseFromQueue()          — «Выбрать из очереди» (пустое состояние);
///   - onAddActive()                — «+ Добавить активный» под каруселью.
///                                    Опциональный: если null — кнопки нет.
///
/// Старый active_object_block.dart вызывает этот адаптер вместо прямой
/// отрисовки ActiveObjectEmptyBlock/ActiveObjectFilledBlock.
class ActiveBlockAdapter extends StatelessWidget {
  final List<HobbyObject> activeObjects;
  final void Function(HobbyObject object) onTapObject;
  final void Function(HobbyObject object) onFinishObject;
  final VoidCallback onChooseFromQueue;
  final VoidCallback? onAddActive;

  const ActiveBlockAdapter({
    super.key,
    required this.activeObjects,
    required this.onTapObject,
    required this.onFinishObject,
    required this.onChooseFromQueue,
    this.onAddActive,
  });

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<bool>(
      valueListenable: MultitaskingService.enabled,
      builder: (context, isMultitasking, _) {
        // Пустое состояние одинаково в обоих режимах — «Нет активного объекта»
        // с кнопкой «Выбрать из очереди».
        if (activeObjects.isEmpty) {
          return ActiveObjectEmptyBlock(onChooseFromQueue: onChooseFromQueue);
        }

        // Многозадачность: горизонтальная карусель.
        if (isMultitasking) {
          return ActiveObjectsCarousel(
            activeObjects: activeObjects,
            onTapObject: onTapObject,
            onFinishObject: onFinishObject,
            onAddActive: onAddActive,
          );
        }

        // Старый режим: одиночный блок (activeObjects.first).
        // Ключ — как в текущем active_object_block.dart, чтобы Flutter
        // пересоздавал виджет при смене startDate (сброс таймера).
        final activeObject = activeObjects.first;
        return ActiveObjectFilledBlock(
          key: ValueKey(
            'active_${activeObject.id}_'
            '${activeObject.startDate?.millisecondsSinceEpoch}',
          ),
          activeObject: activeObject,
          onTapObject: () => onTapObject(activeObject),
          onFinishObject: () => onFinishObject(activeObject),
        );
      },
    );
  }
}