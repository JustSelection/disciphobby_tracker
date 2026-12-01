// lib/analytics/gamification/widgets/gamification_settings_section.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../widgets/settings_section_header.dart';
import '../../utils/analytics_snack.dart';
import '../services/gamification_service.dart';

/// Секция настроек «Геймификация».
///
/// ♻️ ПЕРЕИСПОЛЬЗУЕТ ПАТТЕРН `SettingsMultitaskingSection`:
///  - StatefulWidget с локальным [_enabled] + [_isToggling];
///  - `SettingsSectionHeader(title, icon)`;
///  - Container + SwitchListTile (contentPadding: zero);
///  - onChanged → сервис → setState → snackbar.
///
/// ♻️ ПЕРЕИСПОЛЬЗУЕТ:
///  - [SettingsSectionHeader] (lib/widgets/settings_section_header.dart);
///  - [showAnalyticsSnack] (utils/analytics_snack.dart).
///
/// 🍬 Пряниковый тон: включение — «достижения и челлендж дня появятся
/// в аналитике», выключение — «только цифры, без достижений». Никаких
/// «режим экспериментальный, могут быть проблемы».
///
/// 📐 Заложено на расширение (B3):
///  - дополнительные переключатели (например, «Показывать бейджи
///    в dashboard») — ещё одним `SwitchListTile` в этой же карточке;
///  - кастомный заголовок секции — через параметр (по умолчанию
///    «Геймификация»).
class GamificationSettingsSection extends StatefulWidget {
  const GamificationSettingsSection({super.key});

  @override
  State<GamificationSettingsSection> createState() =>
      _GamificationSettingsSectionState();
}

class _GamificationSettingsSectionState
    extends State<GamificationSettingsSection> {
  bool _enabled = false;
  bool _isToggling = false;

  @override
  void initState() {
    super.initState();
    _loadPreferences();
  }

  Future<void> _loadPreferences() async {
    // Сервис мог быть не инициализирован (если main не вызывает load) —
    // тогда просто читаем текущее in-memory значение.
    // Если main уже вызвал load() — значение актуально.
    if (mounted) {
      setState(() => _enabled = GamificationService.isEnabled);
    }
  }

  Future<void> _onToggle(bool value) async {
    if (_isToggling) return;
    HapticFeedback.selectionClick();

    setState(() => _isToggling = true);

    // ✅ GamificationService.toggle — без диалогов и откатов:
    // флаг не трогает БД, переключение безопасное.
    final result = await GamificationService.toggle(value);

    if (!mounted) return;
    setState(() {
      _isToggling = false;
      _enabled = result;
    });

    showAnalyticsSnack(
      context,
      result
          ? 'Геймификация включена — достижения и челлендж дня в аналитике'
          : 'Геймификация выключена — только цифры, без достижений',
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
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
          ),
          child: SwitchListTile(
            contentPadding: EdgeInsets.zero,
            secondary: Icon(
              Icons.emoji_events_outlined,
              color: _enabled
                  ? theme.colorScheme.primary
                  : theme.colorScheme.outline,
            ),
            title: const Text('Достижения и челлендж дня'),
            subtitle: Text(
              _enabled
                  ? 'В аналитике появятся бейджи за прогресс и мягкая '
                      'подсказка на день.'
                  : 'Включите, чтобы видеть вехи прогресса и идею на день — '
                      'без давления и штрафов.',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
            value: _enabled,
            onChanged: _isToggling ? null : _onToggle,
          ),
        ),
      ],
    );
  }
}