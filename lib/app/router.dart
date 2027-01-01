import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sofey/app/app_state.dart';
import 'package:sofey/app/theme/look.dart';
import 'package:sofey/features/engine/engine_screen.dart';
import 'package:sofey/features/her/her_screen.dart';
import 'package:sofey/features/routine/routine_screen.dart';
import 'package:sofey/features/scene/scene_picker.dart';
import 'package:sofey/features/settings/settings_screen.dart';
import 'package:sofey/features/talk/talk_screen.dart';
import 'package:sofey/features/together/together_screen.dart';
import 'package:sofey/features/welcome/welcome_screen.dart';
import 'package:sofey/features/ui/chrome.dart';

/// The app's routes. The app itself opens on `/welcome`, so the welcome
/// screen comes before the five tabs; the default here is the shell, which
/// is what a test that is not about the welcome screen wants.
GoRouter buildSofeyRouter({String initialLocation = '/together'}) {
  return GoRouter(
    initialLocation: initialLocation,
    routes: [
      GoRoute(
        path: '/welcome',
        builder: (_, __) => const WelcomeScreen(),
      ),
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => SofeyShellScaffold(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/together',
                builder: (_, __) => const TogetherScreen(),
                routes: [
                  GoRoute(
                    path: 'scene',
                    builder: (_, __) => const ScenePickerScreen(),
                  ),
                ],
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/talk',
                builder: (_, __) => const TalkScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/her',
                builder: (_, __) => const HerScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/routine',
                builder: (_, __) => const RoutineScreen(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/engine',
                builder: (_, __) => const EngineScreen(),
                routes: [
                  GoRoute(
                    path: 'settings',
                    builder: (_, __) => const SettingsScreen(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

/// The shell: one gradient behind every tab, one nav bar, five tabs.
class SofeyShellScaffold extends StatelessWidget {
  const SofeyShellScaffold({super.key, required this.shell});

  final StatefulNavigationShell shell;

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: SofeyLocalState.instance,
      builder: (context, _) {
        final flat = SofeyLocalState.instance.reducedEffects;
        // Tell Engine when its tab becomes visible so it re-checks the models
        // on this phone (the indexed stack keeps it alive while hidden), and
        // Together when it comes back so it re-reads the model file.
        WidgetsBinding.instance.addPostFrameCallback((_) {
          sofeyEngineTabVisible.value =
              shell.currentIndex == SofeyTab.engine.index;
          sofeyActiveTabIndex.value = shell.currentIndex;
        });
        return DecoratedBox(
          decoration: BoxDecoration(
            color: flat ? SofeyLook.bgBottom : null,
            gradient: flat ? null : SofeyLook.backdrop,
          ),
          child: Scaffold(
            backgroundColor: Colors.transparent,
            body: shell,
            bottomNavigationBar: SafeArea(
              top: false,
              child: SofeyNavBar(
                index: shell.currentIndex,
                onSelect: (index) => shell.goBranch(
                  index,
                  initialLocation: index == shell.currentIndex,
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}
