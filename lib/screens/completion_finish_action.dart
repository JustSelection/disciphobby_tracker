// lib/screens/completion_finish_action.dart
import 'package:drift/drift.dart' as drift;
import 'package:flutter/foundation.dart';
import '../database/app_database.dart';
import '../utils/active_period_helper.dart';

/// Завершение объекта: закрывает открытый ActivePeriod, ставит
/// status = completed, endDate = now, reviewText, rating.
///
/// Вынесено из completion_flow_screen._finishAndRate (рефакторинг:
/// лимит 180 строк). Логика — байт-в-байт.
Future<void> finishObjectAndRate({
  required AppDatabase db,
  required HobbyObject object,
  required String reviewText,
  required int rating,
}) async {
  final now = DateTime.now();

  final periods = ActivePeriodHelper.parse(object.activePeriods);

  bool foundOpenPeriod = false;
  for (int i = periods.length - 1; i >= 0; i--) {
    if (periods[i].end == null) {
      periods[i] = ActivePeriod(start: periods[i].start, end: now);
      foundOpenPeriod = true;
      break;
    }
  }

  if (!foundOpenPeriod && object.startDate != null) {
    periods.add(ActivePeriod(start: object.startDate!, end: now));
  }

  final newPeriodsJson = ActivePeriodHelper.toJson(periods);

  await (db.update(db.hobbyObjects)..where((t) => t.id.equals(object.id))).write(
    HobbyObjectsCompanion(
      status: drift.Value(HobbyObjectStatus.completed),
      endDate: drift.Value(now),
      reviewText: drift.Value(reviewText),
      rating: drift.Value(rating),
      activePeriods: drift.Value(newPeriodsJson),
      updatedAt: drift.Value(now),
    ),
  );

  debugPrint('✅ [finishObjectAndRate] ${object.name} → completed');
}