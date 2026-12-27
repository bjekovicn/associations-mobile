import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import '/core/config/dependencies_config.dart';
import '/ui/game/screens/game_active_screen.dart';
import '/ui/game/screens/game_control_screen.dart';
import '/ui/game/state/game_bloc.dart';
import '/ui/home/screens/home_screen.dart';
import '/ui/home/screens/information_screen.dart';
import '/ui/home/screens/settings_screen.dart';
import '/ui/home/state/home/home_bloc.dart';
import '/ui/home/state/other_game/other_game_cubit.dart';
import '/ui/home/state/unlock/unlock_cubit.dart';
import '/ui/shared/navigation/app_route.dart';

/// The route table: builds the screen of an [AppRoute] with the Blocs it
/// needs. Part of the composition root, so it may know every feature.
abstract final class AppRouter {
  /// The first screen. It is `MaterialApp.home`, not an [AppRoute], because
  /// it takes the place of the loading screen without a transition.
  static Widget home() => MultiBlocProvider(
        providers: [
          BlocProvider(create: (_) => getIt<HomeBloc>()),
          BlocProvider(create: (_) => getIt<OtherGameCubit>()),
          BlocProvider(create: (_) => getIt<UnlockCubit>()),
        ],
        child: const HomeScreen(),
      );

  /// For `MaterialApp.onGenerateRoute`. Anything that is not an [AppRoute]
  /// is unknown, so the app opens at home.
  static Route<dynamic>? onGenerateRoute(RouteSettings settings) {
    final route = settings.arguments;
    if (route is! AppRoute) {
      return null;
    }
    return MaterialPageRoute<dynamic>(builder: (_) => _screen(route));
  }

  static Widget _screen(AppRoute route) => switch (route) {
        InformationRoute() => const InformationScreen(),
        SettingsRoute() => const SettingsScreen(),
        // the Bloc lives as long as this route; the results screen that
        // replaces it borrows the same Bloc
        GameRoute() => BlocProvider(
            create: (_) => getIt<GameBloc>(
              param1: route.seconds,
              param2: route.categoryIds,
            ),
            child: GameControlScreen(
              useTilt: route.useTilt,
              child: const GameActiveScreen(),
            ),
          ),
      };
}
