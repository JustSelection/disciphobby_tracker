// lib/journal/widgets/journal_note_card.dart
import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import '../../database/app_database.dart';

/// ✅ НОВОЕ: карточка заметки Журнала (спека разд. 3, B3).
///
/// Состав:
/// - цветной корешок слева (цвет раздела, [sectionColor]);
/// - чекбокс (задача) или иконка-закладка (факт);
/// - заголовок (если есть) + тело 3 строки с обрезкой;
/// - теги (чипы, если есть);
/// - мета: дата · 📌 (если isReminder);
/// - справа «⋯» и (опционально) ручка драга.
///
/// Спойлер: тело заблюрено, поверх — пилюля «Спойлер — показать».
/// Раскрытие — до конца сессии приложения (статический Set по note.id).
/// Вынесено в отдельный StatefulWidget `_SpoilerBody`.
///
/// Выполненная задача: текст зачёркнут + приглушён + зелёный чекбокс.
///
/// Ручку драга НЕ создаёт сам — принимает готовый `dragHandle` от
/// вызывающего (например, обёрнутый в `ReorderableDragStartListener`).
/// Так карточка не знает про `ReorderableListView` — чистая изоляция.
///
/// ✅ ИЗМЕНЕНО (фикс layout-бага Журнала B):
/// `Row(crossAxisAlignment: stretch)` с 4px-спайном заменён на
/// `Container` с `Border(left: 4px)`. Причина: `Row(stretch)` внутри
/// `Card` внутри `SliverToBoxAdapter` (unbounded height) требует
/// tight-constraint по вертикали — получает ∞ →
/// `BoxConstraints forces an infinite height` → каскад layout-ошибок
/// → Журнал пустой (привязано к объекту, воспроизводится в архиве).
/// `Container + Border(left)` не требует tight-constraint, деферит
/// sizing к потомку → работает в unbounded height.
/// Визуально идентично: 4px полоса + 10px gap = padding.left 14.
class JournalNoteCard extends StatelessWidget {
  final JournalNote note;

  /// Цвет раздела (для корешка). Передаётся вызывающим — карточка не
  /// знает про JournalPalette.
  final Color sectionColor;

  final VoidCallback? onTap;             // тап по карточке → лист чтения
  final VoidCallback? onMore;            // «⋯» → меню действий
  final ValueChanged<bool>? onCheckboxToggle; // чекбокс задачи
  final VoidCallback? onLongPress;       // долгий тап → bulk (фаза 3)

  /// Готовая строка даты для меты. Если null — форматируем createdAt
  /// простым форматом «d MMM» (см. _formatMetaDate).
  final String? metaDate;

  /// Ручка драга (уже обёрнутая в ReorderableDragStartListener).
  /// Null → не показывается.
  final Widget? dragHandle;

  const JournalNoteCard({
    super.key,
    required this.note,
    required this.sectionColor,
    this.onTap,
    this.onMore,
    this.onCheckboxToggle,
    this.onLongPress,
    this.metaDate,
    this.dragHandle,
  });

  bool get _isTask => note.type == JournalNoteType.task;
  bool get _isDone => _isTask && note.isCompleted;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;

