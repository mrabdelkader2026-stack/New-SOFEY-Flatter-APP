import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sofey/app/app_state.dart';
import 'package:sofey/app/backgrounds.dart';
import 'package:sofey/app/router.dart';
import 'package:sofey/app/theme/tokens.dart';

Widget _app() {
  return MaterialApp.router(
    themeMode: ThemeMode.dark,
    darkTheme: ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: SofeyTokens.darkOlive.bg,
      extensions: const [SofeyTokens.darkOlive],
      useMaterial3: true,
    ),
    routerConfig: buildSofeyRouter(),
  );
}

void main() {
  test('eight embedded backgrounds, Rome Balcony default, real WebP bytes', () {
    expect(SofeyBackgrounds.all.length, 8);
    expect(SofeyBackgrounds.defaultId, 'rome-balcony');
    expect(SofeyBackgrounds.byId(null).label, 'Rome Balcony');
    expect(SofeyBackgrounds.byId('nope').id, 'rome-balcony');
    for (final bg in SofeyBackgrounds.all) {
      final bytes = bg.bytes;
      expect(bytes.length, greaterThan(10000), reason: bg.id);
      // RIFF....WEBP magic.
      expect(String.fromCharCodes(bytes.sublist(0, 4)), 'RIFF', reason: bg.id);
      expect(String.fromCharCodes(bytes.sublist(8, 12)), 'WEBP', reason: bg.id);
    }
  });

  test('background choice persists in local state', () async {
    final dir = await Directory.systemTemp.createTemp('sofey_bg_test');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/state.json');
    final state = SofeyLocalState.forTest(file);
    expect(state.backgroundId, 'rome-balcony');
    expect(state.themeId, SofeyThemes.defaultId);
    await state.setBackground('night-city');
    final reloaded = SofeyLocalState.forTest(file);
    await reloaded.load();
    expect(reloaded.backgroundId, 'night-city');
    expect(reloaded.background.label, 'Night City');
  });

  testWidgets('Together shows Rome Balcony default background', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app());
    await tester.pump();
    expect(find.byKey(const Key('together-background-rome-balcony')),
        findsOneWidget);
    expect(find.text('Rome Balcony'), findsWidgets);
  });

  testWidgets('Engine voice row opens in place, never jumps to Talk',
      (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app());
    await tester.pump();
    await tester.tap(find.text('Engine').last);
    await tester.pumpAndSettle();
    final row = find.byKey(const Key('engine-voice-speech-row'));
    await tester.scrollUntilVisible(row, 200,
        scrollable: find.byType(Scrollable).last);
    await tester.tap(row);
    await tester.pumpAndSettle();
    expect(find.textContaining('Voice settings are not in this build yet'),
        findsOneWidget);
    expect(find.byKey(const Key('talk-state-line')), findsNothing);
  });
}
