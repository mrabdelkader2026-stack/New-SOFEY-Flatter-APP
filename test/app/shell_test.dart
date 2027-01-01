import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sofey/app/app_state.dart';
import 'package:sofey/app/router.dart';
import 'package:sofey/app/theme/look.dart';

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

void _size(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  setUp(() {
    SofeyLocalState.instance.memoriesEnabled = true;
    SofeyLocalState.instance.reducedEffects = false;
    SofeyLocalState.instance.morningChat = true;
  });

  testWidgets('the five tabs, Routine singular, one look', (tester) async {
    _size(tester);
    await tester.pumpWidget(_app());
    await tester.pump();

    for (final label in ['Together', 'Talk', 'Her', 'Routine', 'Engine']) {
      expect(find.text(label), findsWidgets, reason: label);
    }
    expect(find.text('Routines'), findsNothing);

    // Together is home: the scene plate with the full figure on it, the
    // composer, the scene pill.
    expect(find.byKey(const Key('together-scene-figure')), findsOneWidget);
    expect(find.byKey(const Key('together-scene-hero')), findsOneWidget);
    expect(find.byKey(const Key('together-composer')), findsOneWidget);
    expect(find.byKey(const Key('together-scene-pill')), findsOneWidget);
    expect(find.text('Sofey'), findsWidgets);
  });

  testWidgets('Together opens the scene picker and applies a scene',
      (tester) async {
    _size(tester);
    await tester.pumpWidget(_app());
    await tester.pump();

    await tester.tap(find.byKey(const Key('together-scene-pill')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Where you are with Sofey'), findsOneWidget);
    expect(find.byKey(const Key('scene-tile-night-city')), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('scene-tile-night-city')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('scene-tile-night-city')));
    await tester.pump();

    await tester.ensureVisible(find.text('Apply scene'));
    await tester.pump();
    await tester.tap(find.text('Apply scene'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(SofeyLocalState.instance.backgroundId, 'night-city');
    expect(find.textContaining('Night City'), findsWidgets);

    // Leave the app's stored scene where it was for other tests.
    await SofeyLocalState.instance.setBackground('rome-balcony');
  });

  testWidgets('Talk draws the four call states and says it is a preview',
      (tester) async {
    _size(tester);
    await tester.pumpWidget(_app());
    await tester.pump();

    await tester.tap(find.text('Talk').last);
    await tester.pump();

    expect(find.textContaining('calling is not wired yet'), findsOneWidget);
    for (final state in ['connecting', 'speaking', 'permission', 'ended']) {
      expect(find.byKey(Key('call-state-$state')), findsOneWidget);
    }
    expect(find.text('SOFEY IS SPEAKING'), findsOneWidget);

    await tester.tap(find.byKey(const Key('call-state-ended')));
    await tester.pump();
    expect(find.text('Call ended'), findsOneWidget);
    expect(find.text('Back to Together'), findsOneWidget);
  });

  testWidgets('Her lists the four rows and keeps the 72x72 thumbnail',
      (tester) async {
    _size(tester);
    await tester.pumpWidget(_app());
    await tester.pump();

    await tester.tap(find.text('Her').last);
    await tester.pump();

    expect(find.byKey(const Key('her-personality-row')), findsOneWidget);
    expect(find.byKey(const Key('her-voice-row')), findsOneWidget);
    expect(find.byKey(const Key('her-memories-row')), findsOneWidget);
    expect(find.byKey(const Key('her-background-row')), findsOneWidget);
    expect(
        find.byKey(const Key('her-background-thumb-rome-balcony')),
        findsOneWidget);
    expect(find.text('Calm'), findsOneWidget);
  });

  testWidgets('Routine switches save a real choice', (tester) async {
    _size(tester);
    await tester.pumpWidget(_app());
    await tester.pump();

    await tester.tap(find.text('Routine').last);
    await tester.pump();

    expect(find.text('Morning boost'), findsOneWidget);
    expect(find.text('Start now'), findsOneWidget);

    final before = SofeyLocalState.instance.morningChat;
    await tester.tap(find.byType(Switch).first);
    await tester.pump();
    expect(SofeyLocalState.instance.morningChat, !before);
  });

  testWidgets('Engine marks the missing portrait and keeps real switches',
      (tester) async {
    _size(tester);
    await tester.pumpWidget(_app());
    await tester.pump();

    await tester.tap(find.text('Engine').last);
    await tester.pump();

    expect(find.byKey(const Key('engine-core-card')), findsOneWidget);
    expect(find.byKey(const Key('engine-model-card')), findsOneWidget);
    expect(find.text('Sofey Neural Core'), findsOneWidget);
    expect(find.text('Pending'), findsOneWidget);

    await tester.ensureVisible(find.byKey(const Key('engine-effects-switch')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('engine-effects-switch')));
    await tester.pump();
    expect(SofeyLocalState.instance.reducedEffects, isTrue);

    await tester.ensureVisible(find.byKey(const Key('engine-privacy-switch')));
    await tester.pump();
    await tester.tap(find.byKey(const Key('engine-privacy-switch')));
    await tester.pump();
    expect(SofeyLocalState.instance.memoriesEnabled, isFalse);

    SofeyLocalState.instance.memoriesEnabled = true;
    SofeyLocalState.instance.reducedEffects = false;
  });
}
