// lib/widgets/category_grid_auto_scroll.dart
import 'dart:async';
import 'package:flutter/widgets.dart';

/// ✅ НОВОЕ (5c/7, drag-reorder категорий): хелпер auto-scroll при
/// перетаскивании плитки к верхнему/нижнему краю сетки.
///
/// Механика:
///  - При `updatePosition(globalPosition)` сравнивает `dy` пальца с
///    верхом/низом viewport (получает через [viewportKey]). Если палец в
///    пределах [edgeThreshold] (80 px) от края → задаёт направление
///    скролла (-1 вверх / +1 вниз).
///  - `Timer.periodic` (16 ms, ~60 fps) сдвигает `ScrollController.jumpTo`
///    на `stepPixels` (8 px) за тик → ~500 px/сек.
///  - При выходе из зоны — таймер стопается. При достижении границы
///    (`maxScrollExtent`/0) — `jumpTo` не вызывается (плавно).
///
/// Вызывается из `_CategoryGridWidgetState` (шаг 5d):
///  - `onDragUpdate` → `autoScroll.updatePosition(details.globalPosition)`;
///  - `onDragEnd` → `autoScroll.reset()`;
///  - `dispose` → `autoScroll.dispose()`.
///
/// [viewportKey] — `GlobalKey`, привязанный к виджету размером с viewport
/// сетки (в 5d — `SizedBox(key: _viewportKey, child: GridView.builder(...))`).
/// `RenderBox` этого виджета даёт `viewportTop`/`viewportBottom` в
/// глобальных координатах.
class CategoryGridAutoScroll {
  /// ScrollController сетки (тот же, что у `GridView`).
  final ScrollController scrollController;

  /// GlobalKey виджета-обёртки `GridView` (его RenderBox = viewport сетки).
  final GlobalKey viewportKey;

  /// Порог от края viewport, в пикселях (80 px — примерно высота
  /// стандартной плитки / 2.5 строки). Настраивается для тестов.
  final double edgeThreshold;

  /// Шаг скролла за тик, в пикселях (8 px × 60 fps ≈ 500 px/сек).
  final double stepPixels;

  /// Интервал таймера (16 ms ≈ 60 fps).
  final Duration tickDuration;

  Timer? _timer;
  double _direction = 0; // -1 = вверх, 1 = вниз, 0 = стоп

  CategoryGridAutoScroll({
    required this.scrollController,
    required this.viewportKey,
    this.edgeThreshold = 80,
    this.stepPixels = 8,
    this.tickDuration = const Duration(milliseconds: 16),
  });

  /// Обновить позицию пальца. Вызывать на `DragUpdateDetails` (из `onDragUpdate`).
  ///
  /// Если палец в верхней/нижней зоне — запускает (или перенастраивает)
  /// таймер скролла. Если вышел из зоны — останавливает.
  void updatePosition(Offset globalPosition) {
    if (!scrollController.hasClients) return;
    final renderObject = viewportKey.currentContext?.findRenderObject();
    if (renderObject is! RenderBox) return;
    final topLeft = renderObject.localToGlobal(Offset.zero);
    final viewportTop = topLeft.dy;
    final viewportBottom = topLeft.dy + renderObject.size.height;

    double newDirection = 0;
    if (globalPosition.dy < viewportTop + edgeThreshold) {
      newDirection = -1; // тянем вверх → скролл вверх
    } else if (globalPosition.dy > viewportBottom - edgeThreshold) {
      newDirection = 1; // тянем вниз → скролл вниз
    }

    if (newDirection == _direction) return;
    _direction = newDirection;
    if (newDirection == 0) {
      _stopTimer();
    } else {
      _ensureTimer();
    }
  }

  /// Создаёт `Timer.periodic`, если ещё не запущен.
  void _ensureTimer() {
    _timer ??= Timer.periodic(tickDuration, (_) {
      if (!scrollController.hasClients || _direction == 0) return;
      final position = scrollController.position;
      double next = position.pixels + _direction * stepPixels;
      if (next < 0) next = 0;
      if (next > position.maxScrollExtent) next = position.maxScrollExtent;
      if (next != position.pixels) {
        scrollController.jumpTo(next);
      }
    });
  }

  void _stopTimer() {
    _timer?.cancel();
    _timer = null;
  }

  /// Сброс: остановить таймер и сбросить направление.
  /// Вызывать на `onDragEnd`.
  void reset() {
    _stopTimer();
    _direction = 0;
  }

  /// Освободить ресурсы. Вызывать в `dispose`.
  void dispose() {
    reset();
  }
}