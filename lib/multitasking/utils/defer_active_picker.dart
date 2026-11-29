// lib/multitasking/utils/defer_active_picker.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../database/app_database.dart';

/// Диалог выбора «какой активный объект отложить» при N > 1.
///
/// ✅ ИСПРАВЛЕНО: список объектов обёрнут в Flexible + SingleChildScrollView,
/// чтобы при большом N (30+) можно было прокрутить вниз и выбрать нужный.
/// Раньше был Column без скролла — нижние объекты обрезались.
Future<HobbyObject?> showDeferActivePicker(
  BuildContext context,
  List<HobbyObject> activeObjects,
) async {
  if (activeObjects.isEmpty) return null;
  HapticFeedback.selectionClick();

  if (activeObjects.length == 1) {
    return activeObjects.first;
  }

  return showModalBottomSheet<HobbyObject>(
    context: context,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
    ),
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          const SizedBox(height: 8),
          Container(
            width: 40,
            height: 4,
            decoration: BoxDecoration(
              color: Theme.of(ctx).colorScheme.outlineVariant,
              borderRadius: BorderRadius.circular(2),
            ),
          ),
          const SizedBox(height: 16),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16),
            child: Text(
              'Какой объект отложить?',
              style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
          ),
          const SizedBox(height: 8),
          // ✅ Скроллируемый список: при N > ~10 без него нижние
          // объекты уходят за экран.
          Flexible(
            child: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  ...activeObjects.map(
                    (obj) => ListTile(
                      leading: Text(obj.emoji,
                          style: const TextStyle(fontSize: 28)),
                      title: Text(obj.name),
                      onTap: () => Navigator.pop(ctx, obj),
                    ),
                  ),
                  const SizedBox(height: 8),
                ],
              ),
            ),
          ),
        ],
      ),
    ),
  );
}