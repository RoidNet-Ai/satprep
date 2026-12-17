import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:satprep/features/home/presentation/pages/home_page.dart';
import 'package:satprep/features/settings/presentation/providers/settings_provider.dart';
import 'package:satprep/l10n/app_localizations.dart';

/// Tabs whose content is legitimately the same in English and Arabic
/// (for example pages of English-only study material).
const _sameInBoth = <int>{};

List<String> _texts(WidgetTester tester) => tester
    .widgetList<Text>(
      find.descendant(
        of: find.byType(IndexedStack),
        matching: find.byType(Text),
      ),
    )
    .map((t) => t.data ?? t.textSpan?.toPlainText() ?? '')
    .toList();

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('every tab re-renders in the new language after a switch', (
    tester,
  ) async {
    SharedPreferences.setMockInitialValues({});
    tester.view.physicalSize = const Size(1080, 2400);
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(
      ProviderScope(
        child: Consumer(
          builder: (c, ref, _) {
            return MaterialApp(
              locale: ref.watch(localeStateProvider) ?? const Locale('en'),
              supportedLocales: AppLocalizations.supportedLocales,
              localizationsDelegates: const [
                AppLocalizations.delegate,
                GlobalMaterialLocalizations.delegate,
                GlobalWidgetsLocalizations.delegate,
                GlobalCupertinoLocalizations.delegate,
              ],
              home: const HomePage(),
            );
          },
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    const enLabels = ['Map', 'Vocab', 'Module', 'Plan'];
    const arLabels = ['الخريطة', 'مفردات', 'وحدة', 'خطة'];
    final tabs = enLabels.length;
    expect(tabs, greaterThan(1));

    // Visit every tab first so each page has been built in English.
    final before = <List<String>>[];
    for (var i = 0; i < tabs; i++) {
      await tester.tap(find.text(enLabels[i]).last);
      await tester.pump(const Duration(milliseconds: 300));
      before.add(_texts(tester));
    }

    final container = ProviderScope.containerOf(
      tester.element(find.byType(HomePage)),
    );
    await container
        .read(localeStateProvider.notifier)
        .setLocale(const Locale('ar'));
    await tester.pump(const Duration(milliseconds: 300));

    final same = <int>{};
    for (var i = 0; i < tabs; i++) {
      await tester.tap(find.text(arLabels[i]).last);
      await tester.pump(const Duration(milliseconds: 300));
      if (_texts(tester).join('|') == before[i].join('|')) same.add(i);
    }
    // Overflow warnings from the test font are not what this test checks.
    tester.takeException();
    // ignore: avoid_print
    print('SAME_TABS $same');
    expect(
      same,
      _sameInBoth,
      reason: 'tabs that did not re-render after the language switch',
    );
  });
}
