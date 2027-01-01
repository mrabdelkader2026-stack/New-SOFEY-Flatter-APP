import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sofey/app/app_state.dart';
import 'package:sofey/app/portrait.dart';
import 'package:sofey/app/theme/look.dart';
import 'package:sofey/features/ui/chrome.dart';

/// Talk: the call screen, to the layout of the mockup.
///
/// The call itself is not wired in this build, and the screen says so: the
/// timer stands at zero because no call is running, the caption card is
/// marked as a preview line, and the three controls that would need audio
/// explain themselves instead of pretending to work. Captions is the one
/// control that does something real, so it is the one that changes.
class TalkScreen extends StatefulWidget {
  const TalkScreen({super.key});

  @override
  State<TalkScreen> createState() => _TalkScreenState();
}

class _TalkScreenState extends State<TalkScreen> {
  bool _captions = true;

  void _explain(String title, String body, {String? action, VoidCallback? onAction}) {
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
              Text(title, style: SofeyLook.h2),
              const SizedBox(height: 8),
              Text(body, style: SofeyLook.body.copyWith(color: SofeyLook.muted)),
              const SizedBox(height: 16),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  if (action != null) ...[
                    SofeyPill(
                      label: action,
                      dense: true,
                      onTap: () {
                        Navigator.pop(ctx);
                        onAction?.call();
                      },
                    ),
                  ],
                  if (action == null)
                    SofeyPill(
                      label: 'Got it',
                      dense: true,
                      onTap: () => Navigator.pop(ctx),
                    ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _mute() {
    _explain(
      'Mute',
      'The microphone is never opened in this build, so there is nothing to '
      'mute. The control is here to be judged as part of the design.',
    );
  }

  void _speaker() {
    _explain(
      'Speaker',
      'No audio is played in this build, so the phone speaker and the earpiece '
      'behave the same: nothing comes out of either. The control is here to be '
      'judged as part of the design.',
    );
  }

  void _end() {
    _explain(
      'End',
      'There is no call to end. Calling is not wired yet, so this build places '
      'none and this button has nothing to hang up.',
      action: 'Back to Together',
      onAction: () => context.go('/together'),
    );
  }

  @override
  Widget build(BuildContext context) {
    final scene = SofeyLocalState.instance.background;
    return SafeArea(
      bottom: false,
      child: LayoutBuilder(
        builder: (context, box) {
          // A short phone tightens the ring and the gaps so every piece of
          // the layout, the four controls included, stays on screen. Nothing
          // is dropped to make it fit.
          final compact = box.maxHeight < 700;
          final gap = compact ? 10.0 : 16.0;
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 6, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Row(
                  children: [
                    const Spacer(),
                    InkWell(
                      key: const Key('talk-scene-chip'),
                      borderRadius: BorderRadius.circular(20),
                      onTap: () => context.go('/together/scene'),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 7),
                        decoration: BoxDecoration(
                          color: SofeyLook.cardDeep.withValues(alpha: 0.8),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(color: SofeyLook.border),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: SofeyLook.gold,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 7),
                            Text(
                              scene.label,
                              style: TextStyle(
                                fontSize: 12.5,
                                fontWeight: FontWeight.w600,
                                color: SofeyLook.text,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
                SizedBox(height: compact ? 8 : 14),
                Center(child: _portraitRing(compact ? 158 : 216)),
                SizedBox(height: compact ? 10 : 18),
                Center(
                  child: Text(
                    'Sofey',
                    key: const Key('talk-name'),
                    style: SofeyLook.display
                        .copyWith(fontSize: compact ? 30 : 34),
                  ),
                ),
                const SizedBox(height: 5),
                Center(
                  child: Text(
                    "Preview · calling isn't wired in this build",
                    key: const Key('talk-state'),
                    textAlign: TextAlign.center,
                    style: SofeyLook.caption,
                  ),
                ),
                SizedBox(height: compact ? 8 : 12),
                Center(
                  child: Text(
                    '00:00',
                    key: const Key('talk-timer'),
                    style: TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 2.0,
                      color: SofeyLook.gold,
                    ),
                  ),
                ),
                SizedBox(height: compact ? 8 : 16),
                SizedBox(
                  height: compact ? 40 : 54,
                  child: CustomPaint(
                    key: const Key('talk-waveform'),
                    painter: const _TalkWave(),
                  ),
                ),
                SizedBox(height: gap),
                if (_captions) _captionCard(compact),
                if (_captions) SizedBox(height: gap),
                _controls(compact),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _portraitRing(double size) {
    return SizedBox(
      key: const Key('talk-ring'),
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          // The glow that lifts her off the backdrop.
          Container(
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: RadialGradient(
                colors: [
                  SofeyLook.gold.withValues(alpha: 0.20),
                  SofeyLook.gold.withValues(alpha: 0.0),
                ],
                stops: const [0.70, 1.0],
              ),
            ),
          ),
          // The ring itself: gold through sky, one pass around her.
          Container(
            width: size - 8,
            height: size - 8,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              gradient: SweepGradient(
                colors: [
                  SofeyLook.gold,
                  SofeyLook.sky,
                  SofeyLook.goldDeep,
                  SofeyLook.gold,
                ],
              ),
            ),
          ),
          Container(
            width: size - 16,
            height: size - 16,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: SofeyLook.bgBottom,
            ),
          ),
          ClipOval(
            child: SizedBox(
              width: size - 20,
              height: size - 20,
              child: Image.memory(
                sofeyPortraitBytes,
                key: const Key('talk-portrait'),
                fit: BoxFit.cover,
                alignment: Alignment.topCenter,
                cacheWidth: 900,
                gaplessPlayback: true,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _captionCard(bool compact) {
    return Container(
      key: const Key('talk-caption'),
      padding: compact
          ? const EdgeInsets.fromLTRB(14, 10, 14, 12)
          : const EdgeInsets.fromLTRB(16, 13, 16, 15),
      decoration: BoxDecoration(
        color: SofeyLook.card.withValues(alpha: 0.9),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: SofeyLook.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 6,
                height: 6,
                decoration: BoxDecoration(
                  color: SofeyLook.faint,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 7),
              Text(
                'PREVIEW LINE',
                style: SofeyLook.label.copyWith(color: SofeyLook.faint),
              ),
            ],
          ),
          const SizedBox(height: 8),
          Text(
            'You don’t have to fix it tonight. Sit with me a minute.',
            style: TextStyle(
              fontSize: compact ? 15.5 : 17,
              height: 1.35,
              fontWeight: FontWeight.w500,
              color: SofeyLook.text,
            ),
          ),
        ],
      ),
    );
  }

  Widget _controls(bool compact) {
    return Container(
      key: const Key('talk-controls'),
      padding: EdgeInsets.symmetric(horizontal: 6, vertical: compact ? 6 : 10),
      decoration: BoxDecoration(
        color: SofeyLook.cardDeep.withValues(alpha: 0.92),
        borderRadius: BorderRadius.circular(26),
        border: Border.all(color: SofeyLook.border),
      ),
      child: Row(
        children: [
          Expanded(
            child: _control(
              id: 'mute',
              compact: compact,
              icon: Icons.mic_off_outlined,
              label: 'Mute',
              state: 'Off',
              onTap: _mute,
            ),
          ),
          Expanded(
            child: _control(
              id: 'captions',
              compact: compact,
              icon: Icons.closed_caption_outlined,
              label: 'Captions',
              state: _captions ? 'On' : 'Off',
              onTap: () => setState(() => _captions = !_captions),
            ),
          ),
          Expanded(
            child: _control(
              id: 'speaker',
              compact: compact,
              icon: Icons.volume_up_outlined,
              label: 'Speaker',
              state: 'Phone',
              onTap: _speaker,
            ),
          ),
          Expanded(
            child: _control(
              id: 'end',
              compact: compact,
              icon: Icons.call_end,
              label: 'End',
              state: 'No call',
              danger: true,
              onTap: _end,
            ),
          ),
        ],
      ),
    );
  }

  Widget _control({
    required String id,
    required IconData icon,
    required String label,
    required String state,
    required VoidCallback onTap,
    bool danger = false,
    bool compact = false,
  }) {
    final tint = danger ? SofeyLook.danger : SofeyLook.text;
    return InkWell(
      key: Key('talk-control-$id'),
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Padding(
        padding: EdgeInsets.symmetric(vertical: compact ? 5 : 8, horizontal: 2),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: compact ? 38 : 44,
              height: compact ? 38 : 44,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: danger
                    ? SofeyLook.danger.withValues(alpha: 0.18)
                    : SofeyLook.card.withValues(alpha: 0.9),
                border: Border.all(
                  color: danger
                      ? SofeyLook.danger.withValues(alpha: 0.55)
                      : SofeyLook.border,
                ),
              ),
              child: Icon(icon, size: 20, color: tint),
            ),
            SizedBox(height: compact ? 5 : 7),
            Text(
              label,
              maxLines: 1,
              style: TextStyle(
                fontSize: 12.5,
                fontWeight: FontWeight.w600,
                color: tint,
              ),
            ),
            const SizedBox(height: 2),
            Text(
              state,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.5,
                color: danger ? SofeyLook.danger : SofeyLook.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// The wide waveform: one bar per sample, peach into sky, the same pair the
/// welcome screen uses.
class _TalkWave extends CustomPainter {
  const _TalkWave();

  static const _bars = <double>[
    0.22, 0.40, 0.62, 0.34, 0.78, 0.46, 0.28, 0.58, 0.40, 0.70, 0.32, 0.52,
    0.84, 0.44, 0.26, 0.60, 0.38, 0.72, 0.48, 0.30, 0.66, 0.42, 0.56, 0.28,
    0.50, 0.74, 0.36, 0.62, 0.44, 0.24,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final gap = size.width / _bars.length;
    final paint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = gap * 0.34
      ..shader = LinearGradient(
        begin: Alignment.centerLeft,
        end: Alignment.centerRight,
        colors: [SofeyLook.peach, SofeyLook.sky],
      ).createShader(Offset.zero & size);
    final mid = size.height / 2;
    for (var i = 0; i < _bars.length; i++) {
      final h = size.height * _bars[i];
      final x = gap * i + gap / 2;
      canvas.drawLine(Offset(x, mid - h / 2), Offset(x, mid + h / 2), paint);
    }
  }

  @override
  bool shouldRepaint(_TalkWave oldDelegate) => false;
}
