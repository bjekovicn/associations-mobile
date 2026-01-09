import 'package:flutter/material.dart';
import 'package:in_app_review/in_app_review.dart';

import '/core/config/dependencies_config.dart';
import '/ui/game/widgets/rate_game_dialog.dart';
import '/core/storage/shared_preferences_module.dart';
import '/app/associations/domain/repositories/associations_repository.dart';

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
        // If user did not rate this app, show him the Rating Dialog but only after every 3 games
        if (prefsService.gameReviewed || prefsService.gamesPlayed % 2 != 0) {
          return;
        }

        Future.microtask(() async {
          if (!context.mounted) return;

          final result = await showDialog<RatingResult>(
            context: context,
            builder: (_) => const RateGameDialog(),
          );

          if (result == null) return;

          if (result.isNegative) {
            final repository = getIt<AssociationsRepository>();

            await repository.addAssociationReport(
              2001,
              'Rating: ${result.rating} - Komentar: ${result.comment}',
            );
          } else {
            final inAppReview = InAppReview.instance;

            try {
              if (await inAppReview.isAvailable()) {
                await inAppReview.requestReview();
              }
              prefsService.setGameReviewed(true);
            } catch (e) {
              debugPrint('In-app review failed: $e');
            }
          }
        });
      },
      child: child,
    );
  }
}

class RatingResult {
  final int rating;
  final String? comment;

  const RatingResult({
    required this.rating,
    this.comment,
  });

  bool get isNegative => rating <= 3;
}
