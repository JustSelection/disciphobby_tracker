// lib/journal/widgets/journal_tabs_segment.dart
import 'package:flutter/material.dart';
import 'beta_badge.dart';

/// ✅ НОВОЕ: сегмент-контрол [Дневник/Итоги][Журнал] (спека разд. 2, A).
///
/// Stateless — состояние `selectedTab` живёт в родителе (24: active_object
/// или summary), потому что родитель также переключает FAB и решает,
/// какие slivers рендерить.
///
/// «Журнал» — с `BetaBadge` (по умолчанию) и опциональным бейджем числа
/// открытых задач (`openTasksCount`). Если `openTasksCount == 0` или null —
/// бейджа нет (не показываем «0»).
///
/// ✅ ИЗМЕНЕНО (4/7): `showBeta` теперь по умолчанию `false` — beta-бейдж
/// с таба «Журнал» снят (остаётся только на пункте настроек
/// «Журнал → Дополнительные инструменты»). Вызовы в
/// `active_object_screen.dart` и `summary_screen.dart` не передают
/// `showBeta` явно — им автоматически приходит новый дефолт. Параметр
/// сохранён для обратной совместимости (можно вернуть `showBeta: true`).
///
/// `firstLabel` — «Дневник» (активный объект) или «Итоги» (завершённый).
///
/// `JournalTabsSegmentDelegate` — для `SliverPersistentHeader(pinned: true)`:
/// оборачивает сегмент в `Material` с elevation при перекрытии контентом
/// (overlapsContent), чтобы при скролле содержимое не просвечивало.
class JournalTabsSegment extends StatelessWidget {
  /// 0 = первый таб (Дневник/Итоги), 1 = Журнал.
  final int selectedTab;
  final ValueChanged<int> onChanged;

  /// Подпись первого таба: «Дневник» или «Итоги».
  final String firstLabel;

  /// Число открытых задач Журнала для бейджа на табе «Журнал».
  /// Null или 0 → бейдж не рисуется.
  final int? openTasksCount;

  /// Показывать ли `BetaBadge` на «Журнал».
  /// ✅ ИЗМЕНЕНО (4/7): дефолт `true` → `false` (бейдж снят с таба).
  final bool showBeta;

  const JournalTabsSegment({
    super.key,
    required this.selectedTab,
    required this.onChanged,
    required this.firstLabel,
    this.openTasksCount,
    this.showBeta = false, // ✅ ИЗМЕНЕНО (4/7): было true
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Container(
        clipBehavior: Clip.antiAlias,
        decoration: BoxDecoration(
          color: cs.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          children: [
            Expanded(child: _tab(0, firstLabel, null, cs)),
            Expanded(child: _tab(1, 'Журнал', _journalExtras(cs), cs)),
          ],
        ),
      ),
    );
  }

  Widget _tab(int i, String label, Widget? extra, ColorScheme cs) {
    final selected = i == selectedTab;
    return Material(
      color: selected ? cs.secondaryContainer : Colors.transparent,
      child: InkWell(
        onTap: () => onChanged(i),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 40),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Flexible(
                  child: Text(
                    label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      color: selected
                          ? cs.onSecondaryContainer
                          : cs.onSurfaceVariant,
                    ),
                  ),
                ),
                if (extra != null) ...[
                  const SizedBox(width: 6),
                  extra,
                ],
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Бейдж + BetaBadge на табе «Журнал». Null — если ни одного нет.
  /// ✅ При `showBeta == false` (новый дефолт) BetaBadge не рисуется,
  /// но счётчик `openTasksCount` продолжает показываться, если он > 0.
  Widget? _journalExtras(ColorScheme cs) {
    final hasBeta = showBeta;
    final hasCount = openTasksCount != null && openTasksCount! > 0;
    if (!hasBeta && !hasCount) return null;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (hasBeta) const BetaBadge(),
        if (hasBeta && hasCount) const SizedBox(width: 4),
        if (hasCount)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 5, vertical: 1),
            decoration: BoxDecoration(
              color: cs.primary.withValues(alpha: 0.18),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              '$openTasksCount',
              style: TextStyle(
                fontSize: 10,
                fontWeight: FontWeight.w700,
                color: cs.primary,
                height: 1.2,
              ),
            ),
          ),
      ],
    );
  }
}

/// ✅ НОВОЕ: `SliverPersistentHeaderDelegate` для pinned-сегмента.
///
/// Высота фиксированная: 56 (padding 8+8 + minHeight таба 40).
/// `Material` с `elevation: overlapsContent ? 2 : 0` — при скролле
/// контент уезжает под сегмент, и нужна подложка, чтобы не просвечивало.
///
/// ✅ ИЗМЕНЕНО (фикс бага 2): в тёмной теме вокруг сегмента был чёрный
/// прямоугольный фон. Причина: `Material(color: colorScheme.surface)`
/// даёт другой оттенок, чем фон экрана (`scaffoldBackgroundColor`).
/// Фикс:
/// - когда не перекрывает контент — `Colors.transparent` (не рисуем
///   фон вообще — сегмент сидит прямо на фоне экрана);
/// - когда перекрывает — `scaffoldBackgroundColor` (совпадает с фоном);
/// - `surfaceTintColor: Colors.transparent` — отключаем M3 tonal overlay
///   (иначе при `elevation > 0` Material всё равно подкрашивает поверхность
///   цветом `colorScheme.surfaceTint`).
class JournalTabsSegmentDelegate extends SliverPersistentHeaderDelegate {
  final int selectedTab;
  final ValueChanged<int> onChanged;
  final String firstLabel;
  final int? openTasksCount;
  final bool showBeta;

  static const double _height = 56;

  const JournalTabsSegmentDelegate({
    required this.selectedTab,
    required this.onChanged,
    required this.firstLabel,
    this.openTasksCount,
    this.showBeta = false, // ✅ ИЗМЕНЕНО (4/7): было true
  });

  @override
  double get minExtent => _height;
  @override
  double get maxExtent => _height;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    final theme = Theme.of(context);
    // ✅ ИЗМЕНЕНО (фикс бага 2): фон сегмента — как у экрана.
    //   - не перекрывает: прозрачный (не рисуем ничего);
    //   - перекрывает: scaffoldBackgroundColor (совпадает с фоном);
    //   - surfaceTintColor: transparent — отключаем M3 tonal overlay.
    return Material(
      color: overlapsContent
          ? theme.scaffoldBackgroundColor
          : Colors.transparent,
      elevation: overlapsContent ? 2 : 0,
      surfaceTintColor: Colors.transparent,
      child: JournalTabsSegment(
        selectedTab: selectedTab,
        onChanged: onChanged,
        firstLabel: firstLabel,
        openTasksCount: openTasksCount,
        showBeta: showBeta,
      ),
    );
  }

  @override
  bool shouldRebuild(covariant JournalTabsSegmentDelegate old) =>
      old.selectedTab != selectedTab ||
      old.firstLabel != firstLabel ||
      old.openTasksCount != openTasksCount ||
      old.showBeta != showBeta;
}