import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:sofey/app/app_state.dart';
import 'package:sofey/app/router.dart';
import 'package:sofey/app/theme/look.dart';
import 'package:sofey/features/settings/data/engine_prefs.dart';
import 'package:sofey/features/settings/data/imported_models.dart';
import 'package:sofey/features/settings/data/online_budget.dart';
import 'package:sofey/features/settings/data/providers.dart';
import 'package:sofey/app/theme/tokens.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  SofeyLocalState.instance.load();
  EnginePrefs.instance.load();
  ProviderStore.instance.load();
  OnlineBudget.instance.load();
  ImportedModelStore.instance.load();
  runApp(const ProviderScope(child: SofeyApp()));
}

ThemeData _sofeyTheme(SofeyTokens tokens, Brightness brightness) {
  return ThemeData(
    brightness: brightness,
    scaffoldBackgroundColor: tokens.bg,
    colorScheme: ColorScheme.fromSeed(
      seedColor: tokens.accent,
      brightness: brightness,
      primary: tokens.accent,
      onPrimary: tokens.bg,
      surface: tokens.surface,
      onSurface: tokens.text,
      error: tokens.danger,
    ),
    extensions: [tokens],
    useMaterial3: true,
  );
}

class SofeyApp extends StatefulWidget {
  const SofeyApp({super.key});

  @override
  State<SofeyApp> createState() => _SofeyAppState();
}

class _SofeyAppState extends State<SofeyApp> {
  // A launch opens on the welcome screen, then Start talking leads into
  // Talk. The five tabs are unchanged behind it.
  late final _router = buildSofeyRouter(initialLocation: '/welcome');

  @override
  void dispose() {
    _router.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Rebuilds when the day/night switch flips or a colour theme is
    // selected in Background & Ambience, so a new theme applies at
    // runtime with no restart.
    return ListenableBuilder(
      listenable: Listenable.merge([sofeyThemeMode, SofeyLocalState.instance]),
      builder: (context, _) {
        // The theme picker in Settings swaps the palette every screen reads.
        SofeyLook.applyTheme(SofeyLocalState.instance.themeId);
        return MaterialApp.router(
        title: 'Sofey',
        debugShowCheckedModeBanner: false,
        themeMode: sofeyThemeMode.value,
        darkTheme:
            _sofeyTheme(SofeyLocalState.instance.theme.tokens, Brightness.dark),
        theme: _sofeyTheme(SofeyTokens.light, Brightness.light),
          routerConfig: _router,
        );
      },
    );
  }
}
