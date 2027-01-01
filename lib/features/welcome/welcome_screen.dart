import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:sofey/app/app_state.dart';
import 'package:sofey/app/backgrounds.dart';
import 'package:sofey/app/theme/look.dart';

/// The first screen of every open, before the five tabs.
///
/// Her, full-bleed on the rainy loft plate, with one line of welcome, the
/// waveform that marks her voice, one white pill and one quiet way to the
/// scene picker. Nothing here is a call: the pill opens Talk, which says
/// plainly that calling is not wired yet.
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  /// What she says the first time the app is opened.
  static const String firstOpenLine = 'Quietly here, on your phone.';

  /// What she says on every open after that.
  static const String returningLine = 'Missed you. Ready when you are.';

  /// The plate this screen always uses, whatever scene is selected.
  static const String plateId = 'rainy-loft';

  void _start(BuildContext context) {
    SofeyLocalState.instance.markWelcomeSeen();
    context.go('/talk');
  }

  void _chooseScene(BuildContext context) {
    SofeyLocalState.instance.markWelcomeSeen();
    context.go('/together/scene');
  }

  @override
  Widget build(BuildContext context) {
    final state = SofeyLocalState.instance;
    final scene = SofeyBackgrounds.byId(plateId);
    final line = state.welcomeSeen ? returningLine : firstOpenLine;
    return Scaffold(
      backgroundColor: SofeyLook.bgBottom,
      body: Stack(
        fit: StackFit.expand,
        children: [
          scene.image(
            key: const Key('welcome-plate'),
            fit: BoxFit.cover,
            alignment: Alignment.center,
          ),
          if (scene.isAsset)
            Align(
              alignment: Alignment.bottomCenter,
              child: FractionallySizedBox(
                heightFactor: 0.88,
                child: Opacity(
                  opacity: scene.figureOpacity,
                  child: ColorFiltered(
                    colorFilter:
                        ColorFilter.mode(scene.figureTint, BlendMode.modulate),
                    child: Image.asset(
                      SofeyBackgrounds.figureAsset,
                      key: const Key('welcome-figure'),
                      fit: BoxFit.contain,
                      alignment: Alignment.bottomCenter,
                      gaplessPlayback: true,
                    ),
                  ),
                ),
              ),
            ),
          // The plate stays visible; the scrim only buys the words their
          // contrast at the top and the bottom.
          const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x66000000), Color(0x00000000)],
                stops: [0.0, 0.35],
              ),
            ),
          ),
          DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  SofeyLook.bgBottom.withValues(alpha: 0.0),
                  SofeyLook.bgBottom.withValues(alpha: 0.72),
                  SofeyLook.bgBottom.withValues(alpha: 0.96),
                ],
                stops: const [0.42, 0.72, 1.0],
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(26, 18, 26, 22),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Spacer(),
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Text(
                        'Sofey',
                        style: SofeyLook.display.copyWith(
                          fontSize: 42,
                          letterSpacing: -1.0,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Container(
                        width: 9,
                        height: 9,
                        decoration: BoxDecoration(
                          color: SofeyLook.gold,
                          shape: BoxShape.circle,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Text(
                    line,
                    key: const Key('welcome-line'),
                    style: SofeyLook.body.copyWith(
                      fontSize: 16.5,
                      height: 1.35,
                      color: SofeyLook.text.withValues(alpha: 0.88),
                    ),
                  ),
                  const SizedBox(height: 20),
                  SizedBox(
                    height: 26,
                    width: 168,
                    child: CustomPaint(
                      key: const Key('welcome-waveform'),
                      painter: const _WelcomeWave(),
                    ),
                  ),
                  const SizedBox(height: 26),
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: Material(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(27),
                      child: InkWell(
                        key: const Key('welcome-start'),
                        borderRadius: BorderRadius.circular(27),
                        onTap: () => _start(context),
                        child: Center(
                          child: Text(
                            'Start talking',
                            style: TextStyle(
                              fontSize: 16.5,
                              fontWeight: FontWeight.w700,
                              color: SofeyLook.bgBottom,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Center(
                    child: TextButton(
                      key: const Key('welcome-scene'),
                      onPressed: () => _chooseScene(context),
                      child: Text(
                        'Choose a scene',
                        style: SofeyLook.caption.copyWith(
                          color: SofeyLook.muted,
                          decoration: TextDecoration.underline,
                          decorationColor: SofeyLook.muted,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// The two-tone line that stands for her voice: peach into sky, the same
/// pair every waveform in the app uses.
class _WelcomeWave extends CustomPainter {
  const _WelcomeWave();

  static const _bars = <double>[
    0.30, 0.52, 0.78, 0.44, 0.92, 0.60, 0.36, 0.72, 0.50, 0.84,
    0.40, 0.66, 0.90, 0.52, 0.32, 0.70, 0.46, 0.80, 0.56, 0.38,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final gap = size.width / _bars.length;
    final paint = Paint()
      ..strokeCap = StrokeCap.round
      ..strokeWidth = gap * 0.36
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
  bool shouldRepaint(_WelcomeWave oldDelegate) => false;
}
