import 'package:associations/app/analytics/domain/events/analytics_event.dart';
import 'package:associations/app/analytics/domain/repositories/analytics_repository.dart';
import 'package:associations/app/other_games/data/repositories/other_games_repository_impl.dart';
import 'package:associations/app/other_games/data/services/other_games_local_service.dart';
import 'package:associations/app/other_games/domain/repositories/other_games_repository.dart';
import 'package:associations/app/policy/domain/repositories/policy_repository.dart';
import 'package:associations/core/gen/l10n/app_localizations.dart';
import 'package:associations/core/theme/app_theme.dart';
import 'package:associations/ui/home/state/other_game/other_game_cubit.dart';
import 'package:associations/ui/home/widgets/other_game/other_game_card.dart';
import 'package:associations/ui/home/widgets/other_game/other_game_section.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FakeOtherGames implements OtherGamesRepository {
  @override
  bool isAvailable = true;

  @override
  bool cardClosed = false;

  int opened = 0;

  @override
  Future<void> closeCard() async => cardClosed = true;

  @override
  Future<bool> openStore() async {
    opened++;
    return true;
  }
}

class _FakePolicy implements PolicyRepository {
  @override
  bool otherGameCardOn = true;

  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

class _FakeAnalytics implements AnalyticsRepository {
  final List<String> events = [];

  @override
  void log(AnalyticsEvent event) => events.add(event.name);

  @override
  void setUserProperty(String name, String value) {}
}

void main() {
  late _FakeOtherGames games;
  late _FakePolicy policy;
  late _FakeAnalytics analytics;

  setUp(() {
    games = _FakeOtherGames();
    policy = _FakePolicy();
    analytics = _FakeAnalytics();
  });

  OtherGameCubit build() => OtherGameCubit(games, analytics, policy);

  test('hidden when switched off, closed before or not on Android', () {
    policy.otherGameCardOn = false;
    expect(build().state.visible, isFalse);
    policy.otherGameCardOn = true;
    games.cardClosed = true;
    expect(build().state.visible, isFalse);
    games.cardClosed = false;
    games.isAvailable = false;
    expect(build().state.visible, isFalse);
    expect(analytics.events, isEmpty);
  });

  test('closing is remembered on the phone', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await SharedPreferences.getInstance();
    final repository = OtherGamesRepositoryImpl(OtherGamesLocalService(prefs));
    expect(repository.cardClosed, isFalse);

    await repository.closeCard();

    expect(
      OtherGamesRepositoryImpl(OtherGamesLocalService(prefs)).cardClosed,
      isTrue,
    );
  });

  test('the link leads to the game on Google Play', () {
    final uri = OtherGamesRepositoryImpl.storeUri;
    expect(uri.host, 'play.google.com');
    expect(uri.queryParameters['id'], 'com.nb.trainswitcher');
  });

  for (final locale in AppLocalizations.supportedLocales) {
    testWidgets('opens the store and closes for good, small phone, $locale',
        (tester) async {
      tester.view.physicalSize = const Size(320, 640);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await tester.pumpWidget(
        BlocProvider(
          create: (_) => build(),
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
                child: OtherGameSection(),
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(tester.takeException(), isNull);

      await tester.tap(find.text('Train Switcher'));
      expect(games.opened, 1);
      expect(find.byType(OtherGameCard), findsOneWidget);

      await tester.tap(find.byIcon(Icons.close));
      await tester.pumpAndSettle();
      expect(find.byType(OtherGameCard), findsNothing);
      expect(games.cardClosed, isTrue);
      expect(analytics.events,
          ['other_game_shown', 'other_game_open', 'other_game_close']);
    });
  }
}
