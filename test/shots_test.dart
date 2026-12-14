import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:lahja/app.dart';
import 'package:lahja/core/providers.dart';
import 'package:lahja/core/theme.dart';
import 'package:lahja/core/tokens.dart';
import 'package:lahja/models/dialect.dart';
import 'package:lahja/models/translation.dart';
import 'package:lahja/services/translator.dart';
import 'package:lahja/state/app_state.dart';
import 'package:lahja/ui/pages/detail_page.dart';
import 'package:lahja/ui/pages/onboarding_page.dart';
import 'package:lahja/ui/pages/settings_page.dart';
import 'package:lahja/ui/pages/translate_page.dart';

/// A translator that answers instantly, so the screens can be rendered with a
/// real result on them without touching the network.
class FakeTranslator extends Translator {
  FakeTranslator(this.answer);

  final String answer;

  @override
  Future<String> translate({
    required String text,
    required Dialect dialect,
    required String apiKey,
    required String baseUrl,
    required String model,
  }) async {
    await Future<void>.delayed(const Duration(milliseconds: 10));
    return answer;
  }
}

Future<void> loadFonts() async {
  final arabic = FontLoader('PlexArabic');
  for (final weight in ['Regular', 'Medium', 'SemiBold', 'Bold']) {
    arabic.addFont(rootBundle.load('assets/fonts/IBMPlexSansArabic-$weight.ttf'));
  }
  await arabic.load();

  final lucide = FontLoader('packages/lucide_icons_flutter/Lucide')
    ..addFont(rootBundle.load('packages/lucide_icons_flutter/assets/lucide.ttf'));
  await lucide.load();
}

final List<TranslationEntry> sampleHistory = [
  TranslationEntry(
    id: '1',
    source: 'صباح الخير يا صاحبي، عامل ايه النهاردة؟',
    output: 'صباح الخير يا صاحبي، كيف داير اليوم؟',
    dialect: Dialect.moroccan,
    createdAt: DateTime.now().subtract(const Duration(minutes: 24)),
    model: 'Google Gemini · gemini-3.1-flash-lite',
  ),
  TranslationEntry(
    id: '2',
    source: 'ممكن تجيبلي كوباية شاي من غير سكر',
    output: 'تقدر تجيبلي كاس تاي بلا سكر',
    dialect: Dialect.algerian,
    createdAt: DateTime.now().subtract(const Duration(hours: 3)),
    model: 'Google Gemini · gemini-3.1-flash-lite',
  ),
  TranslationEntry(
    id: '3',
    source: 'انا هتأخر عليك نص ساعة كمان، سامحني',
    output: 'غادي نتعطل عليك نص ساعة أخرى، سمح ليا',
    dialect: Dialect.moroccan,
    createdAt: DateTime.now().subtract(const Duration(days: 1, hours: 2)),
    model: 'Google Gemini · gemini-3.1-flash-lite',
  ),
  TranslationEntry(
    id: '4',
    source: 'يا عم انت شكلك سهرت امبارح، عينك حمرا',
    output: 'يا خويا باين عليك سهرت البارح، عينيك حمرين',
    dialect: Dialect.algerian,
    createdAt: DateTime.now().subtract(const Duration(days: 1, hours: 5)),
    model: 'Google Gemini · gemini-3.1-flash-lite',
  ),
];

Future<AppState> buildState({
  bool onboarded = true,
  ThemeMode theme = ThemeMode.light,
  List<TranslationEntry>? history,
  String? answer,
}) async {
  final providers = [
    ProviderConfig.defaults[0].copyWith(key: 'test-key'),
    ProviderConfig.defaults[1],
    ProviderConfig.defaults[2],
  ];
  SharedPreferences.setMockInitialValues({
    'onboarded': onboarded,
    'themeMode': theme.index,
    'dialect': 'moroccan',
    'providers': ProviderConfig.encodeList(providers),
    'history': jsonEncode((history ?? sampleHistory).map((e) => e.toJson()).toList()),
  });
  final state = AppState(
    translator: FakeTranslator(answer ?? 'كيف داير يا صاحبي، واش راك لاباس؟'),
  );
  await state.load();
  return state;
}

Future<void> setSurface(WidgetTester tester) async {
  tester.view.physicalSize = const Size(804, 1748);
  tester.view.devicePixelRatio = 2;
  addTearDown(tester.view.reset);
}

/// Pumps a fixed number of frames instead of settling: a spinner on screen
/// animates forever, so pumpAndSettle would never return.
Future<void> shoot(WidgetTester tester, String name) async {
  for (var i = 0; i < 6; i++) {
    await tester.pump(const Duration(milliseconds: 80));
  }
  await expectLater(
    find.byType(MaterialApp),
    matchesGoldenFile('goldens/$name.png'),
  );
}

