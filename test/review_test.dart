import 'package:associations/app/feedback/domain/repositories/feedback_repository.dart';
import 'package:associations/app/review/data/repositories/review_repository_impl.dart';
import 'package:associations/app/review/data/services/review_local_service.dart';
import 'package:associations/app/review/domain/repositories/review_repository.dart';
import 'package:associations/app/stats/domain/repositories/stats_repository.dart';
import 'package:associations/core/config/app_behavior_config.dart';
import 'package:associations/core/config/app_config.dart';
import 'package:associations/ui/shared/state/review/review_cubit.dart';
import 'package:associations/ui/shared/state/review/review_state.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:in_app_review_platform_interface/in_app_review_platform_interface.dart';

class _FakeStats implements StatsRepository {
  @override
  int gamesPlayed = 0;

  @override
  Future<void> setGamesPlayed(int value) async => gamesPlayed = value;
}

class _FakeReviewStorage implements ReviewLocalService {
  @override
  bool gameReviewed = false;

  @override
  bool reviewPromptAttempted = false;

  @override
  Future<void> init() async {}

  @override
  Future<void> setGameReviewed(bool value) async => gameReviewed = value;

  @override
  Future<void> setReviewPromptAttempted(bool value) async =>
      reviewPromptAttempted = value;
}

class _FakeReviewRepository implements ReviewRepository {
  int storeReviewCalls = 0;
  int inAppRatingCalls = 0;

  @override
  bool gameReviewed = false;

  @override
  Future<void> requestStoreReview() async => storeReviewCalls++;

  @override
  Future<void> requestInAppRating() async => inAppRatingCalls++;
}

class _FakeFeedbackRepository implements FeedbackRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeInAppReviewPlatform extends InAppReviewPlatform {
  bool available = true;
  int reviewRequests = 0;
  int storeListingOpens = 0;

  @override
  Future<bool> isAvailable() async => available;

  @override
  Future<void> requestReview() async => reviewRequests++;

  @override
  Future<void> openStoreListing({
    String? appStoreId,
    String? microsoftStoreId,
  }) async =>
      storeListingOpens++;
}

void main() {
  group('ReviewCubit with the in-app rating flow', () {
    late _FakeStats stats;
    late _FakeReviewRepository reviews;
    late ReviewCubit cubit;
    final emitted = <ReviewState>[];

    setUp(() {
      stats = _FakeStats();
      reviews = _FakeReviewRepository();
      cubit = ReviewCubit(stats, reviews, _FakeFeedbackRepository());
      emitted.clear();
      cubit.stream.listen(emitted.add);
    });

    tearDown(() => cubit.close());

    test('the in-app rating flow is the active one', () {
      expect(AppBehaviorConfig.reviewFlow, ReviewFlow.inAppRating);
    });

    test('asks for the in-app rating, without the custom dialog', () async {
      stats.gamesPlayed = AppBehaviorConfig.gamesBeforeReviewPrompt;

      await cubit.checkReviewPrompt();
      await Future<void>.delayed(Duration.zero);

      expect(reviews.inAppRatingCalls, 1);
      expect(reviews.storeReviewCalls, 0);
      expect(emitted.whereType<ReviewDialogRequested>(), isEmpty);
    });

    test('does not ask between prompt games', () async {
      stats.gamesPlayed = AppBehaviorConfig.gamesBeforeReviewPrompt + 1;

      await cubit.checkReviewPrompt();

      expect(reviews.inAppRatingCalls, 0);
    });

    test('does not ask after the game was reviewed', () async {
      stats.gamesPlayed = AppBehaviorConfig.gamesBeforeReviewPrompt;
      reviews.gameReviewed = true;

      await cubit.checkReviewPrompt();

      expect(reviews.inAppRatingCalls, 0);
    });
  });

  group('ReviewRepositoryImpl.requestInAppRating', () {
    late _FakeReviewStorage storage;
    late _FakeInAppReviewPlatform platform;
    late ReviewRepositoryImpl repository;

    setUp(() {
      storage = _FakeReviewStorage();
      platform = _FakeInAppReviewPlatform();
      InAppReviewPlatform.instance = platform;
      repository = ReviewRepositoryImpl(
        AppConfig(
          baseUrl: '',
          googlePlayUrl: '',
          interstitialId: '',
          bannerId: '',
          rewardedId: '',
        ),
        storage,
      );
    });

    test('shows the in-app sheet every time it is available', () async {
      await repository.requestInAppRating();
      await repository.requestInAppRating();

      expect(platform.reviewRequests, 2);
      expect(platform.storeListingOpens, 0);
      expect(storage.reviewPromptAttempted, isTrue);
      expect(storage.gameReviewed, isFalse);
    });

    test('opens the store listing when the sheet is not available', () async {
      platform.available = false;

      await repository.requestInAppRating();

      expect(platform.reviewRequests, 0);
      expect(platform.storeListingOpens, 1);
      expect(storage.gameReviewed, isTrue);
    });
  });
}
