import 'package:flutter/material.dart';
import 'package:upgrader/upgrader.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

import '/ui/home/state/home_bloc.dart';
import 'ui/home/screens/home_screen.dart';
import 'core/config/dependencies_config.dart';
import '/core/gen/l10n/app_localizations.dart';
import '/ui/game/state/review_cubit.dart';
import '/ui/home/state/settings_cubit.dart';
import '/ui/home/state/settings_state.dart';
import '/ui/home/state/feedback_cubit.dart';
import '/ui/shared/data_loading_screen.dart';

final navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<SettingsCubit>()),
        BlocProvider(create: (_) => getIt<FeedbackCubit>()),
        BlocProvider(create: (_) => getIt<ReviewCubit>()),
      ],
      child: const InitialApp(),
    ),
  );
}

/// Root app that shows loading screen until database is ready.
class InitialApp extends StatefulWidget {
  const InitialApp({super.key});

  @override
  State<InitialApp> createState() => _InitialAppState();
}

class _InitialAppState extends State<InitialApp> {
  bool _isDataReady = false;

  @override
  void initState() {
    super.initState();
    _loadDatabase();
  }

  Future<void> _loadDatabase() async {
    await initializeDatabase();
    if (mounted) {
      setState(() => _isDataReady = true);
    }
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<SettingsCubit, SettingsState>(
      buildWhen: (previous, current) => previous.language != current.language,
      builder: (context, settings) {
        final language = settings.language;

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
          home: _isDataReady
              ? UpgradeAlert(
                  child: BlocProvider(
                    create: (_) => getIt<HomeBloc>(),
                    child: HomeScreen(),
                  ),
                )
              : const DataLoadingScreen(),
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
