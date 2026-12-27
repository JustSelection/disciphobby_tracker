// lib/widgets/category_grid_controller.dart
import 'package:flutter/foundation.dart';

/// ✅ НОВОЕ (5a/7, drag-reorder категорий): контроллер для внешнего
/// управления сеткой категорий.
///
/// Аналог `TextEditingController` / `ScrollController` — стандартный
/// паттерн Flutter. Позволяет `DashboardScreen` (шаг 5e) попросить
/// grid выйти из reorder-режима — например, при тапе «Готово» в `AppBar`.
///
/// Использование:
/// ```dart
/// final controller = CategoryGridController();
/// CategoryGridWidget(controller: controller, ...);
/// // где-то в AppBar:
/// controller.exitReorderMode();
/// ```
///
/// ⚠️ Один контроллер — на один grid. Переиспользование между разными
/// grid'ами не поддерживается: `attach`/`detach` вызываются автоматически
/// в `initState`/`dispose` state'а grid (шаг 5d). Если контроллер передан,
/// но grid ещё не смонтирован — `exitReorderMode()` — no-op.
class CategoryGridController {
  /// Внутренний колбэк, привязанный к state'у grid (шаг 5d).
  /// Null — контроллер не привязан (grid не смонтирован / уже disposed).
  VoidCallback? _onExitRequest;

  /// Внутренний attach — вызывается из `_CategoryGridWidgetState.initState`.
  /// Не вызывать вручную (публичный, но помечен «внутренний» — как
  /// `ScrollController.attach` в `Scrollable`).
  void attach(VoidCallback onExitRequest) {
    _onExitRequest = onExitRequest;
  }

  /// Внутренний detach — вызывается из `_CategoryGridWidgetState.dispose`.
  /// Не вызывать вручную.
  void detach() {
    _onExitRequest = null;
  }

  /// ✅ Попросить grid выйти из reorder-режима.
  ///
  /// No-op, если:
  ///  - grid не привязан (`_onExitRequest == null` — не смонтирован или
  ///    уже disposed);
  ///  - grid сейчас не в reorder-режиме (state сам проверит и ничего не
  ///    сделает — см. шаг 5d).
  ///
  /// Вызывается из `DashboardScreen` при тапе «Готово» в `AppBar` (шаг 5e).
  void exitReorderMode() {
    _onExitRequest?.call();
  }
}