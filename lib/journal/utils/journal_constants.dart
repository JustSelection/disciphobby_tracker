// lib/journal/utils/journal_constants.dart
import 'package:flutter/material.dart';

/// ✅ НОВОЕ: цвета корешков/точек/плашек Журнала.
///
/// Палитра из 8 цветов (спека, разд. 6). Индекс хранится в
/// `JournalSections.colorIndex` — так цвет переживает смену темы
/// и не зависит от сериализации Color в БД.
///
/// Средние по яркости — читаемы на светлой и тёмной подложке.
/// Применяются к нетекстовым элементам (корешок, точка, плашка),
/// поэтому строгий AA к ним не предъявляется.
class JournalPalette {
  JournalPalette._();

  static const List<Color> colors = <Color>[
    Color(0xFF4A7DBF), // 0 — синий
    Color(0xFF4A9F6F), // 1 — зелёный
    Color(0xFFC97C3F), // 2 — оранжевый
    Color(0xFFC05757), // 3 — красный
    Color(0xFF7E5DAE), // 4 — фиолетовый
    Color(0xFF3F9BA3), // 5 — бирюзовый
    Color(0xFFC56B92), // 6 — розовый
    Color(0xFFA88C3F), // 7 — охристо-коричневый
  ];

  /// Безопасный доступ по индексу из БД (не роняем UI на «битом» индексе).
  /// Если индекс вне диапазона — возвращаем цвет 0.
  static Color byIndex(int index) {
    if (index < 0 || index >= colors.length) return colors[0];
    return colors[index];
  }
}

/// ✅ НОВОЕ: дефолты нового раздела.
///
/// Эмодзи — по умолчанию, чтобы пользователь мог создать раздел
/// в один тап, не открывая пикер. Если хочет — откроет полный
/// Unicode-пикер через `EmojiPickerService.show(context)` (шаг E,
/// редактор раздела) и заменит.
class JournalSectionDefaults {
  JournalSectionDefaults._();

  static const String emoji = '📁';
  static const int colorIndex = 0;
}

/// ✅ НОВОЕ: константы раздела «Входящие».
/// Создаётся автоматически при отсутствии (см. JournalRepository.ensureInbox).
/// Обычный раздел в БД — не отдельная сущность (инвариант из спеки).
class JournalInbox {
  JournalInbox._();

  static const String name = 'Входящие';
  static const String emoji = '📥';
  /// Цвет по умолчанию — нейтральный серо-синий (индекс 0).
  static const int colorIndex = 0;
}

/// ✅ НОВОЕ: шаблон раздела (для онбординга при первом входе, спека разд. 6).
/// Пока — данные без привязки к «типу хобби». Подключение (по категории
/// или по выбору пользователя) — отдельным шагом, чтобы не гадать.
class JournalSectionTemplate {
  final String name;
  final String emoji;
  final int colorIndex;

  const JournalSectionTemplate({
    required this.name,
    required this.emoji,
    required this.colorIndex,
  });
}

/// ✅ НОВОЕ: предустановленные шаблоны по типу хобби (спека, разд. 6).
/// Не используются автоматически — только как данные для онбординга.
class JournalTemplates {
  JournalTemplates._();

  /// Игры: Тайники / Квесты / Секреты
  static const List<JournalSectionTemplate> games = <JournalSectionTemplate>[
    JournalSectionTemplate(name: 'Тайники', emoji: '🗝️', colorIndex: 4),
    JournalSectionTemplate(name: 'Квесты', emoji: '⚔️', colorIndex: 2),
    JournalSectionTemplate(name: 'Секреты', emoji: '🔒', colorIndex: 5),
  ];

  /// Книги: Цитаты / Персонажи / Мысли
  static const List<JournalSectionTemplate> books = <JournalSectionTemplate>[
    JournalSectionTemplate(name: 'Цитаты', emoji: '💬', colorIndex: 0),
    JournalSectionTemplate(name: 'Персонажи', emoji: '🧠', colorIndex: 4),
    JournalSectionTemplate(name: 'Мысли', emoji: '💡', colorIndex: 2),
  ];

  /// Рукоделие: Материалы / Ошибки и уроки / Идеи
  static const List<JournalSectionTemplate> crafts = <JournalSectionTemplate>[
    JournalSectionTemplate(name: 'Материалы', emoji: '🧵', colorIndex: 1),
    JournalSectionTemplate(name: 'Ошибки и уроки', emoji: '🛠️', colorIndex: 3),
    JournalSectionTemplate(name: 'Идеи', emoji: '💡', colorIndex: 2),
  ];
}