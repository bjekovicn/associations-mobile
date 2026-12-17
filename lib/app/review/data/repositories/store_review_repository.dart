import 'dart:developer';
import 'package:in_app_review/in_app_review.dart';
import 'package:injectable/injectable.dart';
import 'package:url_launcher/url_launcher.dart';
import '/core/config/app_config.dart';
import '/app/review/domain/repositories/review_repository.dart';
import '/app/settings/domain/repositories/settings_repository.dart';

@LazySingleton(as: ReviewRepository)
class StoreReviewRepository implements ReviewRepository {
  final AppConfig _config;
  final SettingsRepository _settings;

  StoreReviewRepository(this._config, this._settings);

  @override
  Future<void> requestStoreReview() async {
    final inAppReview = InAppReview.instance;

    try {
      if (!_settings.reviewPromptAttempted && await inAppReview.isAvailable()) {
        await inAppReview.requestReview();
        await _settings.setReviewPromptAttempted(true);
        return;
      }
    } catch (e) {
      log('In-app review failed: $e');
    }

    final reviewOpened = await _openStoreListing(inAppReview);
    if (reviewOpened) {
      await _settings.setReviewPromptAttempted(true);
      await _settings.setGameReviewed(true);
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
        await _settings.setReviewPromptAttempted(true);
      } catch (e) {
        log('In-app review failed: $e');
      }
      return;
    }

    final reviewOpened = await _openStoreListing(inAppReview);
    if (reviewOpened) {
      await _settings.setReviewPromptAttempted(true);
      await _settings.setGameReviewed(true);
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
