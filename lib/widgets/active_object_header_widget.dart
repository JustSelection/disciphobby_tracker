// lib/widgets/active_object_header_widget.dart
import 'dart:async';
import 'package:flutter/material.dart';
import '../database/app_database.dart';
import '../utils/active_period_helper.dart';
import '../utils/elapsed_time_formatter.dart';
import 'stat_card_widget.dart';

/// Верхняя часть экрана активного объекта: эмодзи, название, статистика.
///
/// ✅ ИСПРАВЛЕНО: «В процессе» считает СУММУ всех активных периодов
/// (как ActiveObjectFilledBlock), а не только время с startDate.
/// Обновляется раз в минуту через Timer.periodic.
class ActiveObjectHeaderWidget extends StatefulWidget {
  final HobbyObject object;
  final int notesCount;
  final VoidCallback onEmojiTap;
  final VoidCallback onNameTap;

  const ActiveObjectHeaderWidget({
    super.key,
    required this.object,
    required this.notesCount,
    required this.onEmojiTap,
    required this.onNameTap,
  });

  @override
  State<ActiveObjectHeaderWidget> createState() =>
      _ActiveObjectHeaderWidgetState();
}

class _ActiveObjectHeaderWidgetState extends State<ActiveObjectHeaderWidget> {
  Timer? _timer;
  Duration _elapsed = Duration.zero;

  @override
  void initState() {
    super.initState();
    _recalculateElapsed();
    _startTimer();
  }

  @override
  void didUpdateWidget(ActiveObjectHeaderWidget oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.object != widget.object) {
      _recalculateElapsed();
    }
  }

  void _recalculateElapsed() {
    final periods = ActivePeriodHelper.parse(widget.object.activePeriods);
    Duration total;
    if (periods.isEmpty) {
      // Fallback: если истории нет — считаем от startDate.
      final start = widget.object.startDate;
      total = start == null ? Duration.zero : DateTime.now().difference(start);
    } else {
      total = ActivePeriodHelper.calculateTotalActiveTime(periods);
    }
    if (mounted) setState(() => _elapsed = total);
  }

  void _startTimer() {
    _timer?.cancel();
    _timer = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) _recalculateElapsed();
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Column(
        children: [
          GestureDetector(
            onTap: widget.onEmojiTap,
            child: widget.object.emoji.isNotEmpty
                ? Text(
                    widget.object.emoji,
                    style: const TextStyle(fontSize: 120),
                  )
                : Container(
                    width: 120,
                    height: 120,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: theme.colorScheme.outlineVariant,
                        width: 2,
                      ),
                      color: theme.colorScheme.surfaceContainerLow,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.emoji_emotions_outlined,
                          size: 48,
                          color: theme.colorScheme.outline,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Выбрать',
                          style: theme.textTheme.labelSmall?.copyWith(
                            color: theme.colorScheme.outline,
                          ),
                        ),
                      ],
                    ),
                  ),
          ),
          const SizedBox(height: 16),
          GestureDetector(
            onTap: widget.onNameTap,
            child: Text(
              widget.object.name,
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
              ),
              textAlign: TextAlign.center,
            ),
          ),
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: StatCardWidget(
                  label: 'Начало',
                  value: widget.object.startDate != null
                      ? ElapsedTimeFormatter.formatShortDate(widget.object.startDate!)
                      : 'Не указано',
                ),
              ),
              const SizedBox(width: 16),
              Expanded(
                child: StatCardWidget(
                  label: 'В процессе',
                  // ✅ Сумма всех active-периодов (как в основном таймере).
                  value: ElapsedTimeFormatter.formatElapsed(_elapsed),
                ),
              ),
            ],
          ),
          const SizedBox(height: 32),
          Row(
            children: [
              Text(
                'Дневник',
                style: theme.textTheme.titleLarge?.copyWith(
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(width: 8),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: theme.colorScheme.secondaryContainer,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  '${widget.notesCount}',
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: theme.colorScheme.onSecondaryContainer,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
        ],
      ),
    );
 
  }
}