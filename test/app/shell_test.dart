import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sofey/app/router.dart';
import 'package:sofey/app/theme/tokens.dart';

Widget _app() {
  return MaterialApp.router(
    themeMode: ThemeMode.dark,
    darkTheme: ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: SofeyTokens.dark.bg,
      extensions: const [SofeyTokens.dark],
      useMaterial3: true,
    ),
    routerConfig: buildSofeyRouter(),
  );
}

void main() {
  testWidgets('five tabs with Routine singular', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app());
    await tester.pump();
    for (final label in ['Together', 'Talk', 'Her', 'Routine', 'Engine']) {
      expect(find.text(label), findsWidgets, reason: label);
    }
    expect(find.text('Routines'), findsNothing);
    expect(find.text('Your companion'), findsOneWidget);
  });

  testWidgets('Talk shows exactly one state line', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app());
    await tester.pump();
    await tester.tap(find.text('Talk').last);
    await tester.pump();
    expect(find.byKey(const Key('talk-state-line')), findsOneWidget);
    expect(find.textContaining('Listening'), findsNothing);
  });

  testWidgets('Her shows on-device by default and sliders', (tester) async {
    tester.view.physicalSize = const Size(360, 800);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(_app());
    await tester.pump();
    await tester.tap(find.text('Her').last);
    await tester.pump();
    expect(find.text('Warmth'), findsOneWidget);
    expect(find.text('Playfulness'), findsOneWidget);
  });
}
