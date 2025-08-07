import 'package:flutter/material.dart';

import '/di.dart';
import '/ui/game/widgets/rate_game_dialog.dart';
import '/core/storage/shared_preferences_module.dart';

class ReviewWrapper extends StatelessWidget {
  const ReviewWrapper({
    super.key,
    required this.child,
  });
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return PopScope(
      onPopInvokedWithResult: (_, __) async {
        final prefsService = getIt<SharedPreferencesService>();

        if (prefsService.gameReviewed) return;

        if (prefsService.gamesPlayed == 5 || prefsService.gamesPlayed == 10) {
          Future.microtask(
            () async {
              if (!context.mounted) return;
              final result = await showDialog(
                context: context,
                builder: (_) => RateGameDialog(),
              );

              if (result == null || result == false) return;
              prefsService.setGameReviewed(true);
            },
          );
        }
      },
      child: child,
    );
  }
}
