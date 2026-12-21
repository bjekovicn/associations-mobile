import 'dart:developer';

import 'package:in_app_review/in_app_review.dart';
import 'package:injectable/injectable.dart';
import 'package:url_launcher/url_launcher.dart';

import '/app/review/data/sources/review_storage_service.dart';
import '/app/review/domain/repositories/review_repository.dart';
import '/core/config/app_config.dart';

@LazySingleton(as: ReviewRepository)
class ReviewRepositoryImpl implements ReviewRepository {
  final AppConfig _config;
  final ReviewStorageService _storage;

  ReviewRepositoryImpl(this._config, this._storage);

  @override
  bool get gameReviewed => _storage.gameReviewed;

  @override
  Future<void> requestStoreReview() async {
    final inAppReview = InAppReview.instance;

    try {
      if (!_storage.reviewPromptAttempted && await inAppReview.isAvailable()) {
        await inAppReview.requestReview();
        await _storage.setReviewPromptAttempted(true);
        return;
      }
    } catch (e) {
      log('In-app review failed: $e');
    }

    final reviewOpened = await _openStoreListing(inAppReview);
    if (reviewOpened) {
      await _storage.setReviewPromptAttempted(true);
      await _storage.setGameReviewed(true);
    }
  }

  @override
  Future<void> requestInAppRating() async {
    final inAppReview = InAppReview.instance;

    var sheetAvailable = false;
    try {
      sheetAvailable = await inAppReview.isAvailable();
    } catch (e) {
      log('In-app review availability check failed: $e');
    }

    if (sheetAvailable) {
      try {
        await inAppReview.requestReview();
        await _storage.setReviewPromptAttempted(true);
      } catch (e) {
        log('In-app review failed: $e');
      }
      return;
    }

    final reviewOpened = await _openStoreListing(inAppReview);
    if (reviewOpened) {
      await _storage.setReviewPromptAttempted(true);
      await _storage.setGameReviewed(true);
    }
  }

  Future<bool> _openStoreListing(InAppReview inAppReview) async {
    try {
      await inAppReview.openStoreListing();
      return true;
    } catch (storeError) {
      log('Opening store listing failed: $storeError');
    }

    final playStoreUri = Uri.tryParse(_config.googlePlayUrl);
    if (playStoreUri == null) {
      return false;
    }

    try {
      return await launchUrl(
        playStoreUri,
        mode: LaunchMode.externalApplication,
      );
    } catch (urlError) {
      log('Launching Play Store URL failed: $urlError');
      return false;
    }
  }
}
