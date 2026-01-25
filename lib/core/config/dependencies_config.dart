import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import 'package:google_mobile_ads/google_mobile_ads.dart';

import 'dependencies_config.config.dart';
import '/core/storage/shared_preferences_module.dart';

final getIt = GetIt.instance;

@InjectableInit(
  initializerName: 'init',
  preferRelativeImports: true,
  asExtension: true,
)
Future<void> configureDependencies() async {
  await dotenv.load();
  await getIt.init(environment: 'remote');

  MobileAds.instance.initialize();

  final prefsService = getIt<SharedPreferencesService>();
  await prefsService.init();
}
