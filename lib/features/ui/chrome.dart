import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:sofey/app/portrait.dart';
import 'package:sofey/app/theme/look.dart';

/// The five tabs, in the one order the whole app uses.
enum SofeyTab { together, talk, her, routine, engine }

extension SofeyTabText on SofeyTab {
  String get label => switch (this) {
        SofeyTab.together => 'Together',
        SofeyTab.talk => 'Talk',
        SofeyTab.her => 'Her',
        SofeyTab.routine => 'Routine',
        SofeyTab.engine => 'Engine',
      };
}

// ------------------------------------------------------------------ icons

/// Muse's five line icons, drawn as paths so every screen carries exactly the
/// same glyph at the same weight. No Material icon stands in for them.
class SofeyNavIcon extends StatelessWidget {
  const SofeyNavIcon({
    super.key,
    required this.tab,
    required this.color,
    this.size = 24,
    this.stroke = 1.7,
  });

  final SofeyTab tab;
  final Color color;
  final double size;
  final double stroke;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _NavIconPainter(tab: tab, color: color, stroke: stroke),
      ),
    );
  }
}

class _NavIconPainter extends CustomPainter {
  const _NavIconPainter({
    required this.tab,
    required this.color,
    required this.stroke,
  });

  final SofeyTab tab;
  final Color color;
  final double stroke;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round
      ..color = color;

    switch (tab) {
      case SofeyTab.together:
        canvas.drawPath(_heart(w * 0.37, h * 0.46, w * 0.20), paint);
        canvas.drawPath(_heart(w * 0.63, h * 0.54, w * 0.20), paint);
        break;
      case SofeyTab.talk:
        final bubble = RRect.fromLTRBR(
          w * 0.12,
          h * 0.16,
          w * 0.88,
          h * 0.72,
          Radius.circular(w * 0.20),
        );
        canvas.drawRRect(bubble, paint);
        final tail = Path()
          ..moveTo(w * 0.34, h * 0.70)
          ..lineTo(w * 0.34, h * 0.90)
          ..lineTo(w * 0.52, h * 0.71);
        canvas.drawPath(tail, paint);
        for (var i = 0; i < 3; i++) {
          final x = w * (0.34 + i * 0.16);
          canvas.drawLine(Offset(x, h * 0.36), Offset(x, h * 0.52), paint);
        }
        break;
      case SofeyTab.her:
        canvas.drawCircle(Offset(w * 0.5, h * 0.34), w * 0.17, paint);
        final shoulders = Path()
          ..moveTo(w * 0.18, h * 0.80)
          ..cubicTo(w * 0.22, h * 0.55, w * 0.78, h * 0.55, w * 0.82, h * 0.80);
        canvas.drawPath(shoulders, paint);
        canvas.drawLine(Offset(w * 0.30, h * 0.88), Offset(w * 0.70, h * 0.88),
            paint);
        break;
      case SofeyTab.routine:
        canvas.drawCircle(Offset(w * 0.5, h * 0.5), w * 0.36, paint);
        canvas.drawLine(
            Offset(w * 0.5, h * 0.5), Offset(w * 0.5, h * 0.26), paint);
        canvas.drawLine(
            Offset(w * 0.5, h * 0.5), Offset(w * 0.68, h * 0.60), paint);
        break;
      case SofeyTab.engine:
        final chip = RRect.fromLTRBR(
          w * 0.24,
          h * 0.24,
          w * 0.76,
          h * 0.76,
          Radius.circular(w * 0.10),
        );
        canvas.drawRRect(chip, paint);
        canvas.drawRRect(
          RRect.fromLTRBR(
            w * 0.40,
            h * 0.40,
            w * 0.60,
            h * 0.60,
            Radius.circular(w * 0.04),
          ),
          paint,
        );
        for (final f in [0.34, 0.5, 0.66]) {
          canvas.drawLine(Offset(w * f, h * 0.10), Offset(w * f, h * 0.24),
              paint);
          canvas.drawLine(Offset(w * f, h * 0.76), Offset(w * f, h * 0.90),
              paint);
          canvas.drawLine(Offset(w * 0.10, h * f), Offset(w * 0.24, h * f),
              paint);
          canvas.drawLine(Offset(w * 0.76, h * f), Offset(w * 0.90, h * f),
              paint);
        }
        break;
    }
  }

  Path _heart(double cx, double cy, double s) {
    final p = Path()
      ..moveTo(cx, cy + s * 0.85)
      ..cubicTo(cx - s * 1.25, cy - s * 0.10, cx - s * 0.62, cy - s * 1.05, cx,
          cy - s * 0.34)
      ..cubicTo(cx + s * 0.62, cy - s * 1.05, cx + s * 1.25, cy - s * 0.10, cx,
          cy + s * 0.85)
      ..close();
    return p;
  }

  @override
  bool shouldRepaint(_NavIconPainter old) =>
      old.color != color || old.tab != tab || old.stroke != stroke;
}

