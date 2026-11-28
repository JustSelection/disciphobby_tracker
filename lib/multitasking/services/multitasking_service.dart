// lib/multitasking/services/multitasking_service.dart
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../../database/app_database.dart';
import '../utils/mode_transition.dart';
import 'multitasking_dialogs.dart';

/// Сервис режима «Многозадачность».
///
/// Хранит флаг в SharedPreferences (как ThemeService) и уведомляет UI
/// через ValueNotifier. В БД флаг НЕ хранится — осознанно:
/// - backup_service не затрагивается;
/// - схема БД не меняется;
/// - при восстановлении бэкапа на новом устройстве режим по умолчанию
///   выключен — безопасный дефолт.
///
/// Публичный API:
///   - load()      — при старте приложения (main.dart)
///   - enabled     — `ValueNotifier<bool>`, UI подписывается
///   - isEnabled   — синхронный геттер
///   - toggle()    — переключение с диалогами и откатом (по образцу
///                   BiometricService.toggleBiometric — опасная логика
///                   инкапсулирована в сервисе, UI лишь дергает switch).
class MultitaskingService {
  MultitaskingService._();

  static const String _prefsKey = 'app_multitasking_enabled';

  /// Реактивный флаг. UI подписывается через ValueListenableBuilder.
  static final ValueNotifier<bool> enabled = ValueNotifier<bool>(false);

  static bool get isEnabled => enabled.value;

  /// Загружает сохранённое значение из SharedPreferences.
  /// Вызывается один раз при старте (в main, до runApp).
  static Future<void> load() async {
    final prefs = await SharedPreferences.getInstance();
    enabled.value = prefs.getBool(_prefsKey) ?? false;
  }

  /// Переключение с диалогами.
  ///
  /// Включение:
  ///   1) диалог-предупреждение (главная цель будет нарушена);
  ///   2) при подтверждении — persist(true).
  ///
  /// Выключение:
  ///   1) dryRun-подсчёт, сколько объектов уйдёт в очередь;
  ///   2) диалог с реальными числами;
  ///   3) при подтверждении — реальный откат ModeTransition.rollback;
  ///   4) persist(false).
  ///
  /// Возвращает:
  ///   true  — включено,
  ///   false — выключено (с откатом),
  ///   null  — отмена пользователем / ошибка.
  static Future<bool?> toggle({
    required BuildContext context,
    required AppDatabase db,
  }) async {
    final current = enabled.value;
    final target = !current;

    if (target) {
      // Включение.
      final confirmed = await MultitaskingDialogs.showEnableWarning(context);
      if (confirmed != true) return null;
      await _persist(true);
      return true;
    }

    // Выключение: сначала считаем без записи.
    final preview = await ModeTransition.rollback(db: db, dryRun: true);
    if (preview == null) {
      // Ошибка чтения — прерываем.
      return null;
    }

    // Диалог с реальными числами. context может быть размонтирован
    // после await выше — проверяем.
    if (!context.mounted) return null;
    final confirmed = await MultitaskingDialogs.showDisableWarning(
      context,
      activeCount: preview.activeMoved,
      deferredCount: preview.deferredMoved,
    );
    if (confirmed != true) return null;

    // Реальный откат.
    final result = await ModeTransition.rollback(db: db, dryRun: false);
    if (result == null) {
      // Откат не удался — не выключаем режим, чтобы не оставить
      // пользователя в неопределённом состоянии.
      return null;
    }

    await _persist(false);
    return false;
  }

  static Future<void> _persist(bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(_prefsKey, value);
    enabled.value = value;
  }
}