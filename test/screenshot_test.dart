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
/// The icon font that ships with the Flutter SDK, found through FLUTTER_ROOT
/// rather than an absolute path in one machine's /tmp: that is a test which can
/// only pass where it was first run, and in CI it throws in setUpAll so every
/// frame in the run dies with it.
/// A harness font, read from the package. Never from the machine: a path that
/// exists on the machine that wrote the harness and not on the runner makes the
/// same tree pass and fail, and a frame drawn without the font looks right and
/// is wrong. Missing means the run stops here, naming the file.
File _harnessFont(String name) {
  final f = File('test/fonts/$name');
  if (!f.existsSync()) {
    fail(
      'Screenshot harness font missing: ${f.path}. The harness fonts are '
      'bundled in test/fonts/ so a run does not depend on the machine; commit '
      'the file or restore it from git history.',
    );
  }
  return f;
}

var _fontsLoaded = false;

Future<void> _loadFonts() async {
  final iconFile = _harnessFont('MaterialIcons-Regular.otf');
  final icons = FontLoader('MaterialIcons')
    ..addFont(
      iconFile.readAsBytes().then((b) => ByteData.view(b.buffer)),
    );
  await icons.load();
  final dv = FontLoader('DejaVuSans')
    ..addFont(
      _harnessFont('DejaVuSans.ttf').readAsBytes()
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
  if (!_fontsLoaded) {
    fail('screenshots: $name was drawn before the harness fonts loaded');
  }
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
      // A learner who watched three rewarded videos in Reading, so the first
      // station on the map is open far enough to look like a place you can
      // work in. Without this both stations on the frame read "65 locked" and
      // the store image says the app is a paywall with a demo attached.
      'rewarded_reading': 30,
    });
    await _loadFonts();
    _fontsLoaded = true;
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
