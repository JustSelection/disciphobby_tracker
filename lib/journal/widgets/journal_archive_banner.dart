// lib/journal/widgets/journal_archive_banner.dart
import 'package:flutter/material.dart';

/// ✅ НОВОЕ (дробление `journal_tab_shell`, шаг 2/4): бирюзовая плашка
/// «Объект в архиве» (спека разд. 11, минимальный вариант).
///
/// Вынесена из `_ArchiveBanner` (был приватным в shell) в публичный
/// виджет — для чистоты и переиспользования. Код байт-в-байт.
///
/// Показывается на табе «Журнал» завершённого объекта вместо карточки
/// «Продолжить» (карточка — только для активных, спека разд. 11).
/// Чип «Незакрытые: N» — фаза 2, пока не делаем.
class JournalArchiveBanner extends StatelessWidget {
  const JournalArchiveBanner({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    // Бирюзовый акцент: читаем в light/dark.
    final bg = isDark
        ? const Color(0xFF103A3F)
        : const Color(0xFFDDF4F7);
    final accent = isDark
        ? const Color(0xFF7FD9E3)
        : const Color(0xFF00727D);

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.inventory_2_outlined, size: 18, color: accent),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Объект в архиве. Заметки сохранены — можно читать, править и переносить',
              style: TextStyle(
                fontSize: 12,
                color: accent,
                height: 1.3,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
        ],
      ),
    );
  }
}