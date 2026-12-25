// lib/journal/screens/journal_note_actions_sheet.dart
import 'package:flutter/material.dart';
import '../../database/app_database.dart';
import '../services/journal_repository.dart';

/// ✅ НОВОЕ: лист меню действий над заметкой (спека разд. 5, «⋯»).
///
/// Порядок пунктов (как в спеке):
/// 1. Редактировать
/// 2. Закрепить / Открепить (isPinned)
/// 3. Напоминать при старте вкл/выкл (isReminder)
/// 4. Спойлер вкл/выкл (isSpoiler)
/// 5. Перенести…
/// 6. Дублировать
/// 7. Удалить — красным, всегда последним
///
/// Границы ответственности (аналогично 18c):
/// - Тумблеры (pin/reminder/spoiler) — пишут в БД через JournalRepository
///   (не деструктивно), после записи лист закрывается.
/// - Edit / Move / Duplicate / Delete — колбэки наружу (родитель 16c
///   знает контекст; для delete вызовет JournalTabHandlers.deleteNote
///   с undo-тостом). Лист чужие шиты не открывает.
///
/// Null-колбэк → строка не показывается (не disabled). Родитель может
/// скрыть опцию, если не готова.
Future<void> showJournalNoteActionsSheet(
  BuildContext context, {
  required AppDatabase db,
  required JournalNote note,
  VoidCallback? onEdit,
  VoidCallback? onMove,
  VoidCallback? onDuplicate,
  VoidCallback? onDelete,
}) =>
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (_) => _ActionsSheet(
        db: db,
        note: note,
        onEdit: onEdit,
        onMove: onMove,
        onDuplicate: onDuplicate,
        onDelete: onDelete,
      ),
    );

class _ActionsSheet extends StatefulWidget {
  final AppDatabase db;
  final JournalNote note;
  final VoidCallback? onEdit;
  final VoidCallback? onMove;
  final VoidCallback? onDuplicate;
  final VoidCallback? onDelete;

  const _ActionsSheet({
    required this.db,
    required this.note,
    this.onEdit,
    this.onMove,
    this.onDuplicate,
    this.onDelete,
  });

  @override
  State<_ActionsSheet> createState() => _ActionsSheetState();
}

class _ActionsSheetState extends State<_ActionsSheet> {
  late final JournalRepository _repo;

  @override
  void initState() {
    super.initState();
    _repo = JournalRepository(widget.db);
  }

  /// Закрыть лист и вызвать колбэк (контекст родителя уже актуален).
  void _popAndCall(VoidCallback? cb) {
    Navigator.of(context).pop();
    cb?.call();
  }

  /// Тумблер: запись в БД, затем закрыть лист.
  Future<void> _toggle({
    bool? isPinned,
    bool? isReminder,
    bool? isSpoiler,
  }) async {
    await _repo.updateNote(
      widget.note.id,
      isPinned: isPinned,
      isReminder: isReminder,
      isSpoiler: isSpoiler,
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    final n = widget.note;

    return SafeArea(
      top: false,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (widget.onEdit != null)
            _tile(
              icon: Icons.edit_outlined,
              label: 'Редактировать',
              onTap: () => _popAndCall(widget.onEdit),
            ),
          // Тумблеры: всегда показываем (это базовые операции).
          _tile(
            icon: n.isPinned ? Icons.push_pin : Icons.push_pin_outlined,
            label: n.isPinned ? 'Открепить' : 'Закрепить',
            onTap: () => _toggle(isPinned: !n.isPinned),
          ),
          _tile(
            icon: n.isReminder
                ? Icons.notifications_off_outlined
                : Icons.notifications_active_outlined,
            label: n.isReminder
                ? 'Не напоминать при старте'
                : 'Напоминать при старте',
            onTap: () => _toggle(isReminder: !n.isReminder),
          ),
          _tile(
            icon: n.isSpoiler ? Icons.visibility : Icons.visibility_off_outlined,
            label: n.isSpoiler ? 'Убрать спойлер' : 'Пометить спойлером',
            onTap: () => _toggle(isSpoiler: !n.isSpoiler),
          ),
          if (widget.onMove != null)
            _tile(
              icon: Icons.drive_file_move_outline,
              label: 'Перенести…',
              onTap: () => _popAndCall(widget.onMove),
            ),
          if (widget.onDuplicate != null)
            _tile(
              icon: Icons.copy_outlined,
              label: 'Дублировать',
              onTap: () => _popAndCall(widget.onDuplicate),
            ),
          // Разделитель перед деструктивом.
          if (widget.onDelete != null)
            Divider(height: 1, color: cs.outlineVariant),
          // Удалить — красным, всегда последним (спека разд. 5).
          if (widget.onDelete != null)
            _tile(
              icon: Icons.delete_outline,
              label: 'Удалить',
              color: cs.error,
              onTap: () => _popAndCall(widget.onDelete),
            ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  Widget _tile({
    required IconData icon,
    required String label,
    required VoidCallback onTap,
    Color? color,
  }) {
    return ListTile(
      leading: Icon(icon, color: color),
      title: Text(label, style: TextStyle(color: color)),
      onTap: onTap,
      dense: true,
    );
  }
}