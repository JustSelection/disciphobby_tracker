// lib/widgets/queue_object_info_dialog.dart
import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../database/app_database.dart';
import '../main.dart';
import '../multitasking/models/multitasking_limits.dart';
import '../multitasking/services/multitasking_service.dart';
import '../utils/active_period_helper.dart';

/// ✅ ВЫНЕСЕНО из queue_card_widget.dart (план дробления).
/// Диалог-просмотр объекта в очереди + кнопка «Сделать активным».
///
/// Параметры:
///   - context        — BuildContext для показа диалога;
///   - object         — объект из очереди (для имени, эмодзи, activePeriods);
///   - onDataChanged  — колбэк после успешной активации (обновит очередь).
///
/// Логика байт-в-байт:
///   - лимит активных: isMultitasking ? 100 : 1 (per-category);
///   - активация по паттерну active_object_block._onChooseFromQueue:
///     открытие нового ActivePeriod, status=active, startDate=absent,
///     если уже был (сохраняем дату ПЕРВОЙ активации для архива/экспорта);
///   - SnackBar «Объект перемещён в активные» (floating, 2 сек, с
///     clearSnackBars, как в deferred_slot_widget).
Future<void> showQueueObjectInfoDialog({
  required BuildContext context,
  required HobbyObject object,
  required VoidCallback onDataChanged,
}) async {
  HapticFeedback.selectionClick();

  // Лимит активных: в multitasking — MultitaskingLimits.maxActiveObjects,
  // в стандартном режиме — 1 (как и во всём проекте: см. защиту в
  // deferred_slot_widget и completion_flow_screen).
  final isMultitasking = MultitaskingService.isEnabled;
  final limit = isMultitasking ? MultitaskingLimits.maxActiveObjects : 1;

  final activeCount = await _countActiveInCategory(object.categoryId);
  if (!context.mounted) return;

  final canActivate = activeCount < limit;

  await showDialog<void>(
    context: context,
    builder: (ctx) => AlertDialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(object.emoji, style: const TextStyle(fontSize: 64)),
          const SizedBox(height: 16),
          Text(
            object.name,
            style: Theme.of(ctx).textTheme.titleLarge?.copyWith(fontWeight: FontWeight.bold),
            textAlign: TextAlign.center,
            maxLines: 3,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 8),
          Text('В очереди на выполнение',
              style: Theme.of(ctx).textTheme.bodyMedium?.copyWith(color: Theme.of(ctx).colorScheme.outline)),
        ],
      ),
      actions: [
        // ✅ Кнопка «Сделать активным».
        // disabled — если лимит достигнут (1 в стандартном, 100 в multitasking).
        TextButton(
          onPressed: canActivate
              ? () => _confirmActivate(
                    dialogContext: ctx,
                    object: object,
                    onDataChanged: onDataChanged,
                  )
              : null,
          child: const Text('Сделать активным'),
        ),
        // Байт-в-байт: старая кнопка «Понятно».
        TextButton(onPressed: () => Navigator.pop(ctx), child: const Text('Понятно')),
      ],
    ),
  );
}

/// ✅ Количество активных в категории объекта.
/// selectOnly + count — без загрузки строк, без схемы/репо/бэкапа.
Future<int> _countActiveInCategory(int categoryId) async {
  final count = db.hobbyObjects.id.count();
  final query = db.selectOnly(db.hobbyObjects)
    ..addColumns([count])
    ..where(db.hobbyObjects.categoryId.equals(categoryId) &
        db.hobbyObjects.status.equalsValue(HobbyObjectStatus.active));
  final row = await query.getSingle();
  return row.read(count) ?? 0;
}

/// ✅ Подтверждение + активация.
/// Активация — 1-в-1 по паттерну active_object_block._onChooseFromQueue:
/// открываем новый ActivePeriod, status=active, startDate только если null
/// (сохраняем дату ПЕРВОЙ активации для архива/экспорта).
Future<void> _confirmActivate({
  required BuildContext dialogContext,
  required HobbyObject object,
  required VoidCallback onDataChanged,
}) async {
  final confirmed = await showDialog<bool>(
    context: dialogContext,
    builder: (c) => AlertDialog(
      title: const Text('Вы уверены?'),
      content: Text('Объект «${object.name}» станет активным.'),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(c, false),
          child: const Text('Не добавлять'),
        ),
        FilledButton(
          onPressed: () => Navigator.pop(c, true),
          child: const Text('Добавить'),
        ),
      ],
    ),
  );

  if (confirmed != true || !dialogContext.mounted) return;

  // Закрываем диалог-просмотр перед записью в БД.
  Navigator.pop(dialogContext);

  HapticFeedback.mediumImpact();
  final now = DateTime.now();
  final periods = ActivePeriodHelper.parse(object.activePeriods);
  periods.add(ActivePeriod(start: now, end: null));
  final updatedPeriodsJson = ActivePeriodHelper.toJson(periods);

  await (db.update(db.hobbyObjects)..where((t) => t.id.equals(object.id))).write(
    HobbyObjectsCompanion(
      status: drift.Value(HobbyObjectStatus.active),
      // startDate: только если null (старые данные). Иначе absent —
      // сохраняем дату первой активации.
      startDate: object.startDate == null
          ? drift.Value(now)
          : const drift.Value.absent(),
      activePeriods: drift.Value(updatedPeriodsJson),
      updatedAt: drift.Value(now),
    ),
  );

  // Обновляем список (очередь перестроится, карточка уйдёт).
  onDataChanged();

  // ✅ SnackBar — как в deferred_slot_widget (текст переиспользован).
  if (dialogContext.mounted) {
    final messenger = ScaffoldMessenger.of(dialogContext);
    messenger.clearSnackBars();
    messenger.showSnackBar(
      const SnackBar(
        content: Text('Объект перемещён в активные'),
        behavior: SnackBarBehavior.floating,
        duration: Duration(seconds: 2),
      ),
    );
  }
}