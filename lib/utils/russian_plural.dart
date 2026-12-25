// lib/utils/russian_plural.dart

/// ✅ ИЗМЕНЕНО (28a): утилита расширена — универсальная плюрализация +
/// готовые обёртки. `pluralObjects` не меняет сигнатуру/результат (обратная
/// совместимость: вызовы из `deferred_locked_widget` / `deferred_unlock_progress`
/// работают без изменений).
///
/// До этого здесь была только `pluralObjects` (жёстко на «объект»).
/// Для Журнала нужны были «задача» и «заметка» — добавил универсальную
/// `pluralRu` и обёртки. Inline-копии в `journal_continue_card.dart` и
/// `journal_delete_section_sheet.dart` заменяются на них (шаги 28b/28c).
library;

/// Универсальная русская плюрализация (3 формы).
///
/// Возвращает:
/// - [one] — 1, 21, 31, 101… (mod10 == 1 && mod100 != 11)
/// - [few] — 2–4, 22–24, 102–104… (mod10 ∈ [2..4] && mod100 ∉ [10..19])
/// - [many] — 0, 5–20, 25–30, 105–120…
///
/// Формула стандартная; та же, что была в `pluralObjects` до 28a.
/// Примеры:
/// - `pluralRu(1, one: 'задача', few: 'задачи', many: 'задач')` → `'задача'`
/// - `pluralRu(2, ...)` → `'задачи'`
/// - `pluralRu(5, ...)` → `'задач'`
/// - `pluralRu(11, ...)` → `'задач'` (не «задача»)
/// - `pluralRu(21, ...)` → `'задача'`
/// - `pluralRu(22, ...)` → `'задачи'`
String pluralRu(
  int n, {
  required String one,
  required String few,
  required String many,
}) {
  final mod10 = n % 10;
  final mod100 = n % 100;
  if (mod10 == 1 && mod100 != 11) return one;
  if (mod10 >= 2 && mod10 <= 4 && (mod100 < 10 || mod100 >= 20)) return few;
  return many;
}

/// Русская плюрализация для слова «объект».
///
/// Возвращает форму слова для числа [n]:
///   - 1, 21, 31… → «объект»;
///   - 2–4, 22–24… → «объекта»;
///   - 0, 5–20, 25–30… → «объектов».
///
/// ✅ Тело переписано через `pluralRu` (28a): результат идентичен,
/// сигнатура не изменилась — вызовы в `deferred_locked_widget.dart`
/// и `deferred_unlock_progress.dart` продолжают работать.
String pluralObjects(int n) =>
    pluralRu(n, one: 'объект', few: 'объекта', many: 'объектов');

/// ✅ НОВОЕ (28a): русская плюрализация для слова «задача».
///
/// 1 задача / 2 задачи / 5 задач. Используется в бейдже «Продолжить»
/// (`journal_continue_card.dart`, шаг 28b — заменяет inline `_pluralTasks`).
String pluralTasks(int n) =>
    pluralRu(n, one: 'задача', few: 'задачи', many: 'задач');

/// ✅ НОВОЕ (28a): русская плюрализация для слова «заметка».
///
/// 1 заметка / 2 заметки / 5 заметок. Используется в листе удаления
/// раздела (`journal_delete_section_sheet.dart`, шаг 28c — заменяет
/// inline `_pluralNotes`).
String pluralNotes(int n) =>
    pluralRu(n, one: 'заметка', few: 'заметки', many: 'заметок');