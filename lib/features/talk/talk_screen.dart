import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sofey/app/theme/look.dart';
import 'package:sofey/features/ui/chrome.dart';

/// The four call states from the board set.
enum CallState { connecting, speaking, permission, ended }

/// Talk: the full-screen call, her behind the controls.
///
/// This build draws the four states exactly as designed but does not run a
/// call: no microphone, no speech, no audio. The screen says so at the top and
/// offers the states as a preview, so nothing here can be mistaken for a
/// working call.
class TalkScreen extends StatefulWidget {
  const TalkScreen({super.key});

  @override
  State<TalkScreen> createState() => _TalkScreenState();
}

class _TalkScreenState extends State<TalkScreen> {
  CallState _state = CallState.speaking;
  bool _muted = false;
  bool _captions = true;
  bool _speaker = true;

  void _explain(String what) {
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
              Text(what, style: SofeyLook.h2),
              const SizedBox(height: 8),
              Text(
                'Voice calling is not wired in this build. The screen, its '
                'four states and its controls are here to be judged as a '
                'design; no call is placed and the microphone is never '
                'opened.',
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

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 0),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Sofey', style: SofeyLook.display),
                      const SizedBox(height: 2),
                      Text('Voice call', style: SofeyLook.caption),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: SofeyLook.border),
                  ),
                  child: Text(
                    _state == CallState.ended ? '4:12' : '03:58',
                    style: const TextStyle(
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: SofeyLook.text,
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 0),
            child: Row(
              children: [
                const Icon(Icons.info_outline, size: 14, color: SofeyLook.faint),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Preview of the call screen — calling is not wired yet.',
                    style: SofeyLook.caption.copyWith(color: SofeyLook.faint),
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: SingleChildScrollView(
              padding: const EdgeInsets.fromLTRB(18, 12, 18, 12),
              child: _state == CallState.ended ? _ended() : _live(),
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
            child: _previewSwitcher(),
          ),
        ],
      ),
    );
  }

  Widget _previewSwitcher() {
    return Row(
      children: [
        for (final entry in const {
          CallState.connecting: 'Connecting',
          CallState.speaking: 'Speaking',
          CallState.permission: 'Permission',
          CallState.ended: 'Ended',
        }.entries)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 2),
              child: InkWell(
                key: Key('call-state-${entry.key.name}'),
                onTap: () => setState(() => _state = entry.key),
                borderRadius: BorderRadius.circular(14),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  alignment: Alignment.center,
                  decoration: BoxDecoration(
                    color: _state == entry.key
                        ? SofeyLook.navPill
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: _state == entry.key
                          ? SofeyLook.borderGold
                          : SofeyLook.border,
                    ),
                  ),
                  child: Text(
                    entry.value,
                    style: TextStyle(
                      fontSize: 11.5,
                      fontWeight: FontWeight.w600,
                      color: _state == entry.key
                          ? SofeyLook.gold
                          : SofeyLook.faint,
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }

  Widget _live() {
    final speaking = _state == CallState.speaking;
    final connecting = _state == CallState.connecting;
    final permission = _state == CallState.permission;
    return Column(
      children: [
        SizedBox(
          height: 372,
          child: Stack(
            fit: StackFit.expand,
            children: [
              SofeyPortrait(height: 372, radius: 26),
              if (permission)
                Container(
                  decoration: BoxDecoration(
                    color: SofeyLook.bgBottom.withValues(alpha: 0.82),
                    borderRadius: BorderRadius.circular(26),
                  ),
                  padding: const EdgeInsets.all(24),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Container(
                        width: 64,
                        height: 64,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(color: SofeyLook.borderGold),
                        ),
                        child: const Icon(Icons.mic_none,
                            color: SofeyLook.gold, size: 28),
                      ),
                      const SizedBox(height: 18),
                      Text('Microphone access', style: SofeyLook.h2),
                      const SizedBox(height: 6),
                      Text(
                        'Sofey needs the microphone to hear you.\nNothing is recorded or sent off this phone.',
                        textAlign: TextAlign.center,
                        style: SofeyLook.caption,
                      ),
                      const SizedBox(height: 18),
                      SofeyPill(
                        label: 'Allow microphone',
                        dense: true,
                        onTap: () => _explain('Microphone access'),
                      ),
                    ],
                  ),
                )
              else
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.fromLTRB(18, 40, 18, 18),
                    decoration: const BoxDecoration(
                      borderRadius:
                          BorderRadius.vertical(bottom: Radius.circular(26)),
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [Color(0x00000000), Color(0xE60B0A1A)],
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: connecting
                                    ? SofeyLook.faint
                                    : SofeyLook.gold,
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              connecting
                                  ? 'CONNECTING'
                                  : (speaking
                                      ? 'SOFEY IS SPEAKING'
                                      : 'SOFEY IS LISTENING'),
                              style: SofeyLook.goldLabel,
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(
                          connecting
                              ? 'One moment — opening a line to Sofey.'
                              : '“You don’t have to fix it tonight. Sit with me a minute.”',
                          style: const TextStyle(
                            fontSize: 19,
                            height: 1.35,
                            fontWeight: FontWeight.w500,
                            color: SofeyLook.text,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(height: 26),
        SizedBox(
          height: 64,
          child: CustomPaint(
            painter: _WaveformPainter(active: speaking),
            size: const Size(double.infinity, 64),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          _captions
              ? 'Captions on · you can interrupt any time'
              : 'Captions off',
          style: SofeyLook.caption,
        ),
        const SizedBox(height: 22),
        Row(
          children: [
            Expanded(
              child: _control(
                icon: Icons.mic_none,
                title: 'Mute',
                value: _muted ? 'ON' : 'OFF',
                onTap: () => setState(() => _muted = !_muted),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _control(
                icon: Icons.closed_caption_outlined,
                title: 'Captions',
                value: _captions ? 'ON' : 'OFF',
                onTap: () => setState(() => _captions = !_captions),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _control(
                icon: Icons.volume_up_outlined,
                title: 'Speaker',
                value: _speaker ? 'ON' : 'OFF',
                onTap: () => setState(() => _speaker = !_speaker),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _control(
                icon: Icons.call_end,
                title: 'End',
                value: 'Call',
                danger: true,
                onTap: () => setState(() => _state = CallState.ended),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _ended() {
    return Column(
      children: [
        SizedBox(
          height: 372,
          child: Stack(
            fit: StackFit.expand,
            children: [
              SofeyPortrait(height: 372, radius: 26),
              Container(
                decoration: BoxDecoration(
                  color: SofeyLook.bgBottom.withValues(alpha: 0.55),
                  borderRadius: BorderRadius.circular(26),
                ),
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Text('Call ended', style: SofeyLook.display),
                    const SizedBox(height: 6),
                    Text('4:12 · kept in Together', style: SofeyLook.caption),
                    const SizedBox(height: 18),
                    Text(
                      '“Sleep on it. I’ll ask you about it tomorrow.”',
                      textAlign: TextAlign.center,
                      style: SofeyLook.body.copyWith(fontSize: 16),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),
        SizedBox(
          width: double.infinity,
          child: SofeyPill(
            label: 'Back to Together',
            onTap: () => context.go('/together'),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          width: double.infinity,
          child: SofeyOutlineButton(
            label: 'Call again',
            onTap: () => setState(() => _state = CallState.connecting),
          ),
        ),
      ],
    );
  }

  Widget _control({
    required IconData icon,
    required String title,
    required String value,
    required VoidCallback onTap,
    bool danger = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 4),
        decoration: BoxDecoration(
          color: danger
              ? SofeyLook.danger.withValues(alpha: 0.16)
              : SofeyLook.card.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
            color: danger
                ? SofeyLook.danger.withValues(alpha: 0.5)
                : SofeyLook.border,
          ),
        ),
        child: Column(
          children: [
            Icon(icon,
                size: 22,
                color: danger ? SofeyLook.danger : SofeyLook.text),
            const SizedBox(height: 8),
            Text(title,
                maxLines: 1,
                style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: SofeyLook.text)),
            const SizedBox(height: 2),
            Text(value,
                maxLines: 1,
                style: TextStyle(
                    fontSize: 11.5,
                    color: danger ? SofeyLook.danger : SofeyLook.muted)),
          ],
        ),
      ),
    );
  }
}

class _WaveformPainter extends CustomPainter {
  const _WaveformPainter({required this.active});

  final bool active;

  static const _bars = <double>[
    0.30, 0.55, 0.80, 0.45, 0.95, 0.62, 0.38, 0.75, 0.50, 0.88, 0.42, 0.68,
    0.92, 0.55, 0.34, 0.72, 0.48, 0.84, 0.58, 0.40, 0.78, 0.52, 0.66, 0.36,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final count = _bars.length;
    final gap = size.width / count;
    final barWidth = gap * 0.34;
    final paint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = barWidth
      ..shader = const LinearGradient(
        begin: Alignment.topCenter,
        end: Alignment.bottomCenter,
        colors: [SofeyLook.peach, SofeyLook.sky],
      ).createShader(Offset.zero & size);
    final mid = size.height / 2;
    for (var i = 0; i < count; i++) {
      final h = size.height * (_bars[i] * (active ? 1 : 0.45));
      final x = gap * i + gap / 2;
      canvas.drawLine(Offset(x, mid - h / 2), Offset(x, mid + h / 2), paint);
    }
  }

  @override
  bool shouldRepaint(_WaveformPainter old) => old.active != active;
}
