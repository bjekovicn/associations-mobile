import 'dart:developer';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:injectable/injectable.dart';
import '/ui/game/state/review/review_state.dart';
import '/core/config/app_behavior_config.dart';
import '/app/review/domain/repositories/review_repository.dart';
import '/app/feedback/domain/repositories/feedback_repository.dart';
import '/app/settings/domain/repositories/settings_repository.dart';

@injectable
class ReviewCubit extends Cubit<ReviewState> {
  final SettingsRepository _settings;
  final ReviewRepository _reviewRepository;
  final FeedbackRepository _feedbackRepository;
  bool _isSubmitting = false;

  ReviewCubit(
    this._settings,
    this._reviewRepository,
    this._feedbackRepository,
  ) : super(ReviewIdle());

  Future<void> checkReviewPrompt() async {
    if (_settings.gameReviewed) {
      return;
    }
    if (_settings.gamesPlayed % AppBehaviorConfig.gamesBeforeReviewPrompt !=
        0) {
      return;
    }

    try {
      if (AppBehaviorConfig.reviewFlow == ReviewFlow.customDialog) {
        emit(ReviewDialogRequested());
      } else {
        await _reviewRepository.requestStoreReview();
      }
    } catch (e) {
      log('Review flow failed: $e');
    }
  }

  Future<void> submitRating(RatingResult result) async {
    if (_isSubmitting) {
      return;
    }
    _isSubmitting = true;
    emit(ReviewIdle());

    try {
      if (result.isNegative) {
        final feedback = await _feedbackRepository.sendGeneralFeedback(
          comment: 'Rating: ${result.rating} - Komentar: ${result.comment}',
        );
        feedback.mapLeft((failure) => log('Sending feedback failed: $failure'));
        return;
      }

      await _reviewRepository.requestStoreReview();
    } finally {
      _isSubmitting = false;
    }
  }

  void dismissDialog() => emit(ReviewIdle());
}
