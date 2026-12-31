import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sofey/app/app_state.dart';
import 'package:sofey/app/backgrounds.dart';
import 'package:sofey/app/theme/look.dart';
import 'package:sofey/features/ui/chrome.dart';

/// Scene picker: where you are with Sofey.
///
/// This one is real. The scenes are the stills already inside the app; Apply
/// stores the choice on this phone and Together comes back wearing it.
class ScenePickerScreen extends StatefulWidget {
  const ScenePickerScreen({super.key});

  @override
  State<ScenePickerScreen> createState() => _ScenePickerScreenState();
}

class _ScenePickerScreenState extends State<ScenePickerScreen> {
  String? _selected;

  static const Map<String, String> _moods = {
    'rome-balcony': 'Calm',
    'rome-balcony-evening': 'Deep talk',
    'balcony-embrace': 'Playful',
    'venice-umbrella': 'Deep talk',
    'snow-mountains': 'Focus',
    'cafe-together': 'Playful',
    'night-stairs': 'Sleep',
    'night-city': 'Focus',
  };

  static String moodOf(SofeyBackground bg) => _moods[bg.id] ?? 'Calm';

  @override
  Widget build(BuildContext context) {
    final state = SofeyLocalState.instance;
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) {
        final scenes = SofeyBackgrounds.all;
        final current = state.background;
        final selected = SofeyBackgrounds.byId(_selected ?? current.id);
        return SafeArea(
          bottom: false,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 16),
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  InkWell(
                    key: const Key('scene-back'),
                    onTap: () => context.go('/together'),
                    borderRadius: BorderRadius.circular(22),
                    child: Container(
                      width: 44,
                      height: 44,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        border: Border.all(color: SofeyLook.border),
                      ),
                      child: const Icon(Icons.chevron_left,
                          color: SofeyLook.text),
                    ),
                  ),
                  const SizedBox(width: 14),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text('Scene', style: SofeyLook.display),
                        const SizedBox(height: 2),
                        Text('Where you are with Sofey',
                            style: SofeyLook.caption),
                      ],
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 18),
              if (scenes.length <= 1)
                _emptyState(context, current)
              else ...[
                _previewCard(selected, current),
                const SizedBox(height: 16),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: 12,
                  crossAxisSpacing: 12,
                  childAspectRatio: 1.16,
                  children: [
                    for (final bg in scenes) _tile(bg, current, selected),
                  ],
                ),
                const SizedBox(height: 20),
                Row(
                  children: [
                    Expanded(
                      child: SofeyOutlineButton(
                        key: const Key('scene-cancel'),
                        label: 'Cancel',
                        onTap: () => context.go('/together'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: SofeyPill(
                        label: 'Apply scene',
                        onTap: selected.id == current.id
                            ? null
                            : () async {
                                await state.setBackground(selected.id);
                                if (!context.mounted) return;
                                context.go('/together');
                              },
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Center(
                  child: Text(
                    'Apply returns to the same conversation.\nCancel keeps ${current.label}.',
                    textAlign: TextAlign.center,
                    style: SofeyLook.caption.copyWith(color: SofeyLook.faint),
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _previewCard(SofeyBackground selected, SofeyBackground current) {
    return SofeyCard(
      padding: const EdgeInsets.all(12),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: SizedBox(
              width: 108,
              height: 62,
              child: Image.memory(selected.bytes,
                  fit: BoxFit.cover, cacheWidth: 240),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text('Previewing', style: SofeyLook.goldLabel),
                const SizedBox(height: 4),
                Text(selected.label, style: SofeyLook.h2),
                const SizedBox(height: 2),
                Text('Current: ${current.label}', style: SofeyLook.caption),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _tile(
      SofeyBackground bg, SofeyBackground current, SofeyBackground selected) {
    final isCurrent = bg.id == current.id;
    final isSelected = bg.id == selected.id;
    return InkWell(
      key: Key('scene-tile-${bg.id}'),
      borderRadius: BorderRadius.circular(18),
      onTap: () => setState(() => _selected = bg.id),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(18),
          border: Border.all(
            color: isSelected ? SofeyLook.gold : SofeyLook.border,
            width: isSelected ? 1.6 : 1,
          ),
        ),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(17),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.memory(bg.bytes,
                  fit: BoxFit.cover,
                  cacheWidth: 400,
                  gaplessPlayback: true),
              const DecoratedBox(
                decoration: BoxDecoration(gradient: SofeyLook.tileFade),
              ),
              if (isCurrent)
                Positioned(
                  left: 10,
                  top: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: SofeyLook.bgBottom.withValues(alpha: 0.75),
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Text('CURRENT',
                        style: TextStyle(
                            fontSize: 9.5,
                            fontWeight: FontWeight.w800,
                            letterSpacing: 0.8,
                            color: SofeyLook.text)),
                  ),
                ),
              if (isSelected)
                Positioned(
                  right: 10,
                  top: 10,
                  child: Container(
                    width: 22,
                    height: 22,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: SofeyLook.peach,
                    ),
                    child: const Icon(Icons.check,
                        size: 14, color: SofeyLook.bgBottom),
                  ),
                ),
              Positioned(
                left: 12,
                right: 12,
                bottom: 10,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(bg.label,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                            fontSize: 16,
                            fontWeight: FontWeight.w700,
                            color: SofeyLook.text)),
                    Text(moodOf(bg),
                        style: SofeyLook.caption
                            .copyWith(color: SofeyLook.text.withValues(alpha: 0.75))),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _emptyState(BuildContext context, SofeyBackground current) {
    return Column(
      children: [
        SofeyCard(
          padding: const EdgeInsets.fromLTRB(18, 22, 18, 22),
          child: Column(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(12),
                child: SizedBox(
                  width: 108,
                  height: 62,
                  child: Image.memory(current.bytes,
                      fit: BoxFit.cover, cacheWidth: 240),
                ),
              ),
              const SizedBox(height: 16),
              Text('No other scenes on this phone yet',
                  textAlign: TextAlign.center, style: SofeyLook.h2),
              const SizedBox(height: 8),
              Text(
                'Sofey stays in ${current.label}. Nothing changes until a '
                'scene is available and you tap Apply.',
                textAlign: TextAlign.center,
                style: SofeyLook.caption,
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        SizedBox(
          width: double.infinity,
          child: SofeyOutlineButton(
            label: 'Back to Together',
            onTap: () => context.go('/together'),
          ),
        ),
      ],
    );
  }
}
