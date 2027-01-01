import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:sofey/app/app_state.dart';
import 'package:sofey/app/router.dart';
import 'package:sofey/app/theme/look.dart';
import 'package:sofey/features/welcome/welcome_screen.dart';

Widget _app({String initialLocation = '/welcome'}) {
  return MaterialApp.router(
    themeMode: ThemeMode.dark,
    darkTheme: ThemeData(
      brightness: Brightness.dark,
      scaffoldBackgroundColor: SofeyLook.bgBottom,
      useMaterial3: true,
    ),
    routerConfig: buildSofeyRouter(initialLocation: initialLocation),
  );
}

void _size(WidgetTester tester) {
  tester.view.physicalSize = const Size(390, 900);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
}

void main() {
  setUp(() {
    SofeyLocalState.instance.welcomeSeen = false;
  });

  testWidgets('the welcome screen is what a launch opens on', (tester) async {
    _size(tester);
    await tester.pumpWidget(_app());
    await tester.pump();

    expect(find.byKey(const Key('welcome-plate')), findsOneWidget);
    expect(find.byKey(const Key('welcome-figure')), findsOneWidget);
    expect(find.text('Sofey'), findsWidgets);
    expect(find.byKey(const Key('welcome-waveform')), findsOneWidget);
    expect(find.byKey(const Key('welcome-start')), findsOneWidget);
    expect(find.byKey(const Key('welcome-scene')), findsOneWidget);

    // The tabs are behind it, not on it.
    expect(find.byKey(const Key('nav-together')), findsNothing);
  });

  testWidgets('first open gets the first line, a later open gets the other',
      (tester) async {
    _size(tester);
    await tester.pumpWidget(_app());
    await tester.pump();
    expect(find.text(WelcomeScreen.firstOpenLine), findsOneWidget);
    expect(find.text(WelcomeScreen.returningLine), findsNothing);

    // A fresh launch after the welcome has been passed.
    await tester.pumpWidget(const SizedBox.shrink());
    SofeyLocalState.instance.welcomeSeen = true;
    await tester.pumpWidget(_app());
    await tester.pump();
    expect(find.text(WelcomeScreen.returningLine), findsOneWidget);
    expect(find.text(WelcomeScreen.firstOpenLine), findsNothing);
  });

  testWidgets('Start talking leads into Talk and remembers the visit',
      (tester) async {
    _size(tester);
    await tester.pumpWidget(_app());
    await tester.pump();

    expect(SofeyLocalState.instance.welcomeSeen, isFalse);
    await tester.tap(find.byKey(const Key('welcome-start')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.byKey(const Key('talk-state')), findsOneWidget);
    expect(find.byKey(const Key('talk-control-end')), findsOneWidget);
    expect(SofeyLocalState.instance.welcomeSeen, isTrue);
  });

  testWidgets('Choose a scene opens the scene picker', (tester) async {
    _size(tester);
    await tester.pumpWidget(_app());
    await tester.pump();

    await tester.tap(find.byKey(const Key('welcome-scene')));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 400));

    expect(find.text('Where you are with Sofey'), findsOneWidget);
    expect(SofeyLocalState.instance.welcomeSeen, isTrue);
  });
}
