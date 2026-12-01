// lib/utils/russian_plural.dart

/// Русская плюрализация для слова «объект».
///
/// Возвращает форму слова для числа [n]:
///   - 1, 21, 31… → «объект»;
///   - 2–4, 22–24… → «объекта»;
///   - 0, 5–20, 25–30… → «объектов».
///
/// ✅ Вынесено из `deferred_locked_widget.dart` при модуляризации:
/// используется и в SnackBar (`_handleTap`), и в подписи шкалы
/// (`DeferredUnlockProgress`).通用 утилита — не завязана на «слот».
String pluralObjects(int n) {
  final mod10 = n % 10;
  final mod100 = n % 100;
  if (mod10 == 1 && mod100 != 11) return 'объект';
  if (mod10 >= 2 && mod10 <= 4 && (mod100 < 10 || mod100 >= 20)) {
    return 'объекта';
  }
  return 'объектов';
}