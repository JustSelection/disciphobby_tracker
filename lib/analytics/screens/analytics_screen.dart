// lib/analytics/screens/analytics_screen.dart
import 'package:flutter/material.dart';

import '../achievements/models/achievement.dart';            // ✅ FIXED: было ../../achievements/
import '../achievements/widgets/achievement_card.dart';     // ✅ FIXED
import '../challenges/widgets/challenge_card.dart';         // ✅ FIXED
import '../../database/app_database.dart';                  // ok (файл в lib/database/)
import '../gamification/services/gamification_service.dart';// ✅ FIXED
import '../utils/date_format.dart';                         // ✅ FIXED
import '../../widgets/stat_card_widget.dart';               // ok (файл в lib/widgets/)
import '../models/analytics_snapshot.dart';                 // ok (файл в lib/analytics/models/)
import '../services/analytics_service.dart';                // ok (файл в lib/analytics/services/)
import '../widgets/analytics_bar_chart.dart';               // ok
import '../widgets/analytics_category_breakdown.dart';      // ok
import '../widgets/analytics_error_state.dart';             // ok
import '../widgets/analytics_section_header.dart';          // ok

/// Экран «Аналитика» (вход из настроек).
///
/// ✅ FIX (шаг 8):
///  - «Запусков» убран визуально (поле `totalLaunches` в
///    [AnalyticsSnapshot] оставлено — механика `LaunchTrackerService`
///    не тронута, на будущее);
///  - «Дней с приложением» растянуто на всю ширину;
///  - «Челлендж дня» и «Достижения» показываются по ДВУМ независимым
///    флагам ([GamificationService.challengeEnabled] /
///    [GamificationService.achievementsEnabled]) — отдельно друг от друга.
///
/// ♻️ ПЕРЕИСПОЛЬЗУЕТ:
///  - [AnalyticsService] — источник данных;
///  - [StatCardWidget] (lib/widgets/stat_card_widget.dart) — карточки метрик;
///  - [AnalyticsBarChart] — диаграмма по статусам;
///  - [AnalyticsCategoryBreakdown] — разбивка по категориям;
///  - [AnalyticsSectionHeader] / [AnalyticsErrorState] —通用 части экрана;
///  - [formatTime] (utils/date_format.dart) — подпись «обновлено в HH:mm»;
///  - [GamificationService] + [ChallengeCard] + [AchievementCard] — блоки
///    геймификации (видны по своим флагам).
///
/// 🍬 Пряниковый дизайн: только «что есть», без «что упущено».
/// Ошибка / пустое состояние — мягкие, без назиданий.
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
    _future = _load();
  }

  /// Загрузка снимка + (если включены «Достижения») фиксация дат новых
  /// открытых вех в SharedPreferences. refreshAchievements идемпотентен —
  /// не перезаписывает существующие даты.
  ///
  /// ✅ FIX: проверяем именно `achievementsEnabled` (вехи относятся
  /// к достижениям), а не агрегат «включён хоть один блок».
  Future<AnalyticsSnapshot> _load() async {
    final snap = await _service.load();
    if (GamificationService.achievementsEnabled.value) {
      await GamificationService.refreshAchievements(snap);
    }
    return snap;
  }

  Future<void> _refresh() async {
    final f = _load();
    setState(() => _future = f);
    await f;
  }

  @override
  Widget build(BuildContext context) {
    // ✅ FIX: два независимых флага вместо одного агрегата — экран
    // перестраивается при переключении любого из них в настройках.
    return Scaffold(
      appBar: AppBar(title: const Text('Аналитика')),
      body: ListenableBuilder(
        listenable: Listenable.merge([
          GamificationService.achievementsEnabled,
          GamificationService.challengeEnabled,
        ]),
        builder: (context, _) {
          return RefreshIndicator(
            onRefresh: _refresh,
            child: FutureBuilder<AnalyticsSnapshot>(
              future: _future,
              builder: (context, snap) {
                if (snap.connectionState == ConnectionState.waiting &&
                    !snap.hasData) {
                  return const Center(child: CircularProgressIndicator());
                }
                if (snap.hasError) {
                  return ListView(
                    padding: const EdgeInsets.all(24),
                    children: const [AnalyticsErrorState()],
                  );
                }
                final data = snap.data ?? AnalyticsSnapshot.empty();
                return _Content(
                  snapshot: data,
                  showAchievements:
                      GamificationService.achievementsEnabled.value,
                  showChallenge:
                      GamificationService.challengeEnabled.value,
                );
              },
            ),
          );
        },
      ),
    );
  }
}

/// Основной контент экрана (снимок уже есть).
class _Content extends StatelessWidget {
  final AnalyticsSnapshot snapshot;
  // ✅ FIX: два независимых флага вместо одного showGamification.
  final bool showAchievements;
  final bool showChallenge;

  const _Content({
    required this.snapshot,
    required this.showAchievements,
    required this.showChallenge,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        // ✅ FIX: «Челлендж дня» показывается по своему флагу.
        if (showChallenge) ...[
          const AnalyticsSectionHeader('Челлендж дня'),
          ChallengeCard(challenge: GamificationService.todayChallenge()),
          const SizedBox(height: 24),
        ],

        // --- Активность (только «Дней с приложением», на всю ширину) ---
        const AnalyticsSectionHeader('Активность'),
        // ✅ FIX: «Запусков» убран визуально (поле totalLaunches
        // сохранено в snapshot — механика LaunchTrackerService жива).
        StatCardWidget(
          label: 'Дней с приложением',
          value: '${snapshot.activeDays}',
        ),
        const SizedBox(height: 24),

        // --- Прогресс (объекты / мысли / завершено) ---
        const AnalyticsSectionHeader('Прогресс'),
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
        const AnalyticsSectionHeader('По статусам'),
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

        // --- По категориям ---
        const AnalyticsSectionHeader('По категориям'),
        AnalyticsCategoryBreakdown(categories: snapshot.categories),

        // ✅ FIX: «Достижения» показываются по своему флагу (независимо
        // от «Челленджа дня»).
        if (showAchievements) ...[
          const SizedBox(height: 24),
          const AnalyticsSectionHeader('Достижения'),
          _AchievementsList(snapshot: snapshot),
        ],
        const SizedBox(height: 24),

        // --- Служебная подпись снизу ---
        Center(
          child: Text(
            'Обновлено в ${formatTime(snapshot.capturedAt)}',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.outline,
            ),
          ),
        ),
        const SizedBox(height: 8),
      ],
    );
  }
}

/// Список достижений — асинхронная загрузка состояний из сервиса.
class _AchievementsList extends StatelessWidget {
  final AnalyticsSnapshot snapshot;

  const _AchievementsList({required this.snapshot});

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<Map<String, AchievementState>>(
      future: GamificationService.achievementStates(snapshot),
      builder: (context, snap) {
        if (!snap.hasData) {
          return const Padding(
            padding: EdgeInsets.symmetric(vertical: 16),
            child: Center(child: CircularProgressIndicator()),
          );
        }
        final states = snap.data!;
        return Column(
          children: [
            for (var i = 0; i < kAchievements.length; i++) ...[
              AchievementCard(state: states[kAchievements[i].id]!),
              if (i != kAchievements.length - 1) const SizedBox(height: 8),
            ],
          ],
        );
      },
    );
  }
}