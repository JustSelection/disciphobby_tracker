// lib/screens/settings_screen.dart
import 'package:flutter/material.dart';
import '../analytics/widgets/analytics_settings_section.dart';                 // ✅ NEW (трек B)
import '../analytics/gamification/widgets/gamification_settings_section.dart'; // ✅ NEW: секция «Геймификация»
import '../database/app_database.dart';                                        // ✅ NEW: тип AppDatabase (трек B)
import '../main.dart' as app_main;                                             // ✅ NEW: глобальный db (fallback, трек B)
import '../journal/widgets/journal_settings_section.dart';                     // ✅ NEW: секция «Журнал»
import '../widgets/settings_appearance_section.dart';
import '../widgets/settings_data_security_section.dart';
import '../multitasking/widgets/settings_multitasking_section.dart';

/// Экран настроек приложения (Сцена 7).
/// Является чистой оболочкой, делегирующей всю логику и состояние модульным виджетам.
///
/// ✅ NEW: принимает опциональный [db]. Если не передан — используется
/// глобальный `db` из `main.dart` (fallback). Обратная совместимость:
/// старые вызовы `SettingsScreen()` продолжают компилироваться.
///
/// Зачем параметр, если есть глобальный: изоляция слоёв — в будущем
/// (тесты, multi-instance) можно передать конкретную БД без правки
/// вызывающего кода.
class SettingsScreen extends StatelessWidget {
  final AppDatabase? db;

  const SettingsScreen({super.key, this.db});

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    // ✅ Fallback: если явный db не передан — берём глобальный из main.
    // К моменту build он гарантированно инициализирован (main() до runApp).
    final analyticsDb = db ?? app_main.db;

    return Scaffold(
      appBar: AppBar(title: const Text('Настройки')),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          const SettingsAppearanceSection(),
          const SizedBox(height: 24),
          const SettingsMultitaskingSection(),
          const SizedBox(height: 24),
          // ✅ NEW (B2): секция «Геймификация». Флаг в SharedPreferences,
          // БД не нужна — сервис читает/пишет сам.
          const GamificationSettingsSection(),
          const SizedBox(height: 24),
          // ✅ NEW: секция «Журнал» — «Дополнительные инструменты» (beta).
          // Флаг в SharedPreferences, БД не нужна — сервис читает/пишет сам.
          const JournalSettingsSection(),
          const SizedBox(height: 24),
          // ✅ NEW (трек B): секция «Аналитика». db передаём явно —
          // изоляция фичи сохранена (аналитика не тянет глобал напрямую).
          AnalyticsSettingsSection(db: analyticsDb),
          const SizedBox(height: 24),
          const SettingsDataSecuritySection(),
          const SizedBox(height: 32),
          Center(
            child: Text(
              'Focus Hobby Tracker v1.0.0',
              style: theme.textTheme.bodySmall?.copyWith(
                color: theme.colorScheme.outline,
              ),
            ),
          ),
        ],
      ),
    );
  }
}