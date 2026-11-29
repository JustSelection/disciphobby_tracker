// lib/multitasking/widgets/active_objects_carousel.dart
import 'package:flutter/material.dart';
import '../../database/app_database.dart';
import '../../widgets/active_object_filled_block.dart';
import 'carousel_indicators.dart';

/// Горизонтальная карусель активных объектов (режим многозадачности).
///
/// Использует существующий ActiveObjectFilledBlock без изменений.
///
/// PageView с children (не .builder) — все блоки созданы сразу,
/// у каждого работает свой таймер.
///
/// ✅ Индикаторы вынесены в CarouselIndicators: при большом N (> 10)
/// показывается компактный вид «N / M» вместо точек, которые урезались
/// справа.
class ActiveObjectsCarousel extends StatefulWidget {
  final List<HobbyObject> activeObjects;
  final void Function(HobbyObject object) onTapObject;
  final void Function(HobbyObject object) onFinishObject;

  /// Колбэк «+ Добавить активный» (из очереди).
  /// Если null — кнопка не отображается.
  final VoidCallback? onAddActive;

  /// Доля ширины экрана на одну страницу. 0.88 — видны края соседних
  /// блоков, пользователь сам понимает, что можно свайпать.
  final double viewportFraction;

  const ActiveObjectsCarousel({
    super.key,
    required this.activeObjects,
    required this.onTapObject,
    required this.onFinishObject,
    this.onAddActive,
    this.viewportFraction = 0.88,
  });

  @override
  State<ActiveObjectsCarousel> createState() => _ActiveObjectsCarouselState();
}

class _ActiveObjectsCarouselState extends State<ActiveObjectsCarousel> {
  late final PageController _controller;
  int _currentIndex = 0;

  @override
  void initState() {
    super.initState();
    _controller = PageController(viewportFraction: widget.viewportFraction);
  }

  @override
  void didUpdateWidget(ActiveObjectsCarousel oldWidget) {
    super.didUpdateWidget(oldWidget);
    // Если список сократился (объект завершили/убрали) — не даём
    // контроллеру уйти за пределы. Просто пересоздавать не будем,
    // но подрежем индекс.
    if (_currentIndex >= widget.activeObjects.length) {
      _currentIndex = widget.activeObjects.isEmpty
          ? 0
          : widget.activeObjects.length - 1;
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.activeObjects.isEmpty) {
      // Внешний код должен обрабатывать пустое состояние (empty block).
      // Здесь на всякий случай — пустая заглушка.
      return const SizedBox.shrink();
    }

    final count = widget.activeObjects.length;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 260,
          // ✅ PageView с children, а не .builder: все блоки созданы сразу,
          // у каждого работает Timer.periodic (свой таймер).
          child: PageView(
            controller: _controller,
            onPageChanged: (i) => setState(() => _currentIndex = i),
            children: List.generate(count, (index) {
              final obj = widget.activeObjects[index];
              return Padding(
                padding: EdgeInsets.only(
                  left: index == 0 ? 0 : 6,
                  right: index == count - 1 ? 0 : 6,
                ),
                child: ActiveObjectFilledBlock(
                  key: ValueKey(
                    'carousel_active_${obj.id}_'
                    '${obj.startDate?.millisecondsSinceEpoch}',
                  ),
                  activeObject: obj,
                  onTapObject: () => widget.onTapObject(obj),
                  onFinishObject: () => widget.onFinishObject(obj),
                ),
              );
            }),
          ),
        ),
        // ✅ Индикаторы: при N <= 10 — точки, при N > 10 — «N / M».
        if (count > 1) ...[
          const SizedBox(height: 12),
          CarouselIndicators(
            count: count,
            currentIndex: _currentIndex,
          ),
        ],
        if (widget.onAddActive != null) ...[
          const SizedBox(height: 12),
          SizedBox(
            width: double.infinity,
            child: OutlinedButton.icon(
              onPressed: () {
                // Haptic делает вызывающий (active_object_block).
                widget.onAddActive!();
              },
              icon: const Icon(Icons.add),
              label: const Text('Добавить активный объект'),
            ),
          ),
        ],
      ],
    );
  }
}