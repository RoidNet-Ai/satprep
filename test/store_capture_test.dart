// App Store capture generator (not part of the default test run).
//   flutter test test/store_capture_test.dart --update-goldens
// Writes store_captures/solution_<lang>.png at 1170x2532: one question with the
// answer revealed and the worked solution open, which is the screen the store
// art shows. Copy them to store/ios/captures/<lang>.png.

import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:satprep/core/theme/app_theme.dart';
import 'package:satprep/features/quiz/data/sat_bank.dart';
import 'package:satprep/features/quiz/data/sat_model.dart';
import 'package:satprep/features/quiz/presentation/widgets/sat_runner.dart';
import 'package:satprep/l10n/app_localizations.dart';

Future<void> _loadFonts() async {
  final root = Platform.environment['FLUTTER_ROOT'];
  final icons = FontLoader('MaterialIcons')
    ..addFont(
      File(
        '$root/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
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
      debugShowCheckedModeBanner: false,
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

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUpAll(() async {
    SharedPreferences.setMockInitialValues({});
    await _loadFonts();
  });

  for (final lang in ['en', 'es', 'ar']) {
    testWidgets('store capture: solution $lang', (tester) async {
      tester.view.physicalSize = const Size(1170, 2532);
      tester.view.devicePixelRatio = 3.0;
      addTearDown(tester.view.reset);
      // Arabic runs RTL, so a Latin reading passage picks up bidi punctuation
      // artifacts; a math item renders cleanly in that layout.
      final q = lang == 'ar'
          ? satBank.firstWhere(
              (q) => !q.hard && !q.question.contains('?'),
              orElse: () => satBySkill(SatSkill.algebra).first,
            )
          : satBank.firstWhere((q) => !q.hard);
      await tester.pumpWidget(
        _wrap(SatRunner(questions: [q]), Locale(lang)),
      );
      await tester.pump(const Duration(milliseconds: 400));
      await tester.tap(find.text(q.options[q.answerIndex]));
      await tester.pump(const Duration(milliseconds: 600));
      await tester.pumpAndSettle();
      await expectLater(
        find.byType(MaterialApp),
        matchesGoldenFile('store_captures/solution_$lang.png'),
      );
    });
  }
}
