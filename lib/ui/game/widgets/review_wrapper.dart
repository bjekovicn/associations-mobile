import 'package:flutter/material.dart';
import 'package:in_app_review/in_app_review.dart';
import 'package:url_launcher/url_launcher.dart';

import '/core/config/app_config.dart';
import '/app/feedback/domain/repositories/feedback_repository.dart';
import '/core/config/app_behavior_config.dart';
import '/core/config/dependencies_config.dart';
import '/core/storage/shared_preferences_module.dart';
import '/ui/game/widgets/rate_game_dialog.dart';

class ReviewWrapper extends StatefulWidget {
  const ReviewWrapper({
    super.key,
    required this.child,
  });

  final Widget child;

  @override
  State<ReviewWrapper> createState() => _ReviewWrapperState();
}

class _ReviewWrapperState extends State<ReviewWrapper> {
  bool _reviewTriggered = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _tryShowReview());
  }

  Future<void> _tryShowReview() async {
    if (_reviewTriggered) return;
    _reviewTriggered = true;

    final prefsService = getIt<SharedPreferencesService>();

    if (prefsService.gameReviewed) return;
    if (prefsService.gamesPlayed % AppBehaviorConfig.gamesBeforeReviewPrompt !=
        0) {
      return;
    }

    try {
      if (AppBehaviorConfig.reviewFlow == ReviewFlow.customDialog) {
        await _handleCustomDialogReview(prefsService);
      } else {
        await _requestNativeStoreReview(prefsService);
      }
    } catch (e) {
      debugPrint('Review flow failed: $e');
    }
  }

  Future<void> _handleCustomDialogReview(
    SharedPreferencesService prefsService,
  ) async {
    if (!mounted) return;

    final result = await showDialog<RatingResult>(
      context: context,
      builder: (_) => const RateGameDialog(),
    );

    if (result == null) return;

    if (result.isNegative) {
      final feedback = await getIt<FeedbackRepository>().sendGeneralFeedback(
        comment: 'Rating: ${result.rating} - Komentar: ${result.comment}',
      );
      feedback.mapLeft(
        (failure) => debugPrint('Sending feedback failed: $failure'),
      );
      return;
    }

    await _requestNativeStoreReview(prefsService);
  }

  Future<void> _requestNativeStoreReview(
    SharedPreferencesService prefsService,
  ) async {
    final inAppReview = InAppReview.instance;

    try {
      if (!prefsService.reviewPromptAttempted &&
          await inAppReview.isAvailable()) {
        await inAppReview.requestReview();
        await prefsService.setReviewPromptAttempted(true);
        return;
      }
    } catch (e) {
      debugPrint('In-app review failed: $e');
    }

    final reviewOpened = await _openStoreListing(inAppReview);
    if (reviewOpened) {
      await prefsService.setReviewPromptAttempted(true);
      await prefsService.setGameReviewed(true);
    }
  }

  Future<bool> _openStoreListing(InAppReview inAppReview) async {
    try {
      await inAppReview.openStoreListing();
      return true;
    } catch (storeError) {
      debugPrint('Opening store listing failed: $storeError');
    }

    final playStoreUri = Uri.tryParse(getIt<AppConfig>().googlePlayUrl);
    if (playStoreUri == null) return false;

    try {
      return await launchUrl(
        playStoreUri,
        mode: LaunchMode.externalApplication,
      );
    } catch (urlError) {
      debugPrint('Launching Play Store URL failed: $urlError');
      return false;
    }
  }

  @override
  Widget build(BuildContext context) {
    return widget.child;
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
