// lib/journal/widgets/journal_delete_section_sheet.dart
import 'package:flutter/material.dart';
import '../../database/app_database.dart';
// ✅ НОВОЕ (28c): утилита русской плюрализации — заменяет inline
// `_pluralNotes` (2 места), консистентно с 28b (`journal_continue_card`).
import '../../utils/russian_plural.dart';
import '../utils/journal_constants.dart';

/// ✅ НОВОЕ: выбор действия при удалении раздела (спека разд. 6).
///
/// - `transferToInbox` — перенести заметки во «Входящие» (дефолт).
/// - `deleteWithNotes` — удалить вместе с заметками (danger).
enum SectionDeleteChoice { transferToInbox, deleteWithNotes }

/// ✅ НОВОЕ: лист-выбор при удалении раздела (спека разд. 6).
///
/// Возвращает `SectionDeleteChoice?`:
/// - `transferToInbox` — «Перенести N заметок во "Входящие"» (дефолт)
/// - `deleteWithNotes` — «Удалить вместе с заметками»
/// - `null` — отмена / закрытие
///
/// Если заметок нет (`noteCount == 0`), оба варианта эквивалентны —
/// показываем ОДИН пункт «Удалить раздел» (без бессмысленного выбора),
/// возвращает `transferToInbox` (родитель при N==0 не найдёт заметок
/// для переноса, поведение идентично deleteWithNotes).
///
/// Undo-тост — на стороне родителя (21c): вызовет
/// `JournalTabHandlers.deleteSection(transferToInbox: …)`. Лист только
/// возвращает выбор, ничего не удаляет.
Future<SectionDeleteChoice?> showJournalDeleteSectionSheet(
  BuildContext context, {
  required JournalSection section,
  required int noteCount,
}) =>
    showModalBottomSheet<SectionDeleteChoice>(
      context: context,
      showDragHandle: true,
      builder: (_) => _DeleteSectionSheet(
        section: section,
        noteCount: noteCount,
      ),
    );

class _DeleteSectionSheet extends StatelessWidget {
  final JournalSection section;
  final int noteCount;

  const _DeleteSectionSheet({
    required this.section,
    required this.noteCount,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final hasNotes = noteCount > 0;

    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Удалить раздел?',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.w700,
                      ),
                ),
                const SizedBox(height: 4),
                Text(
                  '«${section.emoji} ${section.name}»',
                  style: TextStyle(
                    fontSize: 13,
                    color: cs.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          // ---------- С заметками: выбор из двух ----------
          if (hasNotes) ...[
            _option(
              context,
              icon: Icons.drive_file_move_outline,
              // ✅ ИЗМЕНЕНО (28c): _pluralNotes → pluralNotes
              title: 'Перенести $noteCount ${pluralNotes(noteCount)} во «${JournalInbox.name}»',
              subtitle: 'Раздел исчезнет, заметки останутся',
              onTap: () => Navigator.of(context)
                  .pop(SectionDeleteChoice.transferToInbox),
            ),
            _option(
              context,
              icon: Icons.delete_outline,
              title: 'Удалить вместе с заметками',
              // ✅ ИЗМЕНЕНО (28c): _pluralNotes → pluralNotes
              subtitle: '$noteCount ${pluralNotes(noteCount)} удалятся',
              danger: true,
              onTap: () => Navigator.of(context)
                  .pop(SectionDeleteChoice.deleteWithNotes),
            ),
          ] else
            // ---------- Без заметок: один пункт ----------
            _option(
              context,
              icon: Icons.delete_outline,
              title: 'Удалить раздел',
              danger: true,
              onTap: () => Navigator.of(context)
                  .pop(SectionDeleteChoice.transferToInbox),
            ),
          const SizedBox(height: 8),
          // Отмена.
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Отмена'),
            ),
          ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _option(
    BuildContext context, {
    required IconData icon,
    required String title,
    String? subtitle,
    bool danger = false,
    required VoidCallback onTap,
  }) {
    final cs = Theme.of(context).colorScheme;
    final color = danger ? cs.error : cs.onSurface;
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(
        title,
        style: TextStyle(
          fontWeight: FontWeight.w600,
          color: color,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: cs.onSurfaceVariant,
              ),
            )
          : null,
      onTap: onTap,
      dense: false,
    );
  }
  // ✅ УДАЛЕНО (28c): inline `_pluralNotes` (10 строк) + комментарий.
  // Теперь используется `pluralNotes` из lib/utils/russian_plural.dart.
}