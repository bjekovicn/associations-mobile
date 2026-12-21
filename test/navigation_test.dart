import 'package:associations/app/feedback/domain/repositories/feedback_repository.dart';
import 'package:associations/core/config/app_router.dart';
import 'package:associations/core/gen/l10n/app_localizations.dart';
import 'package:associations/core/theme/app_theme.dart';
import 'package:associations/ui/home/screens/information_screen.dart';
import 'package:associations/ui/shared/navigation/app_navigation.dart';
import 'package:associations/ui/shared/navigation/app_route.dart';
import 'package:associations/ui/shared/state/feedback/feedback_cubit.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

class _FakeFeedback implements FeedbackRepository {
  @override
  dynamic noSuchMethod(Invocation invocation) => super.noSuchMethod(invocation);
}

void main() {
  testWidgets('a route opens its screen and completes on the way back',
      (tester) async {
    final navigator = GlobalKey<NavigatorState>();
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => FeedbackCubit(_FakeFeedback()),
        child: MaterialApp(
          navigatorKey: navigator,
          theme: AppTheme.light,
          localizationsDelegates: const [
            AppLocalizations.delegate,
            ...GlobalMaterialLocalizations.delegates,
          ],
          supportedLocales: AppLocalizations.supportedLocales,
          onGenerateRoute: AppRouter.onGenerateRoute,
          home: const Text('home'),
        ),
      ),
    );

    var closed = false;
    navigator.currentState!
        .go(const InformationRoute())
        .then((_) => closed = true);
    await tester.pumpAndSettle();
    expect(find.byType(InformationScreen), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close));
    await tester.pumpAndSettle();
    expect(find.text('home'), findsOneWidget);
    expect(closed, isTrue);
  });

  test('an unknown route is left to the app, which opens at home', () {
    expect(
      AppRouter.onGenerateRoute(const RouteSettings(name: '/x')),
      isNull,
    );
  });
}
