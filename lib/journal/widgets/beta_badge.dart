// lib/journal/widgets/beta_badge.dart
import 'package:flutter/material.dart';

/// ✅ НОВОЕ: компактный бейдж «BETA» для обозначения тестируемого
/// функционала (Журнал). По требованию: пользователь должен видеть,
/// что фича ещё в тестировании.
///
/// Куда встраивается:
/// - рядом с лейблом таба «Журнал» (object_tabs_host, шаг 22);
/// - в заголовок шита/рейла — где понадобится.
///
/// Особенности:
/// - Янтарный акцент, различим в light/dark теме.
/// - Минимальный размер — помещается в сегмент-контрол (высота ~14pt).
/// - Semantics label «Бета-версия» — для скринридеров (спека, доступность).
///
/// Не управляет видимостью по фичефлагу — это решение стороны-потребителя
/// (например, `if (showBeta) BetaBadge()`). Так проще убрать плашку,
/// когда фича станет стабильной.
class BetaBadge extends StatelessWidget {
  /// Размер шрифта. По умолчанию 9 — компактно для таба.
  final double fontSize;

  /// Внутренние отступы. По умолчанию плотные — 5×1.
  final EdgeInsetsGeometry padding;

  const BetaBadge({
    super.key,
    this.fontSize = 9,
    this.padding = const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    // ✅ Янтарный: заметно, но не кричит. В тёмной теме — чуть светлее,
    // чтобы контраст с подложкой был достаточным.
    final Color accent = theme.brightness == Brightness.dark
        ? const Color(0xFFFFD54F)
        : const Color(0xFFEF6C00);

    return Semantics(
      label: 'Бета-версия',
      child: Container(
        padding: padding,
        decoration: BoxDecoration(
          // ✅ withOpacity → withValues(alpha: …): withOpacity deprecated
          // во Flutter 3.27+. Значения альфы те же (0.14 / 0.55).
          color: accent.withValues(alpha: 0.14),
          borderRadius: BorderRadius.circular(4),
          border: Border.all(
            color: accent.withValues(alpha: 0.55),
            width: 0.8,
          ),
        ),
        child: Text(
          'BETA',
          style: TextStyle(
            fontSize: fontSize,
            fontWeight: FontWeight.w700,
            color: accent,
            letterSpacing: 0.5,
            height: 1.2,
          ),
        ),
      ),
    );
  }
}