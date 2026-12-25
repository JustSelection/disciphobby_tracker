// lib/journal/widgets/journal_toolbar.dart
import 'package:flutter/material.dart';
import '../models/journal_toolbar_types.dart';

/// ✅ НОВОЕ: строка 1 тулбара Журнала (спека разд. 3, B2).
///
/// Состав: поиск (лупа + крестик очистки) · сортировка (4 опции) ·
/// вид «Разделы ↔ Лента» · «Выбрать» (bulk).
///
/// Строка 2 (фильтры-чипы + сохранённые виды + «＋») — отдельный
/// виджет `journal_filter_chips.dart` (шаг 14c).
///
/// Поиск: StatefulWidget с TextEditingController, синхронизация с
/// `searchQuery` через didUpdateWidget (родитель может сбросить).
class JournalToolbar extends StatefulWidget {
  final String searchQuery;
  final ValueChanged<String> onSearchChanged;

  final JournalSortOption sort;
  final ValueChanged<JournalSortOption> onSortChanged;

  final JournalViewMode viewMode;
  final ValueChanged<JournalViewMode> onViewModeChanged;

  /// Вход в bulk-режим. Null → кнопка «Выбрать» скрыта.
  final VoidCallback? onStartSelection;

  const JournalToolbar({
    super.key,
    required this.searchQuery,
    required this.onSearchChanged,
    required this.sort,
    required this.onSortChanged,
    required this.viewMode,
    required this.onViewModeChanged,
    this.onStartSelection,
  });

  @override
  State<JournalToolbar> createState() => _JournalToolbarState();
}

class _JournalToolbarState extends State<JournalToolbar> {
  late final TextEditingController _searchController;

  @override
  void initState() {
    super.initState();
    _searchController = TextEditingController(text: widget.searchQuery);
  }

  @override
  void didUpdateWidget(covariant JournalToolbar oldWidget) {
    super.didUpdateWidget(oldWidget);
    // ✅ Родитель мог программно сбросить searchQuery (например,
    // «Сбросить фильтры»). Синхронизируем поле, не ломая курсор
    // (если текст совпадает — не трогаем).
    if (widget.searchQuery != oldWidget.searchQuery &&
        widget.searchQuery != _searchController.text) {
      _searchController.value = TextEditingValue(
        text: widget.searchQuery,
        selection: TextSelection.collapsed(
          offset: widget.searchQuery.length,
        ),
      );
    }
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final hasQuery = _searchController.text.isNotEmpty;

    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 8, 8, 4),
      child: Row(
        children: [
          // ---------- Поиск ----------
          Expanded(
            child: TextField(
              controller: _searchController,
              onChanged: widget.onSearchChanged,
              textInputAction: TextInputAction.search,
              decoration: InputDecoration(
                hintText: 'Поиск',
                prefixIcon: const Icon(Icons.search, size: 20),
                suffixIcon: hasQuery
                    ? IconButton(
                        icon: const Icon(Icons.close, size: 18),
                        tooltip: 'Очистить',
                        onPressed: () {
                          _searchController.clear();
                          widget.onSearchChanged('');
                          setState(() {}); // обновить suffixIcon
                        },
                      )
                    : null,
                isDense: true,
                contentPadding:
                    const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide(color: cs.outlineVariant),
                ),
                enabledBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide(color: cs.outlineVariant),
                ),
                focusedBorder: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(24),
                  borderSide: BorderSide(color: cs.primary, width: 1.5),
                ),
              ),
            ),
          ),
          const SizedBox(width: 4),

          // ---------- Сортировка ----------
          PopupMenuButton<JournalSortOption>(
            icon: const Icon(Icons.sort, size: 22),
            tooltip: 'Сортировка: ${widget.sort.label}',
            initialValue: widget.sort,
            onSelected: widget.onSortChanged,
            itemBuilder: (ctx) => JournalSortOption.values
                .map((opt) => CheckedPopupMenuItem<JournalSortOption>(
                      value: opt,
                      checked: opt == widget.sort,
                      child: Text(opt.label),
                    ))
                .toList(),
          ),

          // ---------- Вид «Разделы ↔ Лента» ----------
          IconButton(
            icon: Icon(
              widget.viewMode == JournalViewMode.sections
                  ? Icons.view_agenda_outlined
                  : Icons.view_list_outlined,
              size: 22,
            ),
            tooltip: widget.viewMode == JournalViewMode.sections
                ? 'Вид: Разделы (переключить на Ленту)'
                : 'Вид: Лента (переключить на Разделы)',
            onPressed: () {
              widget.onViewModeChanged(
                widget.viewMode == JournalViewMode.sections
                    ? JournalViewMode.flat
                    : JournalViewMode.sections,
              );
            },
          ),

          // ---------- «Выбрать» (bulk) ----------
          if (widget.onStartSelection != null)
            IconButton(
              icon: const Icon(Icons.checklist, size: 22),
              tooltip: 'Выбрать',
              onPressed: widget.onStartSelection,
            ),
        ],
      ),
    );
  }
}