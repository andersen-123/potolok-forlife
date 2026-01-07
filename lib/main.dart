import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'dart:io';
import 'package:sqflite/sqflite.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'package:window_manager/window_manager.dart';
import 'data/services/database_service.dart';
import 'core/router/app_router.dart';
import 'core/theme/app_theme.dart';
import 'core/utils/logger.dart';
import 'core/utils/error_handler.dart';
import 'core/providers/app_settings_provider.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Настройка окна для desktop
  if (Platform.isWindows || Platform.isLinux || Platform.isMacOS) {
    await windowManager.ensureInitialized();
    
    WindowOptions windowOptions = const WindowOptions(
      size: Size(1200, 800),
      center: true,
      backgroundColor: Colors.transparent,
      skipTaskbar: false,
      titleBarStyle: TitleBarStyle.normal,
      minimumSize: Size(800, 600),
    );
    
    windowManager.waitUntilReadyToShow(windowOptions, () async {
      await windowManager.show();
      await windowManager.focus();
      await windowManager.setTitle('PotolokForLife - Коммерческие предложения');
    });
  }

  if (Platform.isLinux || Platform.isWindows || Platform.isMacOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }
  
  try {
    AppLogger.info('Initializing database...', tag: 'Main');
    final databaseService = DatabaseService();
    final db = await databaseService.database;
    AppLogger.info('Database initialized successfully at: ${db.path}', tag: 'Main');
    
    // Проверим, что таблицы созданы
    final proposals = await databaseService.getProposals();
    AppLogger.info('Database check: found ${proposals.length} proposals', tag: 'Main');
    
    final catalogItems = await databaseService.getCatalogItems();
    AppLogger.info('Database check: found ${catalogItems.length} catalog items', tag: 'Main');
    
  } catch (e, stackTrace) {
    final appError = ErrorHandler.handleError(e, stackTrace, context: 'Main.DatabaseInit');
    AppLogger.error('Database initialization failed: ${appError.message}', 
      tag: 'Main', error: e, stackTrace: stackTrace);
    // Не прерываем запуск приложения, продолжаем с ошибкой
  }
  
  AppLogger.info('Starting PotolokForLife app...', tag: 'Main');
  runApp(const ProviderScope(child: PotolokForLifeApp()));
}

class PotolokForLifeApp extends ConsumerWidget {
  const PotolokForLifeApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final settings = ref.watch(appSettingsProvider);
    return MaterialApp.router(
      title: 'PotolokForLife - Коммерческие предложения',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: settings.themeMode,
      routerConfig: AppRouter.router,
    );
  }
}
