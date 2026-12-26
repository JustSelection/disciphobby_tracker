// lib/journal/widgets/journal_delete_section_sheet.dart
import 'package:flutter/material.dart';
import '../../database/app_database.dart';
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
/// ✅ ИЗМЕНЕНО (3/9): «Входящие» с заметками нельзя удалить (вариант «в»).
/// Пустой Inbox можно удалить. Для пустых разделов возврат `deleteWithNotes`
/// (а не `transferToInbox`) — чтобы `JournalTabHandlers.deleteSection`
/// не вызывал `ensureInbox` (который пересоздавал бы Inbox при удалении).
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

  /// ✅ НОВОЕ (3/9): признак «Входящих» — системный раздел-буфер.
  /// Идентификация: имя + эмодзи совпадают с `JournalInbox`. Если
  /// пользователь переименовал Inbox — он становится обычным разделом.
  bool get _isInbox =>
      section.name == JournalInbox.name && section.emoji == JournalInbox.emoji;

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
                  style: TextStyle(fontSize: 13, color: cs.onSurfaceVariant),
                ),
              ],
            ),
          ),
          // ✅ НОВОЕ (3/9): «Входящие» с заметками — нельзя удалить.
          if (_isInbox && hasNotes)
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: cs.errorContainer.withValues(alpha: 0.5),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.info_outline, size: 18, color: cs.error),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Раздел «Входящие» нельзя удалить, пока в нём есть '
                        'заметки ($noteCount). Сначала перенесите их в другой раздел.',
                        style: TextStyle(
                          fontSize: 12,
                          color: cs.onErrorContainer,
                          height: 1.3,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            )
          // ---------- С заметками: выбор из двух ----------
          else if (hasNotes) ...[
            _option(
              context,
              icon: Icons.drive_file_move_outline,
              title: 'Перенести $noteCount ${pluralNotes(noteCount)} во «${JournalInbox.name}»',
              subtitle: 'Раздел исчезнет, заметки останутся',
              onTap: () => Navigator.of(context)
                  .pop(SectionDeleteChoice.transferToInbox),
            ),
            _option(
              context,
              icon: Icons.delete_outline,
              title: 'Удалить вместе с заметками',
              subtitle: '$noteCount ${pluralNotes(noteCount)} удалятся',
              danger: true,
              onTap: () => Navigator.of(context)
                  .pop(SectionDeleteChoice.deleteWithNotes),
            ),
          ]
          // ---------- Без заметок: один пункт ----------
          // ✅ ИЗМЕНЕНО (3/9): deleteWithNotes вместо transferToInbox —
          // чтобы не вызывался ensureInbox (не пересоздавался Inbox).
          else
            _option(
              context,
              icon: Icons.delete_outline,
              title: 'Удалить раздел',
              danger: true,
              onTap: () => Navigator.of(context)
                  .pop(SectionDeleteChoice.deleteWithNotes),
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
}