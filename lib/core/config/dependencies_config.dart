import 'dart:developer';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';

import '/app/associations/data/remote/sources/player_id_storage_service.dart';
import '/app/associations/domain/repositories/seed_repository.dart';
import '/app/review/data/sources/review_storage_service.dart';
import '/app/settings/data/sources/settings_storage_service.dart';
import '/app/settings/domain/repositories/settings_repository.dart';
import '/app/stats/data/sources/stats_storage_service.dart';
import '/firebase_options.dart';
import 'dependencies_config.config.dart';

final getIt = GetIt.instance;

@InjectableInit(
  initializerName: 'init',
  preferRelativeImports: true,
  asExtension: true,
)
Future<void> configureDependencies() async {
  log('[CONFIG] Starting configuration');

  await dotenv.load();
  log('[CONFIG] .env loaded');

  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );
  log('[CONFIG] Firebase initialized');

  await getIt.init(environment: 'local');
  log('[CONFIG] GetIt initialized');

  // first-start defaults, before anything reads them
  await getIt<PlayerIdStorageService>().init();
  await getIt<SettingsStorageService>().init();
  await getIt<ReviewStorageService>().init();
  await getIt<StatsStorageService>().init();
  log('[CONFIG] SharedPreferences initialized');

  log('[CONFIG] Configuration completed (database will load on startup)');
}

/// Initializes the database (seed). Call this after the app is running
/// so the loading screen can be displayed during the potentially long operation.
Future<void> initializeDatabase() async {
  log('[CONFIG] Starting database initialization');
  await getIt<SeedRepository>().initialize(
    language: getIt<SettingsRepository>().language,
  );
  log('[CONFIG] Database initialization completed');
}
