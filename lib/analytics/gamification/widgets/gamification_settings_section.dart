// lib/analytics/gamification/widgets/gamification_settings_section.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../widgets/settings_section_header.dart';
import '../../utils/analytics_snack.dart';
import '../../widgets/beta_badge.dart'; // ✅ beta-бейдж (шаг 1)
import '../services/gamification_service.dart';

/// Секция настроек «Геймификация».
///
/// ✅ FIX (шаг 7): единый переключатель «Достижения и челлендж дня»
/// разделён на ДВА независимых `SwitchListTile` — пользователь может
/// включать их по отдельности. Заголовок получил [BetaBadge].
///
/// ♻️ ПЕРЕИСПОЛЬЗУЕТ ПАТТЕРН `SettingsMultitaskingSection`:
///  - StatefulWidget с локальными [_achievementsEnabled],
///    [_challengeEnabled] + [_isTogglingAchievements],
///    [_isTogglingChallenge];
///  - `SettingsSectionHeader(title, icon, trailing)`;
///  - Container + Column(SwitchListTile, Divider, SwitchListTile);
///  - onChanged → сервис → setState → snackbar.
///
/// ♻️ ПЕРЕИСПОЛЬЗУЕТ:
///  - [SettingsSectionHeader] (lib/widgets/settings_section_header.dart);
///  - [BetaBadge] (lib/analytics/widgets/beta_badge.dart);
///  - [showAnalyticsSnack] (utils/analytics_snack.dart).
///
/// 🍬 Пряниковый тон: включение — «появятся вехи прогресса» /
/// «мягкая подсказка на день», выключение — «только цифры».
/// Никаких «режим экспериментальный, могут быть проблемы».
class GamificationSettingsSection extends StatefulWidget {
  const GamificationSettingsSection({super.key});

  @override
  State<GamificationSettingsSection> createState() =>
      _GamificationSettingsSectionState();
}

class _GamificationSettingsSectionState
    extends State<GamificationSettingsSection> {
  // ✅ FIX: два независимых состояния вместо одного `_enabled`.
  bool _achievementsEnabled = false;
  bool _challengeEnabled = false;
  bool _isTogglingAchievements = false;
  bool _isTogglingChallenge = false;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    // Сервис мог быть не инициализирован (если main не вызывает load) —
    // тогда просто читаем текущее in-memory значение.
    // Если main уже вызвал load() — значения актуальны.
    if (mounted) {
      setState(() {
        _achievementsEnabled = GamificationService.achievementsEnabled.value;
        _challengeEnabled = GamificationService.challengeEnabled.value;
      });
    }
  }

  /// ✅ FIX: отдельный обработчик для «Достижений».
  Future<void> _onToggleAchievements(bool value) async {
    if (_isTogglingAchievements) return;
    HapticFeedback.selectionClick();

    setState(() => _isTogglingAchievements = true);

    final result = await GamificationService.toggleAchievements(value);

    if (!mounted) return;
    setState(() {
      _isTogglingAchievements = false;
      _achievementsEnabled = result;
    });

    showAnalyticsSnack(
      context,
      result
          ? 'Достижения включены — в аналитике появятся вехи прогресса'
          : 'Достижения выключены — только цифры, без вех',
    );
  }

  /// ✅ FIX: отдельный обработчик для «Челленджа дня».
  Future<void> _onToggleChallenge(bool value) async {
    if (_isTogglingChallenge) return;
    HapticFeedback.selectionClick();

    setState(() => _isTogglingChallenge = true);

    final result = await GamificationService.toggleChallenge(value);

    if (!mounted) return;
    setState(() {
      _isTogglingChallenge = false;
      _challengeEnabled = result;
    });

    showAnalyticsSnack(
      context,
      result
          ? 'Челлендж дня включён — мягкая подсказка на день'
          : 'Челлендж дня выключен — только цифры',
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SettingsSectionHeader(
          title: 'Геймификация',
          icon: Icons.emoji_events_outlined,
          trailing: BetaBadge(), // ✅ beta-плашка в заголовке
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            children: [
              // ✅ FIX: пункт «Достижения» — отдельный тумблер.
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: Icon(
                  Icons.emoji_events_outlined,
                  color: _achievementsEnabled
                      ? theme.colorScheme.primary
                      : theme.colorScheme.outline,
                ),
                title: const Text('Достижения'),
                subtitle: Text(
                  _achievementsEnabled
                      ? 'В аналитике появятся бейджи за прогресс.'
                      : 'Включите, чтобы видеть вехи прогресса — без '
                          'давления и штрафов.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.outline,
                  ),
                ),
                value: _achievementsEnabled,
                onChanged: _isTogglingAchievements
                    ? null
                    : _onToggleAchievements,
              ),
              // ✅ Визуальный разделитель между двумя тумблерами.
              const Divider(height: 1),
              // ✅ FIX: пункт «Челлендж дня» — отдельный тумблер.
              SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: Icon(
                  Icons.lightbulb_outline,
                  color: _challengeEnabled
                      ? theme.colorScheme.primary
                      : theme.colorScheme.outline,
                ),
                title: const Text('Челлендж дня'),
                subtitle: Text(
                  _challengeEnabled
                      ? 'Мягкая подсказка на день в аналитике.'
                      : 'Включите, чтобы видеть идею на день — без '
                          'давления и штрафов.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.outline,
                  ),
                ),
                value: _challengeEnabled,
                onChanged:
                    _isTogglingChallenge ? null : _onToggleChallenge,
              ),
            ],
          ),
        ),
      ],
    );
  }
}