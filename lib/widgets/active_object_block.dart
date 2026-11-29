// lib/widgets/active_object_block.dart
import 'package:drift/drift.dart' as drift;
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../database/app_database.dart';
import '../main.dart';
import '../multitasking/integration/active_block_adapter.dart';
import '../repositories/hobby_object_repository.dart';
import '../screens/active_object_screen.dart';
import '../screens/completion_flow_screen.dart';
import '../utils/active_period_helper.dart';

/// Обёртка активного блока, выбирающая между пустым и заполненным состоянием.
/// Делегирует отрисовку ActiveBlockAdapter, который учитывает режим
/// «Многозадачность» (MultitaskingService.isEnabled).
class ActiveObjectBlock extends StatelessWidget {
  final List<HobbyObject> activeObjects;
  final int categoryId;
  final VoidCallback onObjectChanged;

  const ActiveObjectBlock({
    super.key,
    required this.activeObjects,
    required this.categoryId,
    required this.onObjectChanged,
  });

  Future<void> _onTapObject(BuildContext context, HobbyObject object) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => ActiveObjectScreen(object: object),
      ),
    );

    onObjectChanged();
  }

  Future<void> _onFinishObject(BuildContext context, HobbyObject object) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CompletionFlowScreen(
          object: object,
          onCompleted: onObjectChanged,
        ),
      ),
    );

    onObjectChanged();
  }

  Future<void> _onChooseFromQueue(BuildContext context) async {
    HapticFeedback.selectionClick();
    final repo = HobbyObjectRepository(db);
    final queued = await repo.getObjectsByStatus(categoryId, HobbyObjectStatus.queued);

    // Согласуем порядок с экраном категории и шагом выбора completion-флоу:
    // очередь FIFO (старые сверху, новые в конце). Репозиторий отдаёт DESC;
    // локальная сортировка не затрагивает данные и backup_service.
    queued.sort((a, b) => a.createdAt.compareTo(b.createdAt));

    if (queued.isEmpty) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Очередь пуста. Добавьте новые объекты.')),
        );
      }
      return;
    }

    if (!context.mounted) return;
    final chosen = await showModalBottomSheet<HobbyObject>(
      context: context,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (ctx) => ListView.builder(
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: queued.length,
        itemBuilder: (ctx, i) {
          final obj = queued[i];
          return ListTile(
            leading: Text(obj.emoji, style: const TextStyle(fontSize: 28)),
            title: Text(obj.name),
            onTap: () => Navigator.pop(ctx, obj),
          );
        },
      ),
    );

    if (chosen != null && context.mounted) {
      HapticFeedback.mediumImpact();
      final now = DateTime.now();

      // ✅ Открываем новый ActivePeriod при возврате из очереди в активные.
      // Без этого calculateTotalActiveTime не учитывает время после возврата
      // (таймер «замирает» на сумме до ухода в очередь).
      final periods = ActivePeriodHelper.parse(chosen.activePeriods);
      periods.add(ActivePeriod(start: now, end: null));
      final updatedPeriodsJson = ActivePeriodHelper.toJson(periods);

      await (db.update(db.hobbyObjects)..where((t) => t.id.equals(chosen.id))).write(
        HobbyObjectsCompanion(
          status: drift.Value(HobbyObjectStatus.active),
          // ✅ startDate НЕ перезаписываем — сохраняем оригинальную дату
          // первой активации. Она используется в архиве, экспорте и
          // заголовке активного объекта. Для таймера достаточно
          // activePeriods (уже открыт новый). Если startDate == null
          // (старые данные) — ставим now.
          startDate: chosen.startDate == null
              ? drift.Value(now)
              : const drift.Value.absent(),
          activePeriods: drift.Value(updatedPeriodsJson),
          updatedAt: drift.Value(now),
        ),
      );
      onObjectChanged();
    }
  }

  @override
  Widget build(BuildContext context) {
    return ActiveBlockAdapter(
      activeObjects: activeObjects,
      onTapObject: (object) => _onTapObject(context, object),
      onFinishObject: (object) => _onFinishObject(context, object),
      onChooseFromQueue: () => _onChooseFromQueue(context),
      onAddActive: () => _onChooseFromQueue(context),
    );
  }
}