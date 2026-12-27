// lib/journal/widgets/journal_settings_section.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../analytics/widgets/beta_badge.dart'; // ✅ переиспользуем бейдж аналитики (ответ №5)
import '../../widgets/settings_section_header.dart';
import '../services/journal_settings_service.dart';

/// Секция настроек «Журнал».
///
/// ✅ Один пункт — «Дополнительные инструменты» (продвинутый режим журнала):
/// тулбар (поиск/сортировка/вид/«Выбрать»), фильтр-чипы, вид «Лента».
///
/// ✅ Дефолт — ВЫКЛЮЧЕНО (стандартный режим, ответ №1):
/// только разделы (свёрнутые по умолчанию) + заметки, максимально
/// минималистично. Пользователь включает по желанию.
///
/// ✅ Переиспользует [BetaBadge] из аналитики (не заводит свой).
///
/// ✅ Реактивность «на лету» (ответ №4):
///  - `SwitchListTile.value` читается из [JournalSettingsService.advancedToolsEnabled]
///    через [ValueListenableBuilder] — UI перестраивается на ЛЮБОЕ
///    изменение флага, в т.ч. внешнее (например, сброс в JournalTabContent).
///  - Локальный [_isToggling] — защита от двойного тапа во время записи
///    в SharedPreferences (как в `GamificationSettingsSection`).
///
/// ♻️ ПЕРЕИСПОЛЬЗУЕТ ПАТТЕРН `GamificationSettingsSection`:
///  - StatefulWidget, `initState` → сервис;
///  - `SettingsSectionHeader(title, icon, trailing: BetaBadge())`;
///  - Container(surfaceContainerLow, radius 16, padding 16) + SwitchListTile;
///  - `HapticFeedback.selectionClick()`.
///
/// 🍬 Тон: включение — «появятся поиск, сортировка, фильтры и вид „Лента“»,
/// выключение — «только разделы и заметки». Без «экспериментально, могут
/// быть проблемы».
class JournalSettingsSection extends StatefulWidget {
  const JournalSettingsSection({super.key});

  @override
  State<JournalSettingsSection> createState() => _JournalSettingsSectionState();
}

class _JournalSettingsSectionState extends State<JournalSettingsSection> {
  /// ✅ Защита от двойного тапа, пока идёт запись в SharedPreferences.
  /// (Тот же приём, что `_isTogglingAchievements` в gamification.)
  bool _isToggling = false;

  @override
  void initState() {
    super.initState();
    // ✅ Идемпотентно: если main() уже вызвал load() — no-op.
    // Если нет — подтянет значение с диска (дефолт `false` — стандартный).
    // Не await: UI перестроится сам через ValueListenableBuilder.
    JournalSettingsService.load();
  }

  /// ✅ Переключает «Дополнительные инструменты».
  /// Сервис обновляет [ValueNotifier] (UI «на лету» во всём приложении)
  /// и пишет в SharedPreferences. Возвращает актуальное значение —
  /// для snackbar’а.
  Future<void> _onToggle(bool value) async {
    if (_isToggling) return;
    HapticFeedback.selectionClick();

    setState(() => _isToggling = true);

    final result = await JournalSettingsService.toggleAdvancedTools(value);

    if (!mounted) return;
    setState(() => _isToggling = false);

    // ✅ Свой snackbar: не тащим зависимость journal → analytics
    // ради одного сообщения (`showAnalyticsSnack` — analytics-only).
    ScaffoldMessenger.of(context)
      ..clearSnackBars()
      ..showSnackBar(
        SnackBar(
          content: Text(
            result
                ? 'Дополнительные инструменты включены — в журнале '
                    'появятся поиск, сортировка, фильтры и вид «Лента»'
                : 'Дополнительные инструменты выключены — только '
                    'разделы и заметки',
          ),
        ),
      );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SettingsSectionHeader(
          title: 'Журнал',
          icon: Icons.menu_book_outlined,
          // ✅ beta-плашка переиспользуется из аналитики (ответ №5).
          trailing: BetaBadge(),
        ),
        const SizedBox(height: 8),
        Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: theme.colorScheme.surfaceContainerLow,
            borderRadius: BorderRadius.circular(16),
          ),
          // ✅ «На лету»: перестраивается на любое изменение флага.
          child: ValueListenableBuilder<bool>(
            valueListenable: JournalSettingsService.advancedToolsEnabled,
            builder: (context, enabled, _) {
              return SwitchListTile(
                contentPadding: EdgeInsets.zero,
                secondary: Icon(
                  Icons.tune_outlined,
                  color: enabled
                      ? theme.colorScheme.primary
                      : theme.colorScheme.outline,
                ),
                title: const Text('Дополнительные инструменты'),
                subtitle: Text(
                  enabled
                      ? 'Поиск, сортировка, фильтры и вид «Лента» в журнале.'
                      : 'Только разделы и заметки — минималистичный вид.',
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: theme.colorScheme.outline,
                  ),
                ),
                value: enabled,
                onChanged: _isToggling ? null : _onToggle,
              );
            },
          ),
        ),
      ],
    );
  }
}