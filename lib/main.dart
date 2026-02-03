import 'package:flutter/material.dart';
import 'package:upgrader/upgrader.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '/ui/home/state/home_bloc.dart';
import 'ui/home/screens/home_screen.dart';
import 'core/config/dependencies_config.dart';
import '/core/gen/l10n/app_localizations.dart';
import '/core/storage/shared_preferences_module.dart';

final navigatorKey = GlobalKey<NavigatorState>();
void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();

  runApp(const MyApp());
}

class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<String>(
      valueListenable: getIt<SharedPreferencesService>().languageNotifier,
      builder: (context, language, _) {
        return MaterialApp(
          title: 'Asocijacije',
          debugShowCheckedModeBanner: false,
          navigatorKey: navigatorKey,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            GlobalMaterialLocalizations.delegate,
            GlobalWidgetsLocalizations.delegate,
            GlobalCupertinoLocalizations.delegate,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale(language),
          theme: ThemeData(
            colorScheme: ColorScheme.fromSeed(seedColor: Colors.deepPurple),
            useMaterial3: true,
          ),
          home: UpgradeAlert(
            child: BlocProvider(
              create: (_) => getIt<HomeBloc>(),
              child: HomeScreen(),
            ),
          ),
          builder: (_, child) {
            return MediaQuery(
              data: MediaQuery.of(context).copyWith(
                textScaler: TextScaler.linear(1),
              ),
              child: child!,
            );
          },
        );
      },
    );
  }
}
