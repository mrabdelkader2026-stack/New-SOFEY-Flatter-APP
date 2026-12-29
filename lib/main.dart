import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sofey/app/app_state.dart';
import 'package:sofey/app/router.dart';
import 'package:sofey/app/theme/tokens.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SofeyLocalState.instance.load();
  runApp(const ProviderScope(child: SofeyApp()));
}

class SofeyApp extends StatefulWidget {
  const SofeyApp({super.key});

  @override
  State<SofeyApp> createState() => _SofeyAppState();
}

class _SofeyAppState extends State<SofeyApp> {
  late final _router = buildSofeyRouter();

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<ThemeMode>(
      valueListenable: sofeyThemeMode,
      builder: (context, mode, _) => MaterialApp.router(
        title: 'Sofey',
        debugShowCheckedModeBanner: false,
        themeMode: mode,
        darkTheme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: SofeyTokens.dark.bg,
          extensions: const [SofeyTokens.dark],
          useMaterial3: true,
        ),
        theme: ThemeData(
          brightness: Brightness.light,
          scaffoldBackgroundColor: SofeyTokens.light.bg,
          extensions: const [SofeyTokens.light],
          useMaterial3: true,
        ),
        routerConfig: _router,
      ),
    );
  }
}
