import 'package:flutter/material.dart';
import 'package:in_app_review/in_app_review.dart';

import '/core/config/dependencies_config.dart';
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
        final isAlreadyReviewed = prefsService.gameReviewed;
        final isEverySecondGame = prefsService.gamesPlayed % 2 == 0;

        if (isAlreadyReviewed || !isEverySecondGame) return;

        Future.microtask(() async {
          if (!context.mounted) return;

          final result = await showDialog<bool>(
            context: context,
            builder: (_) => const RateGameDialog(),
          );

          if (result == false) return;

          final inAppReview = InAppReview.instance;

          try {
            if (await inAppReview.isAvailable()) {
              await inAppReview.requestReview();
            }

            prefsService.setGameReviewed(true);
          } catch (e) {
            debugPrint('In-app review failed: $e');
          }
        });
      },
      child: child,
    );
  }
}
