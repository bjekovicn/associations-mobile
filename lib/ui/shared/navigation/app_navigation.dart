import 'package:material_ui/material_ui.dart';
import '/ui/shared/navigation/app_route.dart';

/// Navigation to a screen by [AppRoute].
extension AppNavigation on NavigatorState {
  /// Opens [route] on top; completes when the player comes back.
  Future<T?> go<T extends Object?>(AppRoute route) =>
      pushNamed<T>(_name(route), arguments: route);

  /// Opens [route] in place of the current screen.
  Future<T?> replaceWith<T extends Object?>(AppRoute route) =>
      pushReplacementNamed<T, Object?>(_name(route), arguments: route);

  /// Opens [route] and closes every other screen.
  Future<T?> resetTo<T extends Object?>(AppRoute route) =>
      pushNamedAndRemoveUntil<T>(_name(route), (_) => false, arguments: route);

  static String _name(AppRoute route) => '${route.runtimeType}';
}
