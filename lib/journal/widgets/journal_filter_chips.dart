// lib/journal/widgets/journal_filter_chips.dart
import 'package:flutter/material.dart';
import '../models/journal_toolbar_types.dart';

/// ✅ НОВОЕ: строка 2 тулбара Журнала (спека разд. 3, B2).
///
/// Состав:
/// - фильтры-чипы: Все · Задачи · Открытые · Закреплённые
/// - сохранённые виды (чипы; активный — с крестиком «×» для удаления)
/// - чип «＋» — сохранить текущий фильтр как именованный вид
///   (✅ ИЗМЕНЕНО, 9/9: скрыт по умолчанию — см. `showAddView`)
///
/// Горизонтальный скролл: на узком экране 4 базовых + N сохранённых +
/// «＋» не влезают в ширину.
///
/// ⚠️ Родитель (шаг 16) должен сбрасывать `activeSavedViewId` в null
/// при тапе по базовому чипу (`onFilterChanged`), иначе состояние
/// «вид активен, но фильтр уже другой» — визуальная нестыковка.
///
/// Удаление сохранённого вида — по спеке «крестик на активном чипе».
/// Неактивный вид — обычный чип (тап = применить), активный — чип с «×»
/// (тап по крестику = удалить, тап по остальной части = применить
/// повторно, no-op в родителе).
///
/// ✅ ИЗМЕНЕНО (9/9): чип «＋ Вид» скрыт по умолчанию (`showAddView = false`).
/// Причина: пользовательские виды не имели практического применения —
/// пользователь создавал имя, но ничего не происходило (нет персистентности,
/// нет реальной пользы от именованного фильтра). Скрыто до лучших времён.
/// Флаг `showAddView` — для возврата в фазе 2 (например, когда появится
/// персистентность + переработанный UI видов).
class JournalFilterChips extends StatelessWidget {
  /// Текущий базовый фильтр (всегда есть — минимум `JournalFilter.all`).
  final JournalFilter selectedFilter;

  /// Колбэк смены базового фильтра.
  final ValueChanged<JournalFilter> onFilterChanged;

  /// Сохранённые виды.
  final List<JournalSavedView> savedViews;

  /// Активный сохранённый вид (id) или null.
  final String? activeSavedViewId;

  /// Колбэк тапа по сохранённому виду (применить).
  final ValueChanged<JournalSavedView> onSavedViewSelected;

  /// Колбэк удаления сохранённого вида (крестик на активном чипе).
  final ValueChanged<String> onDeleteSavedView;

  /// Колбэк «＋» — сохранить текущий фильтр как именованный вид.
  final VoidCallback onSaveViewPressed;

  /// ✅ НОВОЕ (9/9): показывать ли чип «＋ Вид».
  /// По умолчанию `false` — скрыт (см. doc класса). Если в фазе 2
  /// пользовательские виды вернутся — родитель передаст `true`.
  final bool showAddView;

  const JournalFilterChips({
    super.key,
    required this.selectedFilter,
    required this.onFilterChanged,
    required this.savedViews,
    required this.activeSavedViewId,
    required this.onSavedViewSelected,
    required this.onDeleteSavedView,
    required this.onSaveViewPressed,
    this.showAddView = false,
  });

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 44,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          // ---------- Базовые фильтры ----------
          ...JournalFilter.values.map((f) => Padding(
                padding: const EdgeInsets.only(right: 6),
                child: _BaseFilterChip(
                  filter: f,
                  isSelected: f == selectedFilter,
                  onTap: () => onFilterChanged(f),
                ),
              )),

          // ---------- Разделитель (визуально отделяет виды) ----------
          if (savedViews.isNotEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 4),
              child: Center(
                child: Container(
                  width: 1,
                  height: 20,
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
            ),

          // ---------- Сохранённые виды ----------
          ...savedViews.map((v) {
            final isActive = v.id == activeSavedViewId;
            return Padding(
              padding: const EdgeInsets.only(right: 6),
              child: _SavedViewChip(
                view: v,
                isActive: isActive,
                onTap: () => onSavedViewSelected(v),
                onDelete: () => onDeleteSavedView(v.id),
              ),
            );
          }),

          // ---------- «＋» сохранить вид (скрыт по умолчанию, 9/9) ----------
          if (showAddView) _AddViewChip(onTap: onSaveViewPressed),
        ],
      ),
    );
  }
}

/// ✅ Базовый фильтр-чип (Все / Задачи / Открытые / Закреплённые).
class _BaseFilterChip extends StatelessWidget {
  final JournalFilter filter;
  final bool isSelected;
  final VoidCallback onTap;

  const _BaseFilterChip({
    required this.filter,
    required this.isSelected,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            decoration: BoxDecoration(
              color: isSelected ? cs.primaryContainer : cs.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Text(
              filter.label,
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w600,
                color: isSelected ? cs.onPrimaryContainer : cs.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// ✅ Чип сохранённого вида. Активный — с крестиком «×».
class _SavedViewChip extends StatelessWidget {
  final JournalSavedView view;
  final bool isActive;
  final VoidCallback onTap;
  final VoidCallback onDelete;

  const _SavedViewChip({
    required this.view,
    required this.isActive,
    required this.onTap,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Center(
          child: Container(
            padding: EdgeInsets.only(
              left: 12,
              right: isActive ? 4 : 12,
              top: 6,
              bottom: 6,
            ),
            decoration: BoxDecoration(
              color: isActive ? cs.primaryContainer : cs.surfaceContainerHighest,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 140),
                  child: Text(
                    view.label,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                      color: isActive ? cs.onPrimaryContainer : cs.onSurface,
                    ),
                  ),
                ),
                if (isActive)
                  // ✅ Крестик «×» — удалить активный вид (спека B2).
                  IconButton(
                    icon: const Icon(Icons.close, size: 16),
                    tooltip: 'Удалить вид',
                    padding: EdgeInsets.zero,
                    constraints:
                        const BoxConstraints(minWidth: 32, minHeight: 32),
                    visualDensity: VisualDensity.compact,
                    color: cs.onPrimaryContainer,
                    onPressed: onDelete,
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// ✅ Чип «＋» — сохранить текущий фильтр как именованный вид.
/// Скрыт по умолчанию (`showAddView = false`, 9/9). Класс оставлен для
/// возврата в фазе 2.
class _AddViewChip extends StatelessWidget {
  final VoidCallback onTap;

  const _AddViewChip({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 44),
        child: Center(
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: cs.outlineVariant),
            ),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.add, size: 16, color: cs.primary),
                const SizedBox(width: 4),
                Text(
                  'Вид',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: cs.primary,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}