import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sofey/app/theme/tokens.dart';
import 'package:sofey/services/llm/llm_service.dart';

GoRouter buildSofeyRouter({required int Function() readAvailableRamMb}) {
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
                builder: (_, __) => _StagePlaceholder(
                  title: 'Together',
                  useVideoLoop: LlmService.shouldPlayAvatarVideo(
                    availableRamMb: readAvailableRamMb(),
                  ),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/talk',
                builder: (_, __) => _StagePlaceholder(
                  title: 'Talk',
                  useVideoLoop: LlmService.shouldPlayAvatarVideo(
                    availableRamMb: readAvailableRamMb(),
                  ),
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/her',
                builder: (_, __) => const _StagePlaceholder(
                  title: 'Her',
                  useVideoLoop: false,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/routines',
                builder: (_, __) => const _StagePlaceholder(
                  title: 'Routines',
                  useVideoLoop: false,
                ),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: '/engine',
                builder: (_, __) => const _StagePlaceholder(
                  title: 'Engine',
                  useVideoLoop: false,
                ),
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

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).extension<SofeyTokens>()!;
    return Scaffold(
      backgroundColor: t.bg,
      body: shell,
      bottomNavigationBar: NavigationBar(
        backgroundColor: t.surface,
        indicatorColor: t.accentSoft,
        selectedIndex: shell.currentIndex,
        onDestinationSelected: (index) => shell.goBranch(
          index,
          initialLocation: index == shell.currentIndex,
        ),
        destinations: const [
          NavigationDestination(icon: Icon(Icons.forum_outlined), label: 'Together'),
          NavigationDestination(icon: Icon(Icons.graphic_eq), label: 'Talk'),
          NavigationDestination(icon: Icon(Icons.auto_awesome_outlined), label: 'Her'),
          NavigationDestination(icon: Icon(Icons.schedule_outlined), label: 'Routines'),
          NavigationDestination(icon: Icon(Icons.memory_outlined), label: 'Engine'),
        ],
      ),
    );
  }
}

class _StagePlaceholder extends StatelessWidget {
  const _StagePlaceholder({required this.title, required this.useVideoLoop});

  final String title;
  final bool useVideoLoop;

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context).extension<SofeyTokens>()!;
    return SafeArea(
      child: Center(
        child: Text(
          useVideoLoop ? '$title · MP4 Mood Loop' : '$title · Orb Fallback',
          style: t.title.copyWith(color: t.text),
        ),
      ),
    );
  }
}