// -------------------------------------------------------------- navigation

class SofeyNavBar extends StatelessWidget {
  const SofeyNavBar({super.key, required this.index, required this.onSelect});

  final int index;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    final tabs = SofeyTab.values;
    return Padding(
      padding: const EdgeInsets.fromLTRB(12, 4, 12, 8),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 6),
        decoration: BoxDecoration(
          color: SofeyLook.cardDeep.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(26),
          border: Border.all(color: SofeyLook.border),
        ),
        child: Row(
          children: [
            for (var i = 0; i < tabs.length; i++)
              Expanded(
                child: Semantics(
                  selected: i == index,
                  button: true,
                  label: tabs[i].label,
                  child: InkWell(
                    key: Key('nav-${tabs[i].name}'),
                    borderRadius: BorderRadius.circular(18),
                    onTap: () => onSelect(i),
                    child: Container(
                      padding: const EdgeInsets.symmetric(vertical: 6),
                      decoration: BoxDecoration(
                        color: i == index
                            ? SofeyLook.navPill
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(18),
                      ),
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          SofeyNavIcon(
                            tab: tabs[i],
                            color: i == index
                                ? SofeyLook.gold
                                : SofeyLook.muted,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            tabs[i].label,
                            maxLines: 1,
                            overflow: TextOverflow.clip,
                            style: TextStyle(
                              fontSize: 11.5,
                              height: 1.1,
                              fontWeight: i == index
                                  ? FontWeight.w700
                                  : FontWeight.w500,
                              color: i == index
                                  ? SofeyLook.gold
                                  : SofeyLook.muted,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Container(
                            width: 18,
                            height: 2,
                            decoration: BoxDecoration(
                              color: i == index
                                  ? SofeyLook.gold
                                  : Colors.transparent,
                              borderRadius: BorderRadius.circular(1),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------ pieces

/// The backdrop every tab sits on: one gradient, no per-screen colours.
class SofeyBackdrop extends StatelessWidget {
  const SofeyBackdrop({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: const BoxDecoration(gradient: SofeyLook.backdrop),
      child: child,
    );
  }
}

class SofeyScreen extends StatelessWidget {
  const SofeyScreen({
    super.key,
    required this.children,
    this.controller,
    this.padding = const EdgeInsets.fromLTRB(18, 8, 18, 16),
  });

  final List<Widget> children;
  final ScrollController? controller;
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      bottom: false,
      child: ListView(
        controller: controller,
        padding: padding,
        children: children,
      ),
    );
  }
}

class SofeyCard extends StatelessWidget {
  const SofeyCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.color,
    this.borderColor,
    this.radius = 20,
  });

  final Widget child;
  final EdgeInsets padding;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final body = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: color ?? SofeyLook.card,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(color: borderColor ?? SofeyLook.border),
      ),
      child: child,
    );
    if (onTap == null) return body;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(radius),
      child: body,
    );
  }
}

/// The peach-to-sky pill. One primary action per screen.
class SofeyPill extends StatelessWidget {
  const SofeyPill({
    super.key,
    required this.label,
    this.onTap,
    this.icon,
    this.dense = false,
    this.enabled = true,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool dense;
  final bool enabled;

  @override
  Widget build(BuildContext context) {
    return Opacity(
      opacity: enabled ? 1 : 0.45,
      child: InkWell(
        onTap: enabled ? onTap : null,
        borderRadius: BorderRadius.circular(24),
        child: Container(
          padding: EdgeInsets.symmetric(
              horizontal: dense ? 16 : 22, vertical: dense ? 9 : 14),
          decoration: const BoxDecoration(
            gradient: SofeyLook.pill,
            borderRadius: BorderRadius.all(Radius.circular(24)),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (icon != null) ...[
                Icon(icon, size: 18, color: SofeyLook.bgBottom),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontSize: dense ? 14 : 16,
                    fontWeight: FontWeight.w700,
                    color: SofeyLook.bgBottom,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Secondary action: same weight as any other secondary, never a filled
/// peach button competing with the primary.
class SofeyOutlineButton extends StatelessWidget {
  const SofeyOutlineButton({
    super.key,
    required this.label,
    this.onTap,
    this.icon,
    this.dense = false,
    this.color = SofeyLook.muted,
  });

  final String label;
  final VoidCallback? onTap;
  final IconData? icon;
  final bool dense;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(24),
      child: Container(
        padding: EdgeInsets.symmetric(
            horizontal: dense ? 14 : 20, vertical: dense ? 8 : 13),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(24),
          border: Border.all(color: SofeyLook.borderGold),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (icon != null) ...[
              Icon(icon, size: 16, color: color),
              const SizedBox(width: 6),
            ],
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: dense ? 13 : 15,
                  fontWeight: FontWeight.w600,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class SofeySectionLabel extends StatelessWidget {
  const SofeySectionLabel(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    return Text(
      text.toUpperCase(),
      style: SofeyLook.label.copyWith(color: color ?? SofeyLook.muted),
    );
  }
}

class SofeyHeader extends StatelessWidget {
  const SofeyHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.trailing,
  });

  final String title;
  final String? subtitle;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: SofeyLook.display),
              if (subtitle != null) ...[
                const SizedBox(height: 2),
                Text(subtitle!, style: SofeyLook.caption),
              ],
            ],
          ),
        ),
        if (trailing != null) trailing!,
      ],
    );
  }
}

/// A round status pill, e.g. "On this phone".
class SofeyStatusPill extends StatelessWidget {
  const SofeyStatusPill({
    super.key,
    required this.label,
    this.dotColor = SofeyLook.sky,
  });

  final String label;
  final Color dotColor;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: SofeyLook.cardDeep.withValues(alpha: 0.75),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: SofeyLook.border),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 8,
            height: 8,
            decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
          ),
          const SizedBox(width: 8),
          Text(label,
              style: const TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: SofeyLook.text)),
        ],
      ),
    );
  }
}

