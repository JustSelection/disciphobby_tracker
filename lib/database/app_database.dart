// lib/database/app_database.dart
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:path_provider/path_provider.dart';
import 'package:path/path.dart' as p;
import 'dart:io';

part 'app_database.g.dart';

enum HobbyObjectStatus { queued, active, deferred, completed }

/// ✅ НОВОЕ: тип заметки Журнала.
/// fact — справочная информация (живёт вечно),
/// task — действие с чекбоксом (попадает в «Продолжить»).
enum JournalNoteType { fact, task }

class Categories extends Table {
  IntColumn get id => integer().autoIncrement()();
  TextColumn get name => text()();
  TextColumn get emoji => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  // ✅ НОВОЕ (миграция 3 → 4): пользовательский порядок в сетке (drag-reorder).
  // Дефолт 0 — для новых категорий (создаются с order = 0 → сортировка
  // `order ASC, createdAt DESC` ставит их сверху — как раньше). После drag
  // перезаписывается (0, 1, 2, …). Backfill не нужен: у всех после миграции
  // order = 0 → порядок по createdAt DESC (как сейчас).
  IntColumn get order => integer().withDefault(const Constant(0))();
}

class HobbyObjects extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get categoryId => integer()();

  IntColumn get status => intEnum<HobbyObjectStatus>()
      .withDefault(Constant(HobbyObjectStatus.queued.index))();

  TextColumn get name => text()();
  TextColumn get emoji => text()();
  DateTimeColumn get startDate => dateTime().nullable()();
  DateTimeColumn get endDate => dateTime().nullable()();
  TextColumn get reviewText => text().nullable()();
  IntColumn get rating => integer().nullable()();

  // ✅ НОВОЕ: Хранит JSON-массив периодов активности для точного подсчета времени
  TextColumn get activePeriods => text().nullable()();

  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

class Notes extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get objectId => integer()();
  TextColumn get content => text()();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

/// ✅ НОВОЕ: Разделы Журнала (картотека). Принадлежат объекту.
/// «Входящие» — обычный раздел, создаётся автоматически при необходимости
/// (см. JournalRepository.ensureInbox) — не отдельная сущность в БД.
class JournalSections extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get objectId => integer()();
  TextColumn get name => text()();
  TextColumn get emoji => text().withDefault(const Constant('📁'))();
  /// Индекс в палитре из 8 цветов (см. journal_constants.dart).
  IntColumn get colorIndex => integer().withDefault(const Constant(0))();
  /// Пользовательский порядок разделов (стрелки ↑↓ в редакторе).
  IntColumn get order => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

/// ✅ НОВОЕ: Заметки Журнала (факт или задача). Принадлежат объекту.
/// Инвариант: заметка живёт в объекте навсегда; архив — только режим
/// отображения, не миграция данных (см. спеку, разд. 15).
class JournalNotes extends Table {
  IntColumn get id => integer().autoIncrement()();
  IntColumn get objectId => integer()();
  /// Всегда указывает на раздел; «Входящие» создаётся автоматически.
  IntColumn get sectionId => integer()();
  IntColumn get type => intEnum<JournalNoteType>()
      .withDefault(Constant(JournalNoteType.fact.index))();
  /// Заголовок опционален (плейсхолдер «Заголовок (необязательно)»).
  TextColumn get title => text().nullable()();
  /// Тело — единственное обязательное поле.
  TextColumn get body => text()();
  /// Теги через запятую (как вводят в редакторе). Пусто = без тегов.
  TextColumn get tags => text().nullable()();
  BoolColumn get isPinned => boolean().withDefault(const Constant(false))();
  BoolColumn get isReminder => boolean().withDefault(const Constant(false))();
  BoolColumn get isSpoiler => boolean().withDefault(const Constant(false))();
  /// Для задач: выполнена ли. Для фактов всегда false.
  BoolColumn get isCompleted => boolean().withDefault(const Constant(false))();
  /// Пользовательский порядок (драг в пределах раздела, сортировка «Вручную»).
  IntColumn get order => integer().withDefault(const Constant(0))();
  DateTimeColumn get createdAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
}

// ✅ ИЗМЕНЕНО: добавлены JournalSections и JournalNotes
@DriftDatabase(tables: [
  Categories,
  HobbyObjects,
  Notes,
  JournalSections,
  JournalNotes,
])
class AppDatabase extends _$AppDatabase {
  AppDatabase() : super(_openConnection());

  // ✅ УВЕЛИЧЕНО: Версия схемы с 3 до 4 (миграция: categories.order)
  @override
  int get schemaVersion => 4;

  // ✅ ИЗМЕНЕНО (миграция 3 → 4): добавлен блок `from < 4`.
  // Ветки `from < 2` и `from < 3` не тронуты. Миграция аддитивная:
  // старая колонка не меняется, добавляется новая `order` с дефолтом 0.
  // ✅ УПРОЩЕНО (без backfill): у всех категорий после миграции order = 0,
  // сортировка в репо — `order ASC, createdAt DESC, id DESC` → порядок
  // сохраняется (createdAt DESC, как сейчас). После drag — перезапись
  // order (0, 1, 2, …) → порядок по order. Новая категория — order = 0
  // (дефолт), createdAt = сейчас → сверху (как раньше).
  @override
  MigrationStrategy get migration {
    return MigrationStrategy(
      onCreate: (Migrator m) async {
        await m.createAll();
      },
      onUpgrade: (Migrator m, int from, int to) async {
        if (from < 2) {
          // Добавляем новый столбец для существующих баз данных
          await m.addColumn(hobbyObjects, hobbyObjects.activePeriods);
        }
        // ✅ НОВОЕ: Журнал — две новые таблицы, данные не трогаем.
        if (from < 3) {
          await m.createTable(journalSections);
          await m.createTable(journalNotes);
        }
        // ✅ НОВОЕ (миграция 3 → 4): пользовательский порядок категорий.
        // Только addColumn с дефолтом 0 — без backfill (сортировка в репо
        // сохранит текущий порядок через createdAt DESC при равных order).
        if (from < 4) {
          await m.addColumn(categories, categories.order);
        }
      },
    );
  }
}

LazyDatabase _openConnection() {
  return LazyDatabase(() async {
    final dbFolder = await getApplicationDocumentsDirectory();
    final file = File(p.join(dbFolder.path, 'disciphobby.sqlite'));
    return NativeDatabase(file);
  });
}