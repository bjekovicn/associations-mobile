import 'package:associations/app/ads/domain/entities/reward_result.dart';
import 'package:associations/app/ads/domain/repositories/ads_repository.dart';
import 'package:associations/app/analytics/domain/events/analytics_event.dart';
import 'package:associations/app/analytics/domain/repositories/analytics_repository.dart';
import 'package:associations/app/associations/domain/entities/category_entity.dart';
import 'package:associations/app/associations/domain/repositories/categories_repository.dart';
import 'package:associations/app/policy/domain/repositories/policy_repository.dart';
import 'package:associations/app/settings/domain/repositories/settings_repository.dart';
import 'package:associations/app/unlocks/data/repositories/unlocks_repository_impl.dart';
import 'package:associations/app/unlocks/data/services/unlocks_local_service.dart';
import 'package:associations/app/unlocks/domain/logic/category_locks.dart';
import 'package:associations/app/unlocks/domain/logic/random_game_categories.dart';
import 'package:associations/app/unlocks/domain/logic/unlock_category.dart';
import 'package:associations/core/error_handling/failure.dart';
import 'package:associations/core/gen/l10n/app_localizations.dart';
import 'package:associations/core/theme/app_theme.dart';
import 'package:associations/ui/home/state/home/home_bloc.dart';
import 'package:associations/ui/home/state/home/home_event.dart';
import 'package:associations/ui/home/state/home/home_state.dart';
import 'package:associations/ui/home/state/unlock/unlock_cubit.dart';
import 'package:associations/ui/home/widgets/category/category_grid_view.dart';
import 'package:associations/ui/home/widgets/category/category_lock_overlay.dart';
import 'package:associations/ui/home/widgets/category/category_open_until.dart';
import 'package:associations/ui/home/widgets/category/locked_categories_info.dart';
import 'package:associations/ui/home/widgets/unlock/unlock_dialog.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:fpdart/fpdart.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeAds implements AdsRepository {
  bool hasAd = true;
  RewardResult result = RewardResult.earned;
  int shown = 0;

  @override
  bool get rewardedReady => hasAd;

  @override
  Future<bool> prepareRewarded() async => hasAd;

  @override
  Future<RewardResult> showRewarded({required String place}) async {
    shown++;
    return result;
  }

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakePolicy implements PolicyRepository {
  @override
  bool categoryLocksOn = true;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeSettings implements SettingsRepository {
  @override
  String language = 'sr';

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAnalytics implements AnalyticsRepository {
  final List<AnalyticsEvent> events = [];

  @override
  void log(AnalyticsEvent event) => events.add(event);

  @override
  void setUserProperty(String name, String value) {}
}

class _FakeCategories implements CategoriesRepository {
  static const open = CategoryEntity(id: 1, name: 'Fudbal', photo: null);
  static const locked = CategoryEntity(
    id: 2,
    name: 'Pravo',
    photo: null,
    needsUnlock: true,
  );

  @override
  Future<Either<Failure, List<CategoryEntity>>> getAllCategories() async =>
      right(const [open, locked]);
}

void main() {
  const locked = _FakeCategories.locked;
  final now = DateTime(2026, 12, 27, 20);

  late _FakeAds ads;
  late _FakePolicy policy;
  late _FakeSettings settings;
  late _FakeAnalytics analytics;
  late UnlocksRepositoryImpl unlocks;
  late CategoryLocks locks;
  late UnlockCategory unlock;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    ads = _FakeAds();
    policy = _FakePolicy();
    settings = _FakeSettings();
    analytics = _FakeAnalytics();
    unlocks = UnlocksRepositoryImpl(
      UnlocksLocalService(await SharedPreferences.getInstance()),
    );
    locks = CategoryLocks(unlocks, policy, settings);
    unlock = UnlockCategory(ads, unlocks, settings, analytics);
  });

  test('a watched ad opens the category for exactly 24 hours', () async {
    expect(locks.isLocked(locked, now: now), isTrue);

    await unlock.show(locked, now: now);

    final almost = now.add(const Duration(hours: 23, minutes: 59));
    expect(locks.isLocked(locked, now: now), isFalse);
    expect(locks.isLocked(locked, now: almost), isFalse);
    expect(
      locks.isLocked(locked, now: now.add(const Duration(hours: 24))),
      isTrue,
    );
  });

  test('without a watched ad the category stays locked', () async {
    for (final result in [RewardResult.closedEarly, RewardResult.unavailable]) {
      ads.result = result;
      await unlock.show(locked, now: now);
      expect(locks.isLocked(locked, now: now), isTrue);
    }
  });

  test('moving the clock back does not make an unlock longer', () async {
    await unlock.show(locked, now: now);

    expect(
      locks.isLocked(locked, now: now.subtract(const Duration(days: 1))),
      isTrue,
    );
  });

  test('an unlock belongs to one language', () async {
    await unlock.show(locked, now: now);
    settings.language = 'en';

    expect(locks.isLocked(locked, now: now), isTrue);
  });

  test('nothing is locked when locks are off in Remote Config', () {
    policy.categoryLocksOn = false;

    expect(locks.isLocked(locked), isFalse);
  });

  test('a random game leaves out locked categories', () async {
    final random = RandomGameCategories(_FakeCategories(), locks);
    expect((await random()).getOrElse((_) => []), [1]);

    await unlock.show(locked);
    expect((await random()).getOrElse((_) => []), [1, 2]);
  });

  test('a locked category cannot be selected', () async {
    final bloc = HomeBloc(_FakeCategories(), locks)..add(FetchCategories());
    await bloc.stream.firstWhere((state) => state is CategoryLoaded);

    bloc.add(SelectCategory(2));
    final state = await bloc.stream.first as CategoryLoaded;

    expect(state.selectedIds, isEmpty);
    expect(state.lockedIds, {2});
    await bloc.close();
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('the offer: no ad, closed early, unlocked, $locale',
        (tester) async {
      // the font of the tests is about twice as wide as the real one
      tester.view.physicalSize = const Size(480, 900);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      final bloc = HomeBloc(_FakeCategories(), locks)..add(FetchCategories());
      await tester.pumpWidget(
        MultiBlocProvider(
          providers: [
            BlocProvider(create: (_) => bloc),
            BlocProvider(create: (_) => UnlockCubit(unlock)),
          ],
          child: MaterialApp(
            locale: locale,
            theme: AppTheme.light,
            localizationsDelegates: const [
              AppLocalizations.delegate,
              ...GlobalMaterialLocalizations.delegates,
            ],
            supportedLocales: AppLocalizations.supportedLocales,
            home: const Scaffold(
              body: SingleChildScrollView(
                padding: EdgeInsets.all(20),
                child: CategoryGridView(
                  categories: [_FakeCategories.open, locked],
                ),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      final l10n = AppLocalizations.of(
        tester.element(find.byType(CategoryGridView)),
      );
      expect(find.byType(LockedCategoriesInfo), findsOneWidget);
      expect(find.textContaining('24'), findsOneWidget);

      await tester.tap(find.byType(CategoryLockOverlay));
      await tester.pumpAndSettle();
      final button = find.text('▶\uFE0E ${l10n.unlockButton(24)}');
      expect(button, findsOneWidget);
      expect(find.text(l10n.unlockText(24)), findsOneWidget);

      ads.hasAd = false;
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.text(l10n.unlockNoAd), findsOneWidget);
      expect(ads.shown, 0);

      ads
        ..hasAd = true
        ..result = RewardResult.closedEarly;
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(find.text(l10n.unlockClosedEarly), findsOneWidget);

      ads.result = RewardResult.earned;
      await tester.ensureVisible(button);
      await tester.tap(button);
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);
      expect(find.byType(UnlockDialog), findsNothing);
      expect(find.byType(CategoryLockOverlay), findsNothing);
      expect(find.byType(CategoryOpenUntil), findsOneWidget);
      expect((bloc.state as CategoryLoaded).selectedIds, {2});
      expect(analytics.events.map((e) => e.name), [
        'reward_offer',
        'reward_tap',
        'reward_tap',
        'reward_done',
        'reward_tap',
        'reward_done',
      ]);
      // closes the bloc and with it the timer of the unlock
      await tester.pumpWidget(const SizedBox());
    });
  }
}
