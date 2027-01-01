import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sofey/app/app_state.dart';
import 'package:sofey/app/backgrounds.dart';
import 'package:sofey/app/router.dart';
import 'package:sofey/app/theme/look.dart';
import 'package:sofey/app/theme/tokens.dart';

Widget _app() {
  return MaterialApp.router(
    themeMode: ThemeMode.dark,
    darkTheme: ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: SofeyLook.bgBottom,
      useMaterial3: true,
    ),
    routerConfig: buildSofeyRouter(),
  );
}

void main() {
  test('four art plates first, eight embedded scenes behind them', () {
    expect(SofeyBackgrounds.all.length, 12);
    expect(SofeyBackgrounds.defaultId, 'cafe');
    expect(SofeyBackgrounds.byId(null).label, 'Café');
    expect(SofeyBackgrounds.byId('nope').id, 'cafe');
    expect(SofeyBackgrounds.all.take(4).map((b) => b.id),
        ['cafe', 'sunset-coast', 'rainy-loft', 'pine-cabin']);
    for (final bg in SofeyBackgrounds.all) {
      if (bg.isAsset) {
        expect(bg.assetPath, endsWith('.jpg'), reason: bg.id);
        continue;
      }
      final bytes = bg.bytes;
      expect(bytes.length, greaterThan(10000), reason: bg.id);
      expect(String.fromCharCodes(bytes.sublist(0, 4)), 'RIFF', reason: bg.id);
      expect(String.fromCharCodes(bytes.sublist(8, 12)), 'WEBP', reason: bg.id);
    }
  });

  test('scene choice persists in local state', () async {
    final dir = await Directory.systemTemp.createTemp('sofey_bg_test');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/state.json');
    final state = SofeyLocalState.forTest(file);
    expect(state.backgroundId, 'cafe');
    expect(state.themeId, SofeyThemes.defaultId);
    await state.setBackground('night-city');
    final reloaded = SofeyLocalState.forTest(file);
    await reloaded.load();
    expect(reloaded.backgroundId, 'night-city');
    expect(reloaded.background.label, 'Night City');
  });

  test('privacy and reduced-effects choices persist', () async {
    final dir = await Directory.systemTemp.createTemp('sofey_prefs_test');
    addTearDown(() => dir.delete(recursive: true));
    final file = File('${dir.path}/state.json');
    final state = SofeyLocalState.forTest(file);
    await state.setMemoriesEnabled(false);
    await state.setReducedEffects(true);
    final reloaded = SofeyLocalState.forTest(file);
    await reloaded.load();
    expect(reloaded.memoriesEnabled, isFalse);
    expect(reloaded.reducedEffects, isTrue);
  });

  testWidgets('Together wears the stored scene', (tester) async {
    tester.view.physicalSize = const Size(390, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await SofeyLocalState.instance.setBackground('night-city');
    await tester.pumpWidget(_app());
    await tester.pump();
    expect(find.text('Scene · Night City'), findsOneWidget);
    await SofeyLocalState.instance.setBackground('rome-balcony');
  });
}
