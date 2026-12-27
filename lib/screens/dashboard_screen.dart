// lib/screens/dashboard_screen.dart
import 'package:flutter/material.dart';
import '../main.dart';
import '../database/app_database.dart';
import '../repositories/category_repository.dart';
import '../services/quote_service.dart';
import '../widgets/zero_state_widget.dart';
import '../widgets/category_grid_widget.dart';
// ✅ НОВОЕ (5e/7): контроллер для выхода из reorder-режима (кнопка «Готово»).
import '../widgets/category_grid_controller.dart';
import '../widgets/create_category_dialog.dart';
import '../widgets/quote_splash_overlay.dart';
import 'settings_screen.dart';

/// Основной экран дашборда с категориями (реактивный через Stream)
///
/// ✅ ИЗМЕНЕНО (5e/7, drag-reorder категорий): добавлена кнопка «Готово»
/// в AppBar (видна только в reorder-режиме). Управление — через
/// [CategoryGridController] (`exitReorderMode()`). Состояние reorder-режима
/// приходит из grid через [onReorderModeChanged].
///
/// ✅ ИСПРАВЛЕНО (fix-stream): `watchAllCategories()` вызывается ОДИН раз
/// в `initState` (мемоизированный `_categoriesStream`). Раньше — в `build`
/// → каждый rebuild дашборда создавал новый stream → StreamBuilder
/// сбрасывался в `waiting` → `CircularProgressIndicator` → grid state
/// терялся (включая `_reorderMode`). Из-за этого после «Переместить»
/// кнопка «Готово» появлялась, но плитки не дрожали и drag не работал.
class DashboardScreen extends StatefulWidget {
  const DashboardScreen({super.key});

  @override
  State<DashboardScreen> createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  late final CategoryRepository _categoryRepo;
  // ✅ ИСПРАВЛЕНО (fix-stream): один stream на всё время жизни экрана.
  late final Stream<List<Category>> _categoriesStream;
  bool _showQuoteSplash = true;

  // ✅ НОВОЕ (5e/7): контроллер reorder-режима + флаг для AppBar.
  final CategoryGridController _gridController = CategoryGridController();
  bool _reorderMode = false;

  @override
  void initState() {
    super.initState();
    _categoryRepo = CategoryRepository(db);
    // ✅ ИСПРАВЛЕНО (fix-stream): создаём stream ОДИН раз (после _categoryRepo).
    _categoriesStream = _categoryRepo.watchAllCategories();
    _checkQuotePreference();
  }

  Future<void> _checkQuotePreference() async {
    final showQuote = await QuoteService.loadShowQuote();
    if (mounted) {
      setState(() => _showQuoteSplash = showQuote);
    }
  }

  Future<void> _showCreateCategoryDialog() async {
    await showDialog<bool>(
      context: context,
      builder: (context) => const CreateCategoryDialog(),
    );
    // Drift автоматически обновит Stream при создании категории.
    // Явный вызов обновления больше не требуется.
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Scaffold(
          appBar: AppBar(
            title: const Text('Focus Hobby Tracker'),
            actions: [
              // ✅ НОВОЕ (5e/7): кнопка «Готово» — только в reorder-режиме.
              // Тап → grid выходит из reorder-режима (wiggle стоп, drag выкл).
              if (_reorderMode)
                TextButton(
                  onPressed: () => _gridController.exitReorderMode(),
                  child: const Text('Готово'),
                ),
              IconButton(
                icon: const Icon(Icons.settings),
                tooltip: 'Настройки',
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SettingsScreen(),
                    ),
                  );
                },
              ),
            ],
          ),
          body: StreamBuilder<List<Category>>(
            // ✅ ИСПРАВЛЕНО (fix-stream): тот же stream, что в initState.
            // Не создаём новый — иначе StreamBuilder сбрасывается в waiting
            // и dispose'ит state grid (теряется _reorderMode).
            stream: _categoriesStream,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }

              if (snapshot.hasError) {
                return Center(child: Text('Ошибка загрузки: ${snapshot.error}'));
              }

              final categories = snapshot.data ?? [];

              if (categories.isEmpty) {
                return ZeroStateWidget(onCreateCategory: _showCreateCategoryDialog);
              }

              return CategoryGridWidget(
                categories: categories,
                onRefresh: () async {}, // Оставлен для совместимости интерфейса
                // ✅ НОВОЕ (5e/7): контроллер + уведомление о reorder-режиме.
                controller: _gridController,
                onReorderModeChanged: (v) => setState(() => _reorderMode = v),
              );
            },
          ),
          floatingActionButton: FloatingActionButton(
            onPressed: _showCreateCategoryDialog,
            child: const Icon(Icons.add),
          ),
        ),
        if (_showQuoteSplash)
          QuoteSplashOverlay(
            onDismissed: () {
              setState(() => _showQuoteSplash = false);
            },
          ),
      ],
    );
  }
}