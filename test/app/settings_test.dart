import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sofey/app/app_state.dart';
import 'package:sofey/app/router.dart';
import 'package:sofey/app/theme/look.dart';
import 'package:sofey/app/theme/tokens.dart';
import 'package:sofey/features/settings/data/engine_prefs.dart';
import 'package:sofey/features/settings/data/online_budget.dart';
import 'package:sofey/features/settings/data/providers.dart';

Widget _app() => MaterialApp.router(
      themeMode: ThemeMode.dark,
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: SofeyLook.bgBottom,
        useMaterial3: true,
      ),
      routerConfig: buildSofeyRouter(),
    );

void _size(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

Future<void> _openSettings(WidgetTester tester) async {
  await tester.tap(find.text('Engine').last);
  await tester.pump();
  await tester.tap(find.byKey(const Key('engine-settings-button')));
  await tester.pump();
  await tester.pump(const Duration(milliseconds: 400));
}

void main() {
  setUp(() {
    EnginePrefs.instance.resetForTest();
    ProviderStore.instance.resetForTest();
    OnlineBudget.instance.resetForTest();
    SofeyLocalState.instance.themeId = SofeyThemeId.violetBoard;
  });

  test('the theme picker really swaps the palette', () {
    SofeyLook.applyTheme(SofeyThemeId.violetBoard);
    expect(SofeyLook.bgTop, const Color(0xFF2A2352));
    expect(SofeyLook.gold, const Color(0xFFF0C48A));

    SofeyLook.applyTheme(SofeyThemeId.navyBoard);
    expect(SofeyLook.bgTop, const Color(0xFF16265C));
    expect(SofeyLook.gold, const Color(0xFFE8B86A));
    expect(SofeyLook.card, const Color(0xFF1C264A));
    expect(SofeyLook.userBubble, const Color(0xFF16265C));

    SofeyLook.applyTheme(SofeyThemeId.darkOlive);
    expect(SofeyLook.bgTop, const Color(0xFF1E2517));

    SofeyLook.applyTheme(SofeyThemeId.violetBoard);
  });

  testWidgets('Engine opens Settings, and Settings carries the sections',
      (tester) async {
    _size(tester);
    await tester.pumpWidget(_app());
    await tester.pump();
    await _openSettings(tester);

    expect(find.text('Settings'), findsWidgets);
    expect(find.text('APPEARANCE'), findsOneWidget);
    expect(find.byKey(const Key('settings-scenes-row')), findsOneWidget);

    final list = find.byType(Scrollable).last;
    await tester.scrollUntilVisible(find.text('ENGINE'), 200, scrollable: list);
    await tester.pump();
    expect(find.text('ENGINE'), findsOneWidget);
    expect(find.byKey(const Key('routing-auto')), findsOneWidget);

    await tester.scrollUntilVisible(find.byKey(const Key('settings-import-row')),
        200, scrollable: list);
    await tester.pump();
    expect(find.byKey(const Key('settings-import-row')), findsOneWidget);
  });

  testWidgets('choosing a theme stores it', (tester) async {
    _size(tester);
    await tester.pumpWidget(_app());
    await tester.pump();
    await _openSettings(tester);

    final list = find.byType(Scrollable).last;
    await tester.scrollUntilVisible(
        find.byKey(const Key('theme-dark-olive')), 120, scrollable: list);
    await tester.pump();
    await tester.tap(find.byKey(const Key('theme-dark-olive')));
    await tester.pump();

    expect(SofeyLocalState.instance.themeId, SofeyThemeId.darkOlive);
  });

  testWidgets('routing and threads are real choices', (tester) async {
    _size(tester);
    await tester.pumpWidget(_app());
    await tester.pump();
    await _openSettings(tester);

    final list = find.byType(Scrollable).last;
    await tester.scrollUntilVisible(
        find.byKey(const Key('routing-online')), 150, scrollable: list);
    await tester.pump();
    await tester.tap(find.byKey(const Key('routing-online')));
    await tester.pump();
    expect(EnginePrefs.instance.routing, EngineRouting.online);

    await tester.scrollUntilVisible(
        find.byKey(const Key('settings-threads-up')), 150, scrollable: list);
    await tester.pump();
    await tester.tap(find.byKey(const Key('settings-threads-up')));
    await tester.pump();
    expect(EnginePrefs.instance.cpuThreads, 2);
    await tester.tap(find.byKey(const Key('settings-threads-up')));
    await tester.pump();
    expect(EnginePrefs.instance.cpuThreads, 3);
  });

  testWidgets('a provider can be added and given a key', (tester) async {
    _size(tester);
    await tester.pumpWidget(_app());
    await tester.pump();
    await _openSettings(tester);

    final list = find.byType(Scrollable).last;
    await tester.scrollUntilVisible(
        find.byKey(const Key('settings-add-provider')), 150, scrollable: list);
    await tester.pump();
    await tester.tap(find.byKey(const Key('settings-add-provider')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    // The eight presets from the old app.
    expect(find.byKey(const Key('preset-google')), findsOneWidget);
    expect(find.byKey(const Key('preset-groq')), findsOneWidget);

    await tester.tap(find.byKey(const Key('preset-groq')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byKey(const Key('provider-key-field')), findsOneWidget);
    await tester.enterText(
        find.byKey(const Key('provider-key-field')), 'gsk-test-123456');
    await tester.tap(find.byKey(const Key('provider-save')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(ProviderStore.instance.entries.length, 1);
    expect(ProviderStore.instance.firstConfigured?.key, 'gsk-test-123456');
  });
}
