// lib/journal/widgets/journal_editor_footer.dart
import 'package:flutter/material.dart';

/// ✅ НОВОЕ: футер листа редактора заметки (спека разд. 4).
///
/// Кнопки (каждая рисуется только если колбэк передан):
/// - `onSave`         — [Сохранить] (FilledButton, primary)
/// - `onSaveAndMore`  — [Сохранить и ещё] (OutlinedButton); в create-режиме
/// - `onDelete`       — [Удалить] (danger-ghost, TextButton с красным); в edit-режиме
///
/// Раскладка: «Удалить» слева, «Сохранить и ещё» + «Сохранить» справа.
/// В edit-режиме «и ещё» обычно НЕ передаётся (семантика «сохранить и
/// создать ещё» странна для редактирования) — решает вызывающий код.
///
/// Тап-таргеты — стандартные Material 3 (≥ 48pt).
class JournalEditorFooter extends StatelessWidget {
  /// [Сохранить] — обязательно.
  final VoidCallback onSave;

  /// [Сохранить и ещё] — если null, кнопка не показывается.
  final VoidCallback? onSaveAndMore;

  /// [Удалить] (danger-ghost) — если null, кнопка не показывается.
  final VoidCallback? onDelete;

  const JournalEditorFooter({
    super.key,
    required this.onSave,
    this.onSaveAndMore,
    this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 8, 16, 16),
      child: Row(
        children: [
          // Danger-ghost: «Удалить» слева (обычно только в edit-режиме).
          if (onDelete != null)
            TextButton.icon(
              onPressed: onDelete,
              icon: const Icon(Icons.delete_outline, size: 18),
              label: const Text('Удалить'),
              style: TextButton.styleFrom(
                foregroundColor: cs.error,
              ),
            ),
          const Spacer(),
          // «Сохранить и ещё» — в create-режиме (массовая выгрузка).
          if (onSaveAndMore != null)
            Padding(
              padding: const EdgeInsets.only(right: 8),
              child: OutlinedButton(
                onPressed: onSaveAndMore,
                child: const Text('Сохранить и ещё'),
              ),
            ),
          // «Сохранить» — всегда.
          FilledButton(
            onPressed: onSave,
            child: const Text('Сохранить'),
          ),
        ],
      ),
    );
  }
}