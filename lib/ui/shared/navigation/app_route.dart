/// Where a screen wants to go. A screen names the destination and its data;
/// the composition root (`core/config/app_router.dart`) builds the screen and
/// its Blocs, so a feature never imports another feature's screens.
sealed class AppRoute {
  const AppRoute();
}

/// Suggestions to the authors.
class InformationRoute extends AppRoute {
  const InformationRoute();
}

class SettingsRoute extends AppRoute {
  const SettingsRoute();
}

/// One game; when its time runs out it opens its results in its own place.
class GameRoute extends AppRoute {
  final int seconds;

  /// Empty for a random game from every category.
  final List<int> categoryIds;

  /// Answers by tilting the phone instead of tapping.
  final bool useTilt;

  const GameRoute({
    required this.seconds,
    required this.categoryIds,
    required this.useTilt,
  });
}
