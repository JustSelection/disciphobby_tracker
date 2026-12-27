// lib/services/export/export_report_builder.dart
import '../../database/app_database.dart';
import '../../utils/active_period_helper.dart';
import '../../utils/elapsed_time_formatter.dart';
import 'export_object_writer.dart';

/// ✅ НОВОЕ: сборка текста отчёта по категории.
///
/// Логика перенесена из `export_service.dart` **байт-в-байт** (header,
/// статусы active/queued/deferred/completed, footer, `_sortForExport`,
/// `_trueStartDate`, `_formatDate`).
///
/// ✅ ИЗМЕНЕНО (переделка форматирования): секции «Мысли из дневника» и
/// «Журнал» больше НЕ вставляются в конец отчёта — они **вложены под
/// каждым объектом** (в его статусном разделе). Объект упоминается один
/// раз (без дублей). Данные грузятся один раз через `loadDetailsData`.
///
/// ✅ Иерархия (симметрично, +2 пробела на уровень):
/// ```
/// 🔥 АКТИВНЫЕ:                   — 0
///   • 📚 Книга (с 01.01.2024)    — 2, объект
///     📝 Мысли:                  — 4, свойство объекта
///       • [дата] текст           — 6, содержимое
///     📓 Журнал:                 — 4, свойство объекта
///       📁 📋 План:              — 6, раздел журнала
///         ☐ Задача               — 8, заметка
/// ```
///
/// ✅ Пустая строка между объектами — **только** если у объекта были
/// подразделы (`hasDetails == true`) и это не последний объект в блоке
/// (визуальная граница между «богатыми» объектами; «бедные» идут плотно).
///
/// ✅ При `includeNotes=false`/`includeJournal=false` (дефолт) — текст
/// **байт-в-байт** как в оригинале `exportCategory`.
///
/// [db] нужен только для запроса заметок/журнала. Если флаг включён, а
/// `db == null` — секции молча пропускаются (безопасно).
Future<String> buildCategoryReport({
  required Category category,
  required List<HobbyObject> objects,
  AppDatabase? db,
  bool includeNotes = false,
  bool includeJournal = false,
}) async {
  final buffer = StringBuffer();

  // 1. Заголовок отчёта (байт-в-байт из export_service).
  buffer.writeln(
      '📊 ОТЧЁТ ПО КАТЕГОРИИ: ${category.name.toUpperCase()} ${category.emoji}');
  buffer.writeln(
      'Дата экспорта: ${DateTime.now().toString().substring(0, 16)}');
  buffer.writeln('Всего объектов: ${objects.length}');
  buffer.writeln('=' * 40);
  buffer.writeln();

  // 2. Группировка по статусам с сортировкой как в UI.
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

  // ✅ ИЗМЕНЕНО: данные для вложенных секций грузим ОДИН раз.
  // При флагах выкл — `DetailsData.empty`, БД не трогаем.
  final data = await loadDetailsData(
    db: db,
    objects: objects,
    includeNotes: includeNotes,
    includeJournal: includeJournal,
  );

  // 3. Блоки по статусам — цикл через `writeObjectWithDetails`.
  //    В каждом блоке: объект + (отзыв) + (мысли) + (журнал) → пустая
  //    строка, если были подразделы и не последний объект.
  if (active.isNotEmpty) {
    buffer.writeln('🔥 АКТИВНЫЕ:');
    for (var i = 0; i < active.length; i++) {
      final obj = active[i];
      final trueStart = _trueStartDate(obj);
      final hasDetails = writeObjectWithDetails(
        buffer: buffer,
        objectLine:
            '  • ${obj.emoji} ${obj.name} (с ${_formatDate(trueStart)})',
        reviewLine: null, // у активных отзыва нет
        objId: obj.id,
        data: data,
        includeNotes: includeNotes,
        includeJournal: includeJournal,
      );
      // ✅ Пустая строка — если были подразделы и не последний объект.
      if (hasDetails && i < active.length - 1) buffer.writeln();
    }
    buffer.writeln();
  }

  if (queued.isNotEmpty) {
    buffer.writeln('⏳ В ОЧЕРЕДИ:');
    for (var i = 0; i < queued.length; i++) {
      final obj = queued[i];
      final hasDetails = writeObjectWithDetails(
        buffer: buffer,
        objectLine: '  • ${obj.emoji} ${obj.name}',
        reviewLine: null,
        objId: obj.id,
        data: data,
        includeNotes: includeNotes,
        includeJournal: includeJournal,
      );
      if (hasDetails && i < queued.length - 1) buffer.writeln();
    }
    buffer.writeln();
  }

  if (deferred.isNotEmpty) {
    buffer.writeln('⏸️ ОТЛОЖЕННЫЕ:');
    for (var i = 0; i < deferred.length; i++) {
      final obj = deferred[i];
      final hasDetails = writeObjectWithDetails(
        buffer: buffer,
        objectLine: '  • ${obj.emoji} ${obj.name}',
        reviewLine: null,
        objId: obj.id,
        data: data,
        includeNotes: includeNotes,
        includeJournal: includeJournal,
      );
      if (hasDetails && i < deferred.length - 1) buffer.writeln();
    }
    buffer.writeln();
  }

  if (completed.isNotEmpty) {
    buffer.writeln('✅ ЗАВЕРШЕННЫЕ:');
    for (var i = 0; i < completed.length; i++) {
      final obj = completed[i];
      final rating = obj.rating != null ? '⭐ ${obj.rating}/10' : 'без оценки';
      final trueStart = _trueStartDate(obj);
      final period = trueStart != null && obj.endDate != null
          ? '${_formatDate(trueStart)} — ${_formatDate(obj.endDate)}'
          : 'даты не указаны';
      // ✅ Отзыв — как в оригинале (4 пробела, «Отзыв: ...»). Передаём
      // в writer как готовую строку (или null, если пусто).
      final reviewLine = (obj.reviewText != null &&
              obj.reviewText!.isNotEmpty)
          ? '    Отзыв: ${obj.reviewText}'
          : null;
      final hasDetails = writeObjectWithDetails(
        buffer: buffer,
        objectLine:
            '  • ${obj.emoji} ${obj.name} ($period) [$rating]',
        reviewLine: reviewLine,
        objId: obj.id,
        data: data,
        includeNotes: includeNotes,
        includeJournal: includeJournal,
      );
      if (hasDetails && i < completed.length - 1) buffer.writeln();
    }
    buffer.writeln();
  }

  // 4. Footer (байт-в-байт из export_service).
  buffer.writeln('=' * 40);
  buffer.writeln('Создано в Focus Hobby Tracker');

  return buffer.toString();
}

// ---------- Хелперы (перенесены из export_service, байт-в-байт) ----------

/// ✅ НОВОЕ: Сортировка по правилам UI (см. category_screen.getByStatus).
/// - queued     → createdAt ASC (FIFO: старые сверху)
/// - completed  → endDate DESC (новые сверху, nulls last)
/// - остальные  → createdAt DESC (новые сверху)
List<HobbyObject> _sortForExport(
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
DateTime? _trueStartDate(HobbyObject obj) {
  final periods = ActivePeriodHelper.parse(obj.activePeriods);
  return periods.isNotEmpty ? periods.first.start : obj.startDate;
}

/// Форматирует дату через существующий утилитный класс.
String _formatDate(DateTime? date) {
  if (date == null) return '???';
  return ElapsedTimeFormatter.formatShortDate(date);
}