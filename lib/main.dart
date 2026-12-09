import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:upgrader/upgrader.dart';
import '/ui/home/state/home/home_bloc.dart';
import '/ui/home/screens/home_screen.dart';
import '/app/ads/domain/repositories/ads_repository.dart';
import '/app/analytics/domain/use_cases/log_ad_revenue.dart';
import '/app/analytics/domain/use_cases/log_app_open_source.dart';
import '/app/policy/domain/repositories/policy_repository.dart';
import '/core/config/dependencies_config.dart';
import '/core/theme/app_theme.dart';
import '/core/gen/l10n/app_localizations.dart';
import '/ui/game/state/review/review_cubit.dart';
import '/ui/shared/state/settings/settings_cubit.dart';
import '/ui/shared/state/settings/settings_state.dart';
import '/ui/shared/state/feedback/feedback_cubit.dart';
import '/ui/shared/state/reminder/reminder_cubit.dart';
import '/ui/shared/screens/data_loading_screen.dart';

final navigatorKey = GlobalKey<NavigatorState>();

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await configureDependencies();
  // last fetched ad and reminder timing; never waits for the network
  await getIt<PolicyRepository>().initialize();

  runApp(
    MultiBlocProvider(
      providers: [
        BlocProvider(create: (_) => getIt<SettingsCubit>()),
        BlocProvider(create: (_) => getIt<FeedbackCubit>()),
        BlocProvider(create: (_) => getIt<ReviewCubit>()),
        BlocProvider(create: (_) => getIt<ReminderCubit>()),
      ],
      child: const InitialApp(),
    ),
  );
  // revenue of every ad goes to analytics as ad_paid
  getIt<LogAdRevenue>().start();
  // did a reminder bring the player back? (app_open_source)
  getIt<LogAppOpenSource>().start();
  // consent first (UMP), over the first screen; ads load only when it allows them
  getIt<AdsRepository>().initialize();
}

/// Root app that shows loading screen until database is ready.
class InitialApp extends StatefulWidget {
  const InitialApp({super.key});

  @override
  State<InitialApp> createState() => _InitialAppState();
}

class _InitialAppState extends State<InitialApp> with WidgetsBindingObserver {
  bool _isDataReady = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _loadDatabase();
    // every visit plans the reminders again from today
    context.read<ReminderCubit>().onVisit();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      context.read<ReminderCubit>().onVisit();
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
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
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          locale: Locale(language),
          theme: AppTheme.light,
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
