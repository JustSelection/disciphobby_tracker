// lib/journal/screens/journal_move_note_sheet.dart
import 'package:flutter/material.dart';
import '../../database/app_database.dart';
import '../utils/journal_constants.dart';

/// ✅ НОВОЕ: лист «Перенести в раздел» — выбор целевого раздела в пределах
/// текущего объекта (спека разд. 9, часть «В этом объекте»).
///
/// Возвращает `int?` — id выбранного раздела (или `null` при отмене /
/// закрытии). Текущий раздел (`currentSectionId`) показывается в списке,
/// но не кликается (уже там — переносить некуда). Если кроме текущего
/// разделов нет — показывается сообщение «Нет других разделов».
///
/// Родитель (22b, `JournalSheetOrchestrator._handleMove`) обновит
/// `sectionId` заметки через `JournalRepository.updateNote`.
///
/// Кросс-объектный перенос (спека разд. 9, «В другой объект» / «Заметки
/// хобби») — фаза 2, отдельным шагом.
Future<int?> showJournalMoveNoteSheet(
  BuildContext context, {
  required List<JournalSection> sections,
  required int currentSectionId,
}) =>
    showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (_) => _MoveNoteSheet(
        sections: sections,
        currentSectionId: currentSectionId,
      ),
    );

class _MoveNoteSheet extends StatelessWidget {
  final List<JournalSection> sections;
  final int currentSectionId;

  const _MoveNoteSheet({
    required this.sections,
    required this.currentSectionId,
  });

  /// Разделы, куда можно перенести: все, кроме текущего.
  List<JournalSection> get _available =>
      sections.where((s) => s.id != currentSectionId).toList();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final cs = theme.colorScheme;
    final available = _available;

    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
            child: Text(
              'Перенести в раздел',
              style: theme.textTheme.titleLarge
                  ?.copyWith(fontWeight: FontWeight.bold),
            ),
          ),
          if (available.isEmpty)
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 16,
                vertical: 24,
              ),
              child: Text(
                'Нет других разделов',
                textAlign: TextAlign.center,
                style: TextStyle(color: cs.onSurfaceVariant),
              ),
            )
          else
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                itemCount: sections.length,
                itemBuilder: (_, i) => _row(context, sections[i]),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: TextButton(
              onPressed: () => Navigator.of(context).pop(),
              child: const Text('Отмена'),
            ),
          ),
        ],
      ),
    );
  }

  /// Строка раздела: цветная точка + эмодзи + имя. Текущий — disabled.
  Widget _row(BuildContext context, JournalSection s) {
    final cs = Theme.of(context).colorScheme;
    final dotColor = JournalPalette.byIndex(s.colorIndex);
    final isCurrent = s.id == currentSectionId;

    return ListTile(
      enabled: !isCurrent,
      leading: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(
              color: dotColor,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 8),
          Text(s.emoji, style: const TextStyle(fontSize: 18, height: 1.0)),
        ],
      ),
      title: Text(s.name),
      subtitle: isCurrent
          ? Text(
              'Текущий раздел',
              style: TextStyle(fontSize: 11, color: cs.onSurfaceVariant),
            )
          : null,
      onTap: isCurrent ? null : () => Navigator.of(context).pop(s.id),
    );
  }
}