    // Цвет текста тела/заголовка: приглушаем выполненную задачу.
    final Color bodyColor = _isDone ? cs.onSurfaceVariant : cs.onSurface;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
      clipBehavior: Clip.antiAlias, // корешок обрезается по скруглению
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        // ✅ ИЗМЕНЕНО (фикс B): Container с Border(left) вместо
        // Row(stretch) + Container(spine). Визуально идентично:
        // 4px полоса слева + 10px gap = padding.left 14 (4 border + 10).
        // В unbounded height (SliverToBoxAdapter) не падает.
        child: Container(
          decoration: BoxDecoration(
            border: Border(
              left: BorderSide(color: sectionColor, width: 4),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(14, 8, 4, 8),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildLeadingIcon(context),
                const SizedBox(width: 8),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      if (note.title != null && note.title!.isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(bottom: 2),
                          child: Text(
                            note.title!,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.titleSmall?.copyWith(
                              fontWeight: FontWeight.w700,
                              color: bodyColor,
                              decoration: _isDone
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                        ),
                      _SpoilerBody(
                        noteId: note.id,
                        body: note.body,
                        isSpoiler: note.isSpoiler,
                        bodyColor: bodyColor,
                        isDone: _isDone,
                      ),
                      if (note.tags != null && note.tags!.trim().isNotEmpty)
                        Padding(
                          padding: const EdgeInsets.only(top: 6),
                          child: _buildTags(context, note.tags!),
                        ),
                      Padding(
                        padding: const EdgeInsets.only(top: 6),
                        child: _buildMeta(context),
                      ),
                    ],
                  ),
                ),
                if (onMore != null)
                  IconButton(
                    icon: const Icon(Icons.more_horiz, size: 20),
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                    onPressed: onMore,
                    tooltip: 'Действия',
                  ),
                // ✅ use_null_aware_elements: if (x != null) x → ?x
                // (Dart 3.8+, доступно в проекте, SDK ^3.11.5).
                // Семантика идентична: null → элемент не добавляется.
                ?dragHandle,
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Чекбокс для задачи / иконка-закладка для факта.
  Widget _buildLeadingIcon(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    if (_isTask) {
      return Checkbox(
        value: note.isCompleted,
        onChanged: onCheckboxToggle == null
            ? null
            : (v) => onCheckboxToggle!(v ?? false),
        // ✅ Зелёный чек для выполненной задачи (спека, B3).
        activeColor: Colors.green,
        visualDensity: VisualDensity.compact,
        materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
      );
    }
    // Факт: иконка-закладка.
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Icon(
        note.isPinned ? Icons.bookmark : Icons.bookmark_border,
        size: 18,
        color: note.isPinned ? cs.primary : cs.onSurfaceVariant,
      ),
    );
  }

  /// Теги: строка через запятую → список чипов.
  Widget _buildTags(BuildContext context, String rawTags) {
    final parts = rawTags
        .split(',')
        .map((e) => e.trim())
        .where((e) => e.isNotEmpty)
        .toList();
    if (parts.isEmpty) return const SizedBox.shrink();
    final cs = Theme.of(context).colorScheme;
    return Wrap(
      spacing: 4,
      runSpacing: 4,
      children: parts
          .map((t) => Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: cs.secondaryContainer.withValues(alpha: 0.6),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Text(
                  '#$t',
                  style: TextStyle(
                    fontSize: 11,
                    color: cs.onSecondaryContainer,
                    height: 1.2,
                  ),
                ),
              ))
          .toList(),
    );
  }

  /// Мета: дата · 📌 (если isReminder).
  /// «Сессия» не показывается — поля в схеме нет (см. анализ шага).
  Widget _buildMeta(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final dateStr = metaDate ?? _formatMetaDate(note.createdAt);
    final items = <String>[dateStr];
    if (note.isReminder) items.add('📌');
    return Text(
      items.join(' · '),
      style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant, height: 1.2),
    );
  }

  /// Простой формат «d MMM» (русские сокращения). Без intl/локали.
  static String _formatMetaDate(DateTime d) {
    const months = [
      'янв', 'фев', 'мар', 'апр', 'мая', 'июн',
      'июл', 'авг', 'сен', 'окт', 'ноя', 'дек',
    ];
    return '${d.day} ${months[d.month - 1]}';
  }
}

/// ✅ НОВОЕ: тело заметки с поддержкой спойлера.
/// Stateful — чтобы перерисовываться при раскрытии.
/// Состояние «раскрыт» живёт до конца сессии приложения (статический Set
/// по note.id) — по спеке разд. 3 B3 и разд. 13.
class _SpoilerBody extends StatefulWidget {
  final int noteId;
  final String body;
  final bool isSpoiler;
  final Color bodyColor;
  final bool isDone;

  const _SpoilerBody({
    required this.noteId,
    required this.body,
    required this.isSpoiler,
    required this.bodyColor,
    required this.isDone,
  });

  @override
  State<_SpoilerBody> createState() => _SpoilerBodyState();
}

class _SpoilerBodyState extends State<_SpoilerBody> {
  /// Глобальный (на сессию приложения) Set раскрытых спойлеров.
  static final Set<int> _revealed = <int>{};

  @override
  Widget build(BuildContext context) {
    final style = TextStyle(
      fontSize: 13,
      color: widget.bodyColor,
      height: 1.3,
      decoration: widget.isDone ? TextDecoration.lineThrough : null,
    );

    final bodyText = Text(
      widget.body,
      maxLines: 3,
      overflow: TextOverflow.ellipsis,
      style: style,
    );

    // Не спойлер или уже раскрыт — просто текст.
    if (!widget.isSpoiler || _revealed.contains(widget.noteId)) {
      return bodyText;
    }

    // Спойлер: блюр + пилюля «Спойлер — показать».
    return Stack(
      alignment: Alignment.center,
      children: [
        ImageFiltered(
          imageFilter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
          child: bodyText,
        ),
        Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(14),
            onTap: () => setState(() => _revealed.add(widget.noteId)),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.surface.withValues(alpha: 0.9),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: Theme.of(context).colorScheme.outlineVariant,
                ),
              ),
              child: const Text(
                'Спойлер — показать',
                style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
              ),
            ),
          ),
        ),
      ],
    );
  }
}