import 'dart:developer';

import 'package:associations/firebase_options.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'dependencies_config.config.dart';
import '/app/seed/data/local/seed_service.dart';
import '/core/storage/shared_preferences_module.dart';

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

  MobileAds.instance.initialize();
  log('[CONFIG] AdMob initialized');

  final prefsService = getIt<SharedPreferencesService>();
  await prefsService.init();
  log('[CONFIG] SharedPreferences initialized');

  log('[CONFIG] Configuration completed (database will load on startup)');
}

/// Initializes the database (seed). Call this after the app is running
/// so the loading screen can be displayed during the potentially long operation.
Future<void> initializeDatabase() async {
  log('[CONFIG] Starting database initialization');
  final seedService = getIt<SeedService>();
  await seedService.initializeDatabase();
  log('[CONFIG] Database initialization completed');
}