Future<void> pumpApp(WidgetTester tester, AppState state) async {
  await tester.pumpWidget(LahjaApp(state: state));
  await tester.pump(const Duration(milliseconds: 400));
  await tester.pump(const Duration(milliseconds: 400));
}

/// Types the text, runs the translation, and pumps frames until the result is
/// on screen. Never settles, because the loading state animates.
Future<void> translateNow(
  WidgetTester tester,
  AppState state,
  String text,
  Dialect dialect,
) async {
  await tester.enterText(find.byType(TextField).first, text);
  await tester.pump(const Duration(milliseconds: 120));
  final future = state.translate(text, dialect);
  for (var i = 0; i < 8; i++) {
    await tester.pump(const Duration(milliseconds: 60));
  }
  await future;
  await tester.pump(const Duration(milliseconds: 200));
}

void main() {
  setUpAll(() async {
    await loadFonts();
  });

  testWidgets('01 onboarding', (tester) async {
    await setSurface(tester);
    final state = await buildState(onboarded: false);
    await pumpApp(tester, state);
    await shoot(tester, '01_onboarding');
  });

  testWidgets('02 home empty light', (tester) async {
    await setSurface(tester);
    final state = await buildState(history: []);
    await pumpApp(tester, state);
    await shoot(tester, '02_home_empty_light');
  });

  testWidgets('03 home result light', (tester) async {
    await setSurface(tester);
    final state = await buildState(history: []);
    await pumpApp(tester, state);
    await translateNow(
      tester,
      state,
      'صباح الخير يا صاحبي، عامل ايه النهاردة؟',
      Dialect.moroccan,
    );
    await shoot(tester, '03_home_result_light');
  });

  testWidgets('04 home result dark', (tester) async {
    await setSurface(tester);
    final state = await buildState(history: [], theme: ThemeMode.dark);
    await pumpApp(tester, state);
    await translateNow(
      tester,
      state,
      'ممكن تجيبلي كوباية شاي من غير سكر',
      Dialect.algerian,
    );
    await shoot(tester, '04_home_result_dark');
  });

  testWidgets('05 history', (tester) async {
    await setSurface(tester);
    final state = await buildState();
    await pumpApp(tester, state);
    await tester.tap(find.text('السجل'));
    await tester.pump(const Duration(milliseconds: 300));
    await shoot(tester, '05_history');
  });

  testWidgets('06 detail', (tester) async {
    await setSurface(tester);
    final state = await buildState();
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.light),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: DetailPage(state: state, entry: sampleHistory.first),
        ),
      ),
    );
    await shoot(tester, '06_detail');
  });

  testWidgets('07 settings', (tester) async {
    await setSurface(tester);
    final state = await buildState();
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.light),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            backgroundColor: AppColors.light.bg,
            body: SettingsPage(state: state, embedded: false),
          ),
        ),
      ),
    );
    await shoot(tester, '07_settings');
  });

  testWidgets('08 settings dark', (tester) async {
    await setSurface(tester);
    final state = await buildState(theme: ThemeMode.dark);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.dark),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            backgroundColor: AppColors.dark.bg,
            body: SettingsPage(state: state, embedded: false),
          ),
        ),
      ),
    );
    await shoot(tester, '08_settings_dark');
  });

  testWidgets('09 onboarding third slide', (tester) async {
    await setSurface(tester);
    final state = await buildState(onboarded: false);
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.light),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: OnboardingPage(state: state),
        ),
      ),
    );
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(find.text('تخطي'));
    await tester.pump(const Duration(milliseconds: 300));
    await shoot(tester, '09_onboarding_done');
  });

  testWidgets('11 narrow phone dark', (tester) async {
    tester.view.physicalSize = const Size(720, 1600);
    tester.view.devicePixelRatio = 2;
    addTearDown(tester.view.reset);
    final state = await buildState(history: [], theme: ThemeMode.dark);
    await pumpApp(tester, state);
    await translateNow(
      tester,
      state,
      'ممكن تجيبلي كوباية شاي من غير سكر',
      Dialect.algerian,
    );
    await shoot(tester, '11_narrow_dark');
  });

  testWidgets('10 home offline cache notice', (tester) async {
    await setSurface(tester);
    final state = await buildState();
    await tester.pumpWidget(
      MaterialApp(
        debugShowCheckedModeBanner: false,
        theme: buildTheme(Brightness.light),
        home: Directionality(
          textDirection: TextDirection.rtl,
          child: Scaffold(
            backgroundColor: AppColors.light.bg,
            body: TranslatePage(state: state, onNavigate: (_) {}),
          ),
        ),
      ),
    );
    await translateNow(
      tester,
      state,
      'صباح الخير يا صاحبي، عامل ايه النهاردة؟',
      Dialect.moroccan,
    );
    await shoot(tester, '10_home_cached');
  });
}
