// lib/multitasking/widgets/settings_multitasking_section.dart
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../../main.dart';
import '../../widgets/settings_section_header.dart';
import '../services/multitasking_service.dart';

/// Секция настроек «Многозадачность».
///
/// Тонкий UI по образцу SettingsDataSecuritySection:
/// - SwitchListTile в Container;
/// - onChanged → MultitaskingService.toggle() (диалоги и откат
///   инкапсулированы в сервисе);
/// - результат → snackbar.
///
/// Старый код не затрагивает: флаг читается/пишется через сервис,
/// старого поведения «1 активный» не меняет (это делается в адаптере
/// на этапе интеграции UI).
class SettingsMultitaskingSection extends StatefulWidget {
  const SettingsMultitaskingSection({super.key});

  @override
  State<SettingsMultitaskingSection> createState() =>
      _SettingsMultitaskingSectionState();
}

class _SettingsMultitaskingSectionState
    extends State<SettingsMultitaskingSection> {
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
      setState(() => _enabled = MultitaskingService.isEnabled);
    }
  }

  Future<void> _onToggle(bool value) async {
    if (_isToggling) return;
    HapticFeedback.selectionClick();

    setState(() => _isToggling = true);

    final result = await MultitaskingService.toggle(
      context: context,
      db: db,
    );

    if (!mounted) return;
    setState(() => _isToggling = false);

    if (result == null) {
      // Отмена или ошибка — snackbar нейтральный/ошибочный.
      // Значение _enabled не меняем: сервис сам не переключил флаг.
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Изменение отменено'),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 1),
        ),
      );
      return;
    }

    setState(() => _enabled = result);

    if (result) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Режим многозадачности включён'),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Режим многозадачности выключен, объекты в очереди'),
          behavior: SnackBarBehavior.floating,
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SettingsSectionHeader(
          title: 'Многозадачность',
          icon: Icons.layers_outlined,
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
              Icons.layers_outlined,
              color: _enabled
                  ? theme.colorScheme.primary
                  : theme.colorScheme.outline,
            ),
            title: const Text('Многозадачный режим'),
            subtitle: Text(
              _enabled
                  ? 'До 100 активных и до 100 отложенных объектов. '
                      'Главная цель приложения — концентрация на одном деле — '
                      'нарушена.'
                  : 'Один активный объект. При включении можно будет вести '
                      'несколько дел параллельно.',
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