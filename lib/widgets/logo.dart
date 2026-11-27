import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:una/una.dart';
import 'package:una_dating/brand.dart';

/// The Una Dating mark — a heart with a spark beside it, on a tile in the
/// brand's rose-to-magenta gradient — and the wordmark beside it.
///
/// The same painter draws the web app's icons (see
/// `test/app_icons_test.dart`).
class DatingLogo extends StatelessWidget {
  const DatingLogo({this.onPressed, this.showWordmark = true, super.key});

  final VoidCallback? onPressed;
  final bool showWordmark;

  // A brand asset: off the theme's scales on purpose.
  static const _gap = 10.0;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final tile = theme.formFactor == FormFactor.mobile ? 30.0 : 32.0;
    final style = theme.textTheme.large.copyWith(
      fontSize: 21,
      height: 1,
      fontWeight: FontWeight.w800,
      letterSpacing: -.04 * 21,
      color: scheme.foreground,
    );
    final logo = Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox.square(
          dimension: tile,
          child: const CustomPaint(painter: DatingMarkPainter()),
        ),
        if (showWordmark) ...[
          const SizedBox(width: _gap),
          ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 140),
            child: Text.rich(
              TextSpan(
                children: [
                  const TextSpan(text: 'una'),
                  TextSpan(
                    text: 'dating',
                    style: style.copyWith(
                      color: scheme.tint,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
              maxLines: 1,
              softWrap: false,
              overflow: TextOverflow.clip,
              style: style,
            ),
          ),
        ],
      ],
    );
    if (onPressed == null) {
      return Semantics(
        label: 'Una Dating',
        child: ExcludeSemantics(child: logo),
      );
    }
    return Pressable(
      onPressed: onPressed,
      semanticLabel: 'Una Dating, discover',
      builder: (context, states) => FocusRing(
        visible: states.contains(WidgetState.focused),
        borderRadius: theme.radii.md,
        child: ExcludeSemantics(child: logo),
      ),
    );
  }
}

/// Paints the mark into its whole size: a rounded tile of the brand
/// gradient, a white heart a touch off-centre and a four-point spark above
/// its right shoulder.
class DatingMarkPainter extends CustomPainter {
  const DatingMarkPainter({this.radius = .28, this.inset = 0});

  /// The tile's corner radius, as a share of its side; 0 for a square
  /// (a maskable icon the platform crops itself).
  final double radius;

  /// How far the art sits in from the edges, as a share of the side.
  final double inset;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final rect = Offset.zero & Size.square(s);
    final tile = RRect.fromRectAndRadius(rect, Radius.circular(s * radius));
    canvas.drawRRect(
      tile,
      Paint()..shader = brandGradient.createShader(rect),
    );
    // A soft light from the top left, so the tile reads as a lozenge
    // rather than a flat square.
    canvas.drawRRect(
      tile,
      Paint()
        ..shader = const RadialGradient(
          center: Alignment(-.7, -.8),
          radius: 1.1,
          colors: [Color(0x40FFFFFF), Color(0x00FFFFFF)],
        ).createShader(rect),
    );

    final art = s * (1 - inset * 2);
    canvas.save();
    canvas.translate(s * inset, s * inset);
    canvas.scale(art / 100);

    // The heart: two lobes meeting at a soft point, tilted a little.
    canvas.save();
    canvas.translate(47, 54);
    canvas.rotate(-8 * math.pi / 180);
    final heart = Path()
      ..moveTo(0, 26)
      ..cubicTo(-6, 20, -30, 6, -30, -10)
      ..cubicTo(-30, -24, -14, -30, 0, -16)
      ..cubicTo(14, -30, 30, -24, 30, -10)
      ..cubicTo(30, 6, 6, 20, 0, 26)
      ..close();
    canvas.drawPath(
      heart.shift(const Offset(0, 3)),
      Paint()
        ..color = const Color(0x33610A3C)
        ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 3),
    );
    canvas.drawPath(heart, Paint()..color = const Color(0xFFFFFFFF));
    canvas.restore();

    // The spark.
    final spark = Path();
    const c = Offset(78, 22);
    const r = 11.0;
    const w = 3.2;
    spark
      ..moveTo(c.dx, c.dy - r)
      ..quadraticBezierTo(c.dx + w * .6, c.dy - w * .6, c.dx + r, c.dy)
      ..quadraticBezierTo(c.dx + w * .6, c.dy + w * .6, c.dx, c.dy + r)
      ..quadraticBezierTo(c.dx - w * .6, c.dy + w * .6, c.dx - r, c.dy)
      ..quadraticBezierTo(c.dx - w * .6, c.dy - w * .6, c.dx, c.dy - r)
      ..close();
    canvas.drawPath(spark, Paint()..color = const Color(0xFFFFFFFF));
    canvas.restore();
  }

  @override
  bool shouldRepaint(DatingMarkPainter oldDelegate) =>
      oldDelegate.radius != radius || oldDelegate.inset != inset;
}
