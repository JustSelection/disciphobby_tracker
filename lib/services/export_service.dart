// lib/services/export_service.dart
import 'dart:convert';
import 'dart:io';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../database/app_database.dart';
import '../utils/active_period_helper.dart'; // ✅ ДОБАВЛЕНО: для истинной даты начала
import '../utils/elapsed_time_formatter.dart';

/// Сервис для экспорта данных категории в текстовый файл и его отправки (Сцена 7).
class ExportService {
  const ExportService._();

  /// Экспортирует категорию и её объекты в .txt файл и открывает меню "Поделиться".
  static Future<void> exportCategory(Category category, List<HobbyObject> objects) async {
    final buffer = StringBuffer();
    
    // 1. Заголовок отчета
    buffer.writeln('📊 ОТЧЁТ ПО КАТЕГОРИИ: ${category.name.toUpperCase()} ${category.emoji}');
    buffer.writeln('Дата экспорта: ${DateTime.now().toString().substring(0, 16)}');
    buffer.writeln('Всего объектов: ${objects.length}');
    buffer.writeln('=' * 40);
    buffer.writeln();

    // 2. ✅ Группировка по статусам с сортировкой как в UI (см. category_screen.getByStatus).
    // Экспорт получает "сырой" список из БД (createdAt DESC). Сортируем локально,
    // не затрагивая данные и backup_service.
    final active = _sortForExport(
      objects.where((o) => o.status == HobbyObjectStatus.active).toList(),
      HobbyObjectStatus.active,
    );
    final queued = _sortForExport(
      objects.where((o) => o.status == HobbyObjectStatus.queued).toList(),
      HobbyObjectStatus.queued,
    );
    final deferred = _sortForExport(
      objects.where((o) => o.status == HobbyObjectStatus.deferred).toList(),
      HobbyObjectStatus.deferred,
    );
    final completed = _sortForExport(
      objects.where((o) => o.status == HobbyObjectStatus.completed).toList(),
      HobbyObjectStatus.completed,
    );

    if (active.isNotEmpty) {
      buffer.writeln('🔥 АКТИВНЫЕ:');
      for (final obj in active) {
        // ✅ ИСПРАВЛЕНО: истинная дата начала из первого периода активности.
        final trueStart = _trueStartDate(obj);
        buffer.writeln('  • ${obj.emoji} ${obj.name} (с ${_formatDate(trueStart)})');
      }
      buffer.writeln();
    }

    if (queued.isNotEmpty) {
      buffer.writeln('⏳ В ОЧЕРЕДИ:');
      for (final obj in queued) {
        buffer.writeln('  • ${obj.emoji} ${obj.name}');
      }
      buffer.writeln();
    }

    if (deferred.isNotEmpty) {
      buffer.writeln('⏸️ ОТЛОЖЕННЫЕ:');
      for (final obj in deferred) {
        buffer.writeln('  • ${obj.emoji} ${obj.name}');
      }
      buffer.writeln();
    }

    if (completed.isNotEmpty) {
      buffer.writeln('✅ ЗАВЕРШЕННЫЕ:');
      for (final obj in completed) {
        final rating = obj.rating != null ? '⭐ ${obj.rating}/10' : 'без оценки';
        // ✅ ИСПРАВЛЕНО: истинная дата начала (как в summary_stats_widget и
        // completed_preview_widget). Fallback на obj.startDate — для старых
        // данных без activePeriods.
        final trueStart = _trueStartDate(obj);
        final period = trueStart != null && obj.endDate != null
            ? '${_formatDate(trueStart)} — ${_formatDate(obj.endDate)}'
            : 'даты не указаны';
        buffer.writeln('  • ${obj.emoji} ${obj.name} ($period) [$rating]');
        if (obj.reviewText != null && obj.reviewText!.isNotEmpty) {
          buffer.writeln('    Отзыв: ${obj.reviewText}');
        }
      }
      buffer.writeln();
    }

    buffer.writeln('=' * 40);
    buffer.writeln('Создано в Focus Hobby Tracker');

    // 3. Сохранение во временный файл
    final directory = await getTemporaryDirectory();
    final safeName = category.name.replaceAll(RegExp(r'[^a-zA-Zа-яА-Я0-9]'), '_');
    final fileName = 'disciphobby_${safeName}_${DateTime.now().millisecondsSinceEpoch}.txt';
    final file = File('${directory.path}/$fileName');
    
    await file.writeAsString(buffer.toString(), encoding: utf8);

    // 4. Открытие системного меню "Поделиться" (✅ ИСПРАВЛЕНО: новый API share_plus)
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        text: 'Мой прогресс в категории "${category.name}"',
      ),
    );
  }

  /// ✅ НОВОЕ: Сортировка по правилам UI (см. category_screen.getByStatus).
  /// - queued     → createdAt ASC (FIFO: старые сверху)
  /// - completed  → endDate DESC (новые сверху, nulls last)
  /// - остальные  → createdAt DESC (новые сверху)
  static List<HobbyObject> _sortForExport(
    List<HobbyObject> list,
    HobbyObjectStatus status,
  ) {
    if (status == HobbyObjectStatus.completed) {
      list.sort((a, b) =>
          (b.endDate ?? DateTime(0)).compareTo(a.endDate ?? DateTime(0)));
    } else if (status == HobbyObjectStatus.queued) {
      list.sort((a, b) => a.createdAt.compareTo(b.createdAt));
    } else {
      list.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    }
    return list;
  }

  /// ✅ НОВОЕ: Истинная дата начала — как в summary_stats_widget/completed_preview_widget.
  /// Первый период из activePeriods, fallback на obj.startDate для старых данных.
  static DateTime? _trueStartDate(HobbyObject obj) {
    final periods = ActivePeriodHelper.parse(obj.activePeriods);
    return periods.isNotEmpty ? periods.first.start : obj.startDate;
  }

  /// Форматирует дату через существующий утилитный класс.
  static String _formatDate(DateTime? date) {
    if (date == null) return '???';
    return ElapsedTimeFormatter.formatShortDate(date);
  }
}