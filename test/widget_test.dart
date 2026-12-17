import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:satprep/core/config/app_routes.dart';
import 'package:satprep/core/theme/app_theme.dart';
import 'package:satprep/features/home/presentation/pages/home_page.dart';
import 'package:satprep/features/premium/presentation/pages/paywall_page.dart';
import 'package:satprep/l10n/app_localizations.dart';

Widget _app(Widget home, {String initial = '/home'}) {
  final router = GoRouter(
    initialLocation: initial,
    routes: [
      GoRoute(path: '/home', builder: (_, __) => const HomePage()),
      GoRoute(path: '/start', builder: (_, __) => home),
      GoRoute(
        path: AppRoutes.paywall,
        builder: (_, state) {
          final discount = state.uri.queryParameters['offer'] == 'discount';
          return PaywallPage(
            key: ValueKey('paywall-$discount'),
            discount: discount,
          );
        },
      ),
      GoRoute(path: AppRoutes.settings, builder: (_, __) => const Scaffold()),
    ],
  );
  return ProviderScope(
    child: MaterialApp.router(
      locale: const Locale('en'),
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: AppTheme.light,
      routerConfig: router,
    ),
  );
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('quest map shows stations with free and locked counts',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(const HomePage()));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.text('Score Quest'), findsOneWidget);
    expect(find.text('Reading'), findsOneWidget);
    expect(find.text('Writing'), findsOneWidget);
    expect(find.textContaining('35 free of 100'), findsWidgets);
    expect(find.textContaining('65 locked'), findsWidgets);
    // Rewarded entry visible before free exhaustion.
    expect(find.textContaining('Watch a video, open +10'), findsWidgets);
  });

  testWidgets('tapping Start opens a question and answering shows solution',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(const HomePage()));
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('Start').first);
    await tester.pump(const Duration(milliseconds: 400));
    // A question is open: option stickers A-D exist.
    expect(find.byKey(const Key('option-0')), findsOneWidget);
    await tester.tap(find.byKey(const Key('option-0')));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('Worked solution'), findsOneWidget);
    expect(find.text('Next question'), findsOneWidget);
  });

  testWidgets('closing paywall shows discount, closing that goes home',
      (tester) async {
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app(const PaywallPage(), initial: '/start'));
    await tester.pump(const Duration(milliseconds: 300));
    expect(find.textContaining('Go Pro'), findsOneWidget);
    await tester.tap(find.byKey(const Key('paywall-close')));
    await tester.pumpAndSettle();
    expect(find.textContaining('student discount'), findsOneWidget);
    await tester.tap(find.byKey(const Key('paywall-close')));
    await tester.pumpAndSettle();
    expect(find.text('Score Quest'), findsOneWidget);
  });
}
