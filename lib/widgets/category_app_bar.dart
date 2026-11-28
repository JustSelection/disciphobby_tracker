// lib/widgets/category_app_bar.dart
import 'package:flutter/material.dart';
import '../database/app_database.dart';

/// AppBar экрана категории.
///
/// Вынесен из category_screen.dart (рефакторинг: лимит 180 строк).
/// Содержит Hero-анимацию эмодзи/названия и кнопки «Редактировать»/«Экспорт».
/// Вся логика — в category_screen (колбэки onEdit / onExport).
class CategoryAppBar extends StatelessWidget implements PreferredSizeWidget {
  final Category category;
  final VoidCallback onEdit;
  final VoidCallback onExport;

  const CategoryAppBar({
    super.key,
    required this.category,
    required this.onEdit,
    required this.onExport,
  });

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    return AppBar(
      title: Row(
        children: [
          Hero(
            tag: 'category_emoji_${category.id}',
            child: Text(category.emoji,
                style: const TextStyle(fontSize: 32)),
          ),
          const SizedBox(width: 12),
          Hero(
            tag: 'category_name_${category.id}',
            child: Material(
              color: Colors.transparent,
              child: Text(
                category.name,
                style: Theme.of(context)
                    .textTheme
                    .titleLarge
                    ?.copyWith(fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      actions: [
        IconButton(
          icon: const Icon(Icons.edit_outlined),
          tooltip: 'Редактировать',
          onPressed: onEdit,
        ),
        IconButton(
          icon: const Icon(Icons.file_download_outlined),
          tooltip: 'Экспорт',
          onPressed: onExport,
        ),
      ],
    );
  }
}