/// The dashed "portrait pending" slot. Engine and Routine both mark the same
/// absence the same way; the label says it once.
class SofeyPendingPortrait extends StatelessWidget {
  const SofeyPendingPortrait({
    super.key,
    this.size = 54,
    this.label = 'Pending',
  });

  final double size;
  final String label;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: const _DashedBoxPainter(),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.person_outline,
                  size: size * 0.34, color: SofeyLook.muted),
              const SizedBox(height: 2),
              Text(
                label,
                style: const TextStyle(
                    fontSize: 8.5,
                    height: 1,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.4,
                    color: SofeyLook.muted),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _DashedBoxPainter extends CustomPainter {
  const _DashedBoxPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.3
      ..color = SofeyLook.muted.withValues(alpha: 0.65);
    final rrect = RRect.fromRectAndRadius(
      Offset.zero & size,
      Radius.circular(size.width * 0.22),
    );
    const dash = 4.0;
    const gap = 3.5;
    for (final metric in _path(rrect).computeMetrics()) {
      var distance = 0.0;
      while (distance < metric.length) {
        final next = math.min(distance + dash, metric.length);
        canvas.drawPath(metric.extractPath(distance, next), paint);
        distance = next + gap;
      }
    }
  }

  Path _path(RRect rrect) => Path()..addRRect(rrect);

  @override
  bool shouldRepaint(_DashedBoxPainter oldDelegate) => false;
}

/// Sofey's portrait, cropped to whatever box the board asks for.
class SofeyPortrait extends StatelessWidget {
  const SofeyPortrait({
    super.key,
    this.width,
    this.height,
    this.radius = 24,
    this.alignment = Alignment.topCenter,
    this.border = true,
  });

  final double? width;
  final double? height;
  final double radius;
  final Alignment alignment;
  final bool border;

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Container(
        width: width,
        height: height,
        decoration: BoxDecoration(
          border: border
              ? Border.all(color: SofeyLook.borderGold.withValues(alpha: 0.6))
              : null,
          borderRadius: BorderRadius.circular(radius),
        ),
        child: Image.memory(
          sofeyPortraitBytes,
          key: const Key('sofey-portrait'),
          fit: BoxFit.cover,
          alignment: alignment,
          cacheWidth: 900,
          gaplessPlayback: true,
        ),
      ),
    );
  }
}

/// Small selectable chip used under the chat ("Reflect on today").
class SofeyChip extends StatelessWidget {
  const SofeyChip({super.key, required this.label, this.onTap});

  final String label;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: SofeyLook.cardDeep.withValues(alpha: 0.7),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: SofeyLook.border),
        ),
        child: Text(label,
            style: const TextStyle(fontSize: 13.5, color: SofeyLook.text)),
      ),
    );
  }
}
