import 'package:associations/core/gen/l10n/app_localizations.dart';
import 'package:flutter/material.dart';

import 'package:associations/core/theme/app_colors.dart';

extension BuildContextExtension on BuildContext {
  AppColors get colors => Theme.of(this).extension<AppColors>()!;

  NavigatorState get nav => Navigator.of(this);

  Size get size => MediaQuery.of(this).size;

  double get width => MediaQuery.of(this).size.width;

  double get height => MediaQuery.of(this).size.height;

  TextTheme get textTheme => Theme.of(this).textTheme;

  ScaffoldMessengerState get sm => ScaffoldMessenger.of(this);

  ModalRoute<Object?>? get route => ModalRoute.of(this);

  AppLocalizations get l10n => AppLocalizations.of(this);
}
