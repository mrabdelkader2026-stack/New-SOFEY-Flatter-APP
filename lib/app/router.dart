import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sofey/app/app_state.dart';
import 'package:sofey/app/theme/tokens.dart';
import 'package:sofey/features/stage/stage_screens.dart';
import 'package:sofey/features/talk/talk_screen.dart';

GoRouter buildSofeyRouter() {
  return GoRouter(
    initialLocation: '/together',
    routes: [
      StatefulShellRoute.indexedStack(
        builder: (context, state, shell) => _SofeyShellScaffold(shell: shell),
        branches: [
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/together',
                builder: (_, __) => const TogetherScreen(),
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
              ),
            ],
          ),
        ],
      ),
    ],
  );
}

class _SofeyShellScaffold extends StatelessWidget {
  const _SofeyShellScaffold({required this.shell});

  final StatefulNavigationShell shell;

  static const _tabs = [
    (Icons.home_outlined, 'Together'),
    (Icons.graphic_eq, 'Talk'),
    (Icons.person_outline, 'Her'),
    (Icons.calendar_month_outlined, 'Routine'),
    (Icons.memory_outlined, 'Engine'),
  ];

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).extension<SofeyTokens>()!;
    // Tell Engine when its tab becomes visible so it re-checks the models
    // on this phone (the indexed stack keeps it alive while hidden).
    WidgetsBinding.instance.addPostFrameCallback((_) {
      sofeyEngineTabVisible.value = shell.currentIndex == _tabs.length - 1;
    });
    return Scaffold(
      backgroundColor: t.bg,
      body: shell,
      bottomNavigationBar: Container(
        color: t.bg,
        child: SafeArea(
          top: false,
          child: SizedBox(
            height: 68,
            child: Row(
              children: [
                for (var i = 0; i < _tabs.length; i++)
                  Expanded(
                    child: InkWell(
                      onTap: () => shell.goBranch(
                        i,
                        initialLocation: i == shell.currentIndex,
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(
                            _tabs[i].$1,
                            size: 26,
                            color: i == shell.currentIndex
                                ? t.accent
                                : t.textMuted,
                          ),
                          const SizedBox(height: 3),
                          Text(
                            _tabs[i].$2,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: TextStyle(
                              fontSize: 12.5,
                              fontWeight: i == shell.currentIndex
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: i == shell.currentIndex
                                  ? t.accent
                                  : t.textMuted,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Container(
                            width: 6,
                            height: 6,
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              color: i == shell.currentIndex
                                  ? t.accent
                                  : Colors.transparent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
