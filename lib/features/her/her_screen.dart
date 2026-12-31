import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sofey/app/app_state.dart';
import 'package:sofey/app/backgrounds.dart';
import 'package:sofey/app/theme/look.dart';
import 'package:sofey/features/ui/chrome.dart';

/// Her: who Sofey is on this phone — her portrait, her traits, and the four
/// things that shape her. Personality and Memories really save; Voice and
/// Background say plainly what they are.
class HerScreen extends StatelessWidget {
  const HerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final state = SofeyLocalState.instance;
    return ListenableBuilder(
      listenable: state,
      builder: (context, _) => SofeyScreen(
        children: [
          const SizedBox(height: 6),
          SofeyPortrait(height: 336, radius: 26),
          const SizedBox(height: 18),
          Text('Sofey', style: SofeyLook.display),
          const SizedBox(height: 4),
          Text('Warm, curious, a little playful', style: SofeyLook.body),
          const SizedBox(height: 10),
          Row(
            children: [
              for (final trait in const ['Calm', 'Playful', 'Deep talk']) ...[
                Text(trait, style: SofeyLook.caption),
                if (trait != 'Deep talk')
                  const Padding(
                    padding: EdgeInsets.symmetric(horizontal: 8),
                    child: Text('·', style: TextStyle(color: SofeyLook.faint)),
                  ),
              ],
            ],
          ),
          const SizedBox(height: 18),
          SofeyCard(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            child: Column(
              children: [
                _row(
                  context,
                  key: const Key('her-personality-row'),
                  title: 'Personality',
                  subtitle: 'Gentle and honest · 4 traits',
                  onTap: () => _openPersonality(context),
                ),
                const Divider(height: 1, color: SofeyLook.border),
                _row(
                  context,
                  key: const Key('her-voice-row'),
                  title: 'Voice',
                  subtitle: 'Soft and unhurried · ar-EG',
                  trailing: _playBadge(),
                  onTap: () => _explainVoice(context),
                ),
                const Divider(height: 1, color: SofeyLook.border),
                _row(
                  context,
                  key: const Key('her-memories-row'),
                  title: 'Memories',
                  subtitle: state.memories.isEmpty
                      ? 'Nothing kept yet'
                      : '${state.memories.length} '
                          '${state.memories.length == 1 ? 'thing' : 'things'} she keeps',
                  onTap: () => _openMemories(context),
                ),
                const Divider(height: 1, color: SofeyLook.border),
                _row(
                  context,
                  key: const Key('her-background-row'),
                  title: 'Background',
                  subtitle: state.background.label,
                  trailing: ClipRRect(
                    borderRadius: BorderRadius.circular(12),
                    child: SizedBox(
                      width: 72,
                      height: 72,
                      child: Image.memory(
                        state.background.bytes,
                        key: Key('her-background-thumb-${state.background.id}'),
                        fit: BoxFit.cover,
                        cacheWidth: 200,
                        gaplessPlayback: true,
                      ),
                    ),
                  ),
                  onTap: () => context.go('/together/scene'),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _playBadge() {
    return Container(
      width: 40,
      height: 40,
      decoration: const BoxDecoration(
        shape: BoxShape.circle,
        gradient: SofeyLook.pill,
      ),
      child: const Icon(Icons.play_arrow_rounded,
          color: SofeyLook.bgBottom, size: 22),
    );
  }

  Widget _row(
    BuildContext context, {
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Widget? trailing,
    Key? key,
  }) {
    return InkWell(
      key: key,
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 14),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: SofeyLook.cardTitle),
                  const SizedBox(height: 2),
                  Text(subtitle, style: SofeyLook.caption),
                ],
              ),
            ),
            if (trailing != null) ...[trailing, const SizedBox(width: 10)],
            const Icon(Icons.chevron_right, color: SofeyLook.muted),
          ],
        ),
      ),
    );
  }

  void _explainVoice(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: SofeyLook.card,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Voice', style: SofeyLook.h2),
              const SizedBox(height: 8),
              Text(
                'Voice settings are not in this build yet, so there is '
                'nothing to set here for now. The voice sample you heard '
                'about comes with the call work, and this row will play it '
                'when it lands.',
                style: SofeyLook.body.copyWith(color: SofeyLook.muted),
              ),
              const SizedBox(height: 16),
              Align(
                alignment: AlignmentDirectional.centerEnd,
                child: SofeyPill(
                  label: 'Got it',
                  dense: true,
                  onTap: () => Navigator.pop(ctx),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _openPersonality(BuildContext context) {
    final state = SofeyLocalState.instance;
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: SofeyLook.card,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: ListenableBuilder(
          listenable: state,
          builder: (context, _) => Padding(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Personality', style: SofeyLook.h2),
                const SizedBox(height: 4),
                Text('Saved on this phone. It shapes how she answers.',
                    style: SofeyLook.caption),
                const SizedBox(height: 12),
                _slider(context, 'Warmth', state.warmth,
                    (v) => state.setSlider('warmth', v)),
                _slider(context, 'Curiosity', state.curiosity,
                    (v) => state.setSlider('curiosity', v)),
                _slider(context, 'Encouragement', state.encouragement,
                    (v) => state.setSlider('encouragement', v)),
                _slider(context, 'Playfulness', state.playfulness,
                    (v) => state.setSlider('playfulness', v)),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _slider(
      BuildContext context, String label, double value, ValueChanged<double> onChanged) {
    return Row(
      children: [
        SizedBox(
          width: 118,
          child: Text(label, style: SofeyLook.body),
        ),
        Expanded(
          child: Slider(
            value: value,
            activeColor: SofeyLook.gold,
            inactiveColor: SofeyLook.cardAlt,
            thumbColor: SofeyLook.peach,
            onChanged: onChanged,
          ),
        ),
      ],
    );
  }

  void _openMemories(BuildContext context) {
    final state = SofeyLocalState.instance;
    final controller = TextEditingController();
    showModalBottomSheet<void>(
      context: context,
      backgroundColor: SofeyLook.card,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => SafeArea(
        child: Padding(
          padding: EdgeInsets.only(
            bottom: MediaQuery.of(ctx).viewInsets.bottom,
          ),
          child: ListenableBuilder(
            listenable: state,
            builder: (context, _) => Padding(
              padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Memories', style: SofeyLook.h2),
                  const SizedBox(height: 4),
                  Text('Stored on this phone. Delete any item, any time.',
                      style: SofeyLook.caption),
                  const SizedBox(height: 12),
                  if (state.memories.isEmpty)
                    Text('No memories yet — add one below.',
                        style: SofeyLook.caption
                            .copyWith(color: SofeyLook.faint))
                  else
                    ConstrainedBox(
                      constraints: const BoxConstraints(maxHeight: 260),
                      child: ListView(
                        shrinkWrap: true,
                        children: [
                          for (var i = 0; i < state.memories.length; i++)
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              title: Text(state.memories[i],
                                  style: SofeyLook.body),
                              trailing: IconButton(
                                tooltip: 'Delete memory',
                                icon: const Icon(Icons.delete_outline,
                                    color: SofeyLook.danger),
                                onPressed: () => state.deleteMemoryAt(i),
                              ),
                            ),
                        ],
                      ),
                    ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: TextField(
                          key: const Key('her-memory-field'),
                          controller: controller,
                          style: SofeyLook.body,
                          decoration: InputDecoration(
                            hintText: 'Something Sofey should remember…',
                            hintStyle: SofeyLook.caption
                                .copyWith(color: SofeyLook.faint),
                            filled: true,
                            fillColor: SofeyLook.cardDeep,
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(15),
                              borderSide:
                                  const BorderSide(color: SofeyLook.border),
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      InkWell(
                        key: const Key('her-memory-add'),
                        onTap: () {
                          state.addMemory(controller.text);
                          controller.clear();
                        },
                        borderRadius: BorderRadius.circular(22),
                        child: Container(
                          width: 44,
                          height: 44,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: SofeyLook.pill,
                          ),
                          child: const Icon(Icons.add,
                              color: SofeyLook.bgBottom),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Kept for the scene picker's empty state and for tests.
List<SofeyBackground> get sofeySceneList => SofeyBackgrounds.all;
