// lib/analytics/screens/analytics_screen.dart
import 'package:flutter/material.dart';

import '../../database/app_database.dart';
import '../../widgets/stat_card_widget.dart';
import '../models/analytics_snapshot.dart';
import '../services/analytics_service.dart';
import '../widgets/analytics_bar_chart.dart';
import '../widgets/analytics_category_breakdown.dart';

/// Экран «Аналитика» (вход из настроек, см. шаг 11/11).
///
/// ♻️ ПЕРЕИСПОЛЬЗУЕТ:
///  - [AnalyticsService] (шаги 3–4) — источник данных;
///  - [StatCardWidget] (lib/widgets/stat_card_widget.dart) — карточки метрик;
///  - [AnalyticsBarChart] (шаг 6/11) — диаграмма по статусам;
///  - [AnalyticsCategoryBreakdown] (шаг 7/11) — разбивка по категориям.
///
/// 🍬 Пряниковый дизайн: только «что есть», без «что упущено».
/// Ошибка / пустое состояние — мягкие, без назиданий.
///
/// 📐 Заложено на расширение: флаг геймификации — в [AnalyticsService]
/// (B2), UI не изменится. Доп. секции — просто новые виджеты в [_Content].
class AnalyticsScreen extends StatefulWidget {
  final AppDatabase db;

  const AnalyticsScreen({super.key, required this.db});

  @override
  State<AnalyticsScreen> createState() => _AnalyticsScreenState();
}

class _AnalyticsScreenState extends State<AnalyticsScreen> {
  late final AnalyticsService _service;
  late Future<AnalyticsSnapshot> _future;

  @override
  void initState() {
    super.initState();
    _service = AnalyticsService(widget.db);
    _future = _service.load();
  }

  Future<void> _refresh() async {
    final f = _service.load();
    setState(() => _future = f);
    await f;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Аналитика')),
      body: RefreshIndicator(
        onRefresh: _refresh,
        child: FutureBuilder<AnalyticsSnapshot>(
          future: _future,
          builder: (context, snap) {
            // Первичная загрузка — без данных ещё.
            if (snap.connectionState == ConnectionState.waiting &&
                !snap.hasData) {
              return const Center(child: CircularProgressIndicator());
            }
            // Ошибка — мягкое сообщение (без стектрейса).
            if (snap.hasError) {
              return ListView(
                padding: const EdgeInsets.all(24),
                children: const [_ErrorState()],
              );
            }
            // Данные (или дефолт-пустышка, если что-то пошло не так).
            final data = snap.data ?? AnalyticsSnapshot.empty();
            return _Content(snapshot: data);
          },
        ),
      ),
    );
  }
}

/// Основной контент экрана (снимок уже есть).
class _Content extends StatelessWidget {
  final AnalyticsSnapshot snapshot;

  const _Content({required this.snapshot});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // --- Активность (запуски + дни) ---
        const _SectionHeader('Активность'),
        Row(
          children: [
            Expanded(
              child: StatCardWidget(
                label: 'Запусков',
                value: '${snapshot.totalLaunches}',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatCardWidget(
                label: 'Дней с приложением',
                value: '${snapshot.activeDays}',
              ),
            ),
          ],
        ),
        const SizedBox(height: 24),

        // --- Прогресс (объекты / мысли / завершено) ---
        const _SectionHeader('Прогресс'),
        Row(
          children: [
            Expanded(
              child: StatCardWidget(
                label: 'Объектов',
                value: '${snapshot.totalObjects}',
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: StatCardWidget(
                label: 'Мыслей',
                value: '${snapshot.totalNotes}',
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        StatCardWidget(
          label: 'Завершено',
          value: '${snapshot.completedObjects}',
        ),
        const SizedBox(height: 24),

        // --- По статусам (общий бар-чарт) ---
        const _SectionHeader('По статусам'),
        AnalyticsBarChart(
          items: [
            BarChartItem(
                label: 'Завершено', value: snapshot.completedObjects),
            BarChartItem(label: 'Активно', value: snapshot.activeObjects),
            BarChartItem(label: 'Отложено', value: snapshot.deferredObjects),
            BarChartItem(label: 'В очереди', value: snapshot.queuedObjects),
          ],
        ),
        const SizedBox(height: 24),

        // --- По категориям (переиспользуем шаг 7/11) ---
        const _SectionHeader('По категориям'),
        AnalyticsCategoryBreakdown(categories: snapshot.categories),
        const SizedBox(height: 24),

        // --- Служебная подпись снизу ---
        Center(
          child: Text(
            'Обновлено в ${_hhmm(snapshot.capturedAt)}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.outline,
            ),
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }

  /// HH:mm из DateTime — без внешних утилит, минимально.
  String _hhmm(DateTime d) {
    final h = d.hour.toString().padLeft(2, '0');
    final m = d.minute.toString().padLeft(2, '0');
    return '$h:$m';
  }
}

/// Заголовок секции на экране аналитики.
class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader(this.title);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Text(
        title,
        style: theme.textTheme.titleSmall?.copyWith(
          fontWeight: FontWeight.w600,
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

/// Мягкое состояние ошибки (без стектрейса и назиданий).
class _ErrorState extends StatelessWidget {
  const _ErrorState();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Icon(
          Icons.auto_awesome_outlined,
          size: 40,
          color: theme.colorScheme.primary,
        ),
        const SizedBox(height: 12),
        Text(
          'Не получилось обновить аналитику — попробуй ещё раз',
          textAlign: TextAlign.center,
          style: theme.textTheme.bodyMedium?.copyWith(
            color: theme.colorScheme.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}