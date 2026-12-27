// lib/services/export_service.dart
import 'dart:convert';
import 'dart:io';
import 'package:flutter/services.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';
import '../database/app_database.dart';
import 'export/export_report_builder.dart';

/// Сервис для экспорта данных категории в текстовый файл и его отправки (Сцена 7).
///
/// ✅ ИЗМЕНЕНО (3/5): сборка текста отчёта вынесена в `buildCategoryReport`
/// (`export/export_report_builder.dart`). `exportCategory` стал тонким
/// (вызов билдера → файл → SharePlus). Хелперы `_sortForExport`,
/// `_trueStartDate`, `_formatDate` переехали в билдер.
///
/// ✅ НОВОЕ (3/5):
///  - `exportCategory` принимает опциональные `db`, `includeNotes`,
///    `includeJournal`. Обратная совместимость: старые вызовы
///    `exportCategory(cat, objs)` дают **байт-в-байт** тот же отчёт.
///  - `copyCategoryReportToClipboard` — тот же отчёт, но в буфер обмена
///    (без файла и Share). Для кнопки «Копировать».
class ExportService {
  const ExportService._();

  /// Экспортирует категорию и её объекты в .txt файл и открывает меню "Поделиться".
  ///
  /// ✅ ИЗМЕНЕНО (3/5): сигнатура — добавлены опциональные параметры
  /// `db`, `includeNotes`, `includeJournal`. При дефолтах (`false`/`null`)
  /// отчёт **байт-в-байт** как раньше (без секций мыслей/журнала).
  static Future<void> exportCategory(
    Category category,
    List<HobbyObject> objects, {
    AppDatabase? db,
    bool includeNotes = false,
    bool includeJournal = false,
  }) async {
    // 1. Сборка текста (вся логика — в билдере; см. export_report_builder).
    final text = await buildCategoryReport(
      category: category,
      objects: objects,
      db: db,
      includeNotes: includeNotes,
      includeJournal: includeJournal,
    );

    // 2. Сохранение во временный файл (байт-в-байт как раньше).
    final directory = await getTemporaryDirectory();
    final safeName =
        category.name.replaceAll(RegExp(r'[^a-zA-Zа-яА-Я0-9]'), '_');
    final fileName =
        'disciphobby_${safeName}_${DateTime.now().millisecondsSinceEpoch}.txt';
    final file = File('${directory.path}/$fileName');

    await file.writeAsString(text, encoding: utf8);

    // 3. Системное меню "Поделиться" (байт-в-байт как раньше).
    await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path)],
        text: 'Мой прогресс в категории "${category.name}"',
      ),
    );
  }

  /// ✅ НОВОЕ (3/5): копирует тот же отчёт в буфер обмена (без файла
  /// и без Share). Для кнопки «Копировать» в диалоге экспорта.
  ///
  /// Текст — **байт-в-байт** тот же, что у [exportCategory] (тот же
  /// `buildCategoryReport` с теми же флагами).
  static Future<void> copyCategoryReportToClipboard(
    Category category,
    List<HobbyObject> objects, {
    AppDatabase? db,
    bool includeNotes = false,
    bool includeJournal = false,
  }) async {
    final text = await buildCategoryReport(
      category: category,
      objects: objects,
      db: db,
      includeNotes: includeNotes,
      includeJournal: includeJournal,
    );
    await Clipboard.setData(ClipboardData(text: text));
  }
}