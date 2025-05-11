import 'package:get_it/get_it.dart';
import 'package:injectable/injectable.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';

import '/di.config.dart';
import '/core/storage/shared_preferences_module.dart';

final getIt = GetIt.instance;

@InjectableInit(
  initializerName: 'init',
  preferRelativeImports: true,
  asExtension: true,
)
Future<void> configureDependencies() async {
  await dotenv.load();
  await getIt.init();

  final prefsService = getIt<SharedPreferencesService>();
  await prefsService.init();
}
