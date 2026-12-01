// lib/analytics/utils/analytics_snack.dart
import 'package:flutter/material.dart';

///通用 хелпер показа snackbar в модуле аналитики.
///
/// ✅ Инкапсулирует повторяющийся паттерн:
///   `clearSnackBars()` + `showSnackBar(floating)` + длительность по
///   умолчанию.
///
/// Используется:
///  - `achievements/widgets/achievement_card.dart` (тап по вехе);
///  - `challenges/widgets/challenge_card.dart` (тап по челленджу);
///  - в будущем — любые другие snackbar внутри `lib/analytics/`.
///
/// 📐 Заложено на расширение: поменять длительность / стиль / положение
/// **в одном месте** — все вызовы подхватят. При необходимости добавить
/// варианты `showAnalyticsSnackAction` (с action-кнопкой) и т.п.
///
/// ⚠️ Не заменяет стандартный `ScaffoldMessenger` — это тонкая обёртка
/// над ним. Возвращает `ScaffoldFeatureController`, чтобы при желании
/// можно было закрыть snackbar раньше (например, при dispose).
ScaffoldFeatureController<SnackBar, SnackBarClosedReason> showAnalyticsSnack(
  BuildContext context,
  String message, {
  Duration duration = const Duration(seconds: 2),
}) {
  final messenger = ScaffoldMessenger.of(context);
  messenger.clearSnackBars();
  return messenger.showSnackBar(
    SnackBar(
      content: Text(message),
      behavior: SnackBarBehavior.floating,
      duration: duration,
    ),
  );
}