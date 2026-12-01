// lib/analytics/services/analytics_service.dart
import '../../database/app_database.dart';
import '../integration/analytics_bridge.dart';
import '../models/analytics_snapshot.dart';

/// Сервис аналитики — тонкая обёртка над [AnalyticsBridge].
///
/// ♻️ ПЕРЕИСПОЛЬЗУЕТ ПАТТЕРН репозиториев (`CategoryRepository(this.db)`):
/// инстанс-сервис, `db` передаётся в конструкторе, без глобального
/// синглтона. Легко подменяется в тестах.
///
/// Разделение слоёв:
///  - [AnalyticsBridge] знает «ОТКУДА» брать данные (репозитории + prefs);
///  - [AnalyticsService] знает «ЧТО» отдать UI — метод [load].
///
/// 📐 Заложено на расширение (B2):
///  - кэш/реактивность (`watch()`) — добавится сюда, UI не изменится;
///  - флаг «геймификация вкл/выкл» — тоже здесь (сервис), а не в UI;
///  - сейчас — простой «по запросу», без кэша: MVP.
class AnalyticsService {
  final AppDatabase db;
  late final AnalyticsBridge _bridge = AnalyticsBridge(db);

  AnalyticsService(this.db);

  /// Собрать актуальный снимок метрик.
  ///
  /// Возвращает [AnalyticsSnapshot]. На пустой БД — снимок с нулями
  /// (см. [AnalyticsSnapshot.empty]) — не падает.
  Future<AnalyticsSnapshot> load() {
    return _bridge.buildSnapshot();
  }
}