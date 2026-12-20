import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:satprep/core/theme/app_theme.dart';
import 'package:satprep/features/vocab/presentation/pages/vocab_page.dart';
import 'package:satprep/features/quiz/presentation/pages/module_page.dart';
import 'package:satprep/features/quiz/presentation/pages/drills_page.dart';
import 'package:satprep/l10n/app_localizations.dart';

/// Store screenshots: run `flutter test --update-goldens test/screenshot_test.dart`,
/// then copy test/goldens/*.png into fastlane metadata. Set STORE_SHOTS=1.
Future<void> _loadFonts() async {
  final icons = FontLoader('MaterialIcons')
    ..addFont(
      File(
        '${Platform.environment['FLUTTER_ROOT']}/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
      ).readAsBytes().then((b) => ByteData.view(b.buffer)),
    );
  await icons.load();
  final dv = FontLoader('DejaVuSans')
    ..addFont(
      File('/usr/share/fonts/truetype/dejavu/DejaVuSans.ttf')
          .readAsBytes()
          .then((b) => ByteData.view(b.buffer)),
    );
  await dv.load();
  for (final w in ['Regular', 'Bold', 'ExtraBold', 'Light']) {
    final loader = FontLoader('Almarai')
      ..addFont(
        File('assets/fonts/almarai/Almarai-$w.ttf')
            .readAsBytes()
            .then((b) => ByteData.view(b.buffer)),
      );
    await loader.load();
  }
}

Widget _wrap(Widget child, Locale locale) {
  return ProviderScope(
    child: MaterialApp(
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: const [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: AppTheme.light,
      home: Scaffold(body: child),
    ),
  );
}

Future<void> _shoot(
  WidgetTester tester,
  Widget page,
  String name, {
  Locale locale = const Locale('en'),
}) async {
  tester.view.physicalSize = const Size(1080, 2400);
  tester.view.devicePixelRatio = 3.0;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(_wrap(page, locale));
  await tester.pump(const Duration(milliseconds: 300));
  await expectLater(find.byType(Scaffold), matchesGoldenFile('goldens/$name'));
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({
      'upsc_acc': ['algebra|1', 'algebra|1', 'data|0', 'geometry|1'],
    });
    await _loadFonts();
  });

  testWidgets('screenshot: Drills EN', (tester) async {
    await _shoot(tester, const DrillsPage(), 'drills_en.png');
  });

  testWidgets('screenshot: Module EN', (tester) async {
    await _shoot(tester, const ModulePage(), 'module_en.png');
  });

  testWidgets('screenshot: Vocab EN', (tester) async {
    await _shoot(tester, const VocabPage(), 'vocab_en.png');
  });

  testWidgets('screenshot: Drills AR', (tester) async {
    await _shoot(
      tester,
      const DrillsPage(),
      'drills_ar.png',
      locale: const Locale('ar'),
    );
  });
}
