import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';
import 'package:una_dating/brand.dart';
import 'package:una_dating/data.dart';
import 'package:una_dating/session.dart';
import 'package:una_dating/widgets/pieces.dart';

/// Shows the match moment for [match] over everything. Completes with true
/// when you chose to write to them.
Future<bool?> showMatch(BuildContext context, Match match) {
  return Navigator.of(context, rootNavigator: true).push<bool>(
    PageRouteBuilder<bool>(
      opaque: false,
      barrierDismissible: false,
      transitionDuration: const Duration(milliseconds: 260),
      reverseTransitionDuration: const Duration(milliseconds: 200),
      pageBuilder: (context, animation, _) => MatchScreen(match: match),
      transitionsBuilder: (context, animation, _, child) => FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
        child: child,
      ),
    ),
  );
}

/// "It's a match!": both portraits swinging in from either side, a heart
/// popping between them, confetti falling, and the two ways on — write to
/// them, or keep swiping.
class MatchScreen extends StatefulWidget {
  const MatchScreen({required this.match, super.key});

  final Match match;

  @override
  State<MatchScreen> createState() => _MatchScreenState();
}

class _MatchScreenState extends State<MatchScreen>
    with SingleTickerProviderStateMixin {
  late final _confetti = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 3600),
  );
  late final _particles = _Particle.burst(
    math.Random(widget.match.profile.age),
  );
  final _text = TextEditingController();
  var _shown = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      setState(() => _shown = true);
      if (!Motion.of(context).reduced) _confetti.forward();
      Haptics.impact(context, HapticImpact.medium);
    });
  }

  @override
  void dispose() {
    _confetti.dispose();
    _text.dispose();
    super.dispose();
  }

  void _send() {
    final text = _text.text.trim();
    if (text.isNotEmpty) context.datingNow.send(widget.match, text: text);
    Navigator.of(context).pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final text = theme.textTheme;
    final profile = widget.match.profile;
    final motion = Motion.of(context);
    const white = Color(0xFFFFFFFF);
    final size = MediaQuery.sizeOf(context);
    final avatar = (size.width * .32).clamp(104.0, 150.0);
    return Stack(
      fit: StackFit.expand,
      children: [
        // Their portrait, blurred to a wash of its colours, under a deep
        // gradient of the brand's.
        ImageFiltered(
          imageFilter: ui.ImageFilter.blur(sigmaX: 40, sigmaY: 40),
          child: UnaRevealImage.asset(profile.photos.first, fit: BoxFit.cover),
        ),
        const DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [Color(0xEB2A0A2A), Color(0xE6400A38), Color(0xF5140611)],
            ),
          ),
        ),
        RepaintBoundary(
          child: CustomPaint(
            painter: _ConfettiPainter(_confetti, _particles),
          ),
        ),
        // This route has no scaffold: the picture and the confetti stay
        // where they are under the keyboard, and the moment itself ends
        // where the keys begin and scrolls its field into what is left.
        KeyboardAvoider(
          child: SafeArea(
            child: Center(
              child: SingleChildScrollView(
                padding: const EdgeInsets.all(24),
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 420),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      SpringBuilder(
                        value: _shown ? 1 : 0,
                        spring: motion.bouncy,
                        builder: (context, v, child) => Opacity(
                          opacity: v.clamp(0.0, 1.0),
                          child: Transform.scale(
                            scale: .6 + .4 * v,
                            child: child,
                          ),
                        ),
                        child: Column(
                          children: [
                            Text(
                              'It’s a',
                              style: text.h3.copyWith(
                                color: white,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                            GradientMask(
                              gradient: const LinearGradient(
                                colors: [
                                  Color(0xFFFFB3C7),
                                  Color(0xFFFF6A9A),
                                  Color(0xFFFFD36E),
                                ],
                              ),
                              child: Text(
                                'Match!',
                                style: text.h1.copyWith(
                                  fontSize: 64,
                                  height: 1,
                                  fontWeight: FontWeight.w800,
                                  fontStyle: FontStyle.italic,
                                  letterSpacing: -2,
                                  color: white,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Gap.md(),
                      Text(
                        widget.match.superLike
                            ? 'Your super like worked. You and ${profile.name} like each other.'
                            : 'You and ${profile.name} like each other.',
                        textAlign: TextAlign.center,
                        style: text.p.copyWith(color: const Color(0xD9FFFFFF)),
                      ),
                      const SizedBox(height: 32),
                      SizedBox(
                        height: avatar + 20,
                        width: avatar * 2.1,
                        child: Stack(
                          clipBehavior: Clip.none,
                          alignment: Alignment.center,
                          children: [
                            _SwingIn(
                              shown: _shown,
                              from: -1,
                              child: _Portrait(MyProfile.avatar, avatar, -.14),
                            ),
                            _SwingIn(
                              shown: _shown,
                              from: 1,
                              child: _Portrait(profile.avatar, avatar, .14),
                            ),
                            PopIn(
                              visible: _shown,
                              spring: motion.bouncy,
                              child: Container(
                                width: 52,
                                height: 52,
                                decoration: ShadowDecoration.box(
                                  shape: BoxShape.circle,
                                  gradient: brandGradient,
                                  border: Border.all(color: white, width: 3),
                                  shadows: const [
                                    BoxShadow(
                                      color: Color(0x66000000),
                                      blurRadius: 16,
                                    ),
                                  ],
                                ),
                                child: const Center(
                                  child: PhosphorIcon(
                                    PhosphorIconsFill.heart,
                                    color: white,
                                    size: 26,
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 36),
                      UnaTextField(
                        controller: _text,
                        placeholder: Text(
                          'Say something nice to ${profile.name}…',
                        ),
                        textInputAction: TextInputAction.send,
                        onSubmitted: (_) => _send(),
                        style: text.p.copyWith(color: white),
                        decoration: UnaDecoration(
                          color: const Color(0x26FFFFFF),
                          border: UnaBorder.all(
                            color: const Color(0x40FFFFFF),
                            borderRadius: BorderRadius.circular(24),
                          ),
                        ),
                      ),
                      const SizedBox(height: 14),
                      GradientButton(
                        label: 'Send a message',
                        leading: const PhosphorIcon(
                          PhosphorIconsFill.chatCircleDots,
                        ),
                        expand: true,
                        onPressed: _send,
                      ),
                      const SizedBox(height: 10),
                      UnaButton.ghost(
                        onPressed: () => Navigator.of(context).pop(false),
                        child: Text(
                          'Keep swiping',
                          style: text.p.copyWith(
                            color: white,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _SwingIn extends StatelessWidget {
  const _SwingIn({
    required this.shown,
    required this.from,
    required this.child,
  });

  final bool shown;

  /// -1 from the left, 1 from the right.
  final double from;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;
    return SpringBuilder(
      value: shown ? 1 : 0,
      spring: const MotionSpring(
        duration: Duration(milliseconds: 620),
        bounce: .3,
      ),
      builder: (context, v, child) => Transform.translate(
        offset: Offset(from * (1 - v) * width * .6 + from * 46, 0),
        child: Transform.rotate(angle: from * (1 - v) * .6, child: child),
      ),
      child: child,
    );
  }
}

class _Portrait extends StatelessWidget {
  const _Portrait(this.asset, this.size, this.angle);

  final String asset;
  final double size;
  final double angle;

  // The shadow, the photo clipped to the circle, and the white ring over
  // its edge: what a decoration with an image paints, with the photo a
  // UnaRevealImage (the shell has precached every portrait, so it is there).
  @override
  Widget build(BuildContext context) => Transform.rotate(
    angle: angle,
    child: SizedBox.square(
      dimension: size,
      child: DecoratedBox(
        decoration: ShadowDecoration.box(
          shape: BoxShape.circle,
          shadows: [
            BoxShadow(
              color: Color(0x80000000),
              blurRadius: 24,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: DecoratedBox(
          position: DecorationPosition.foreground,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            border: Border.all(color: const Color(0xFFFFFFFF), width: 4),
          ),
          child: ClipOval(
            child: UnaRevealImage.asset(
              asset,
              fit: BoxFit.cover,
              excludeFromSemantics: true,
            ),
          ),
        ),
      ),
    ),
  );
}

/// A piece of confetti: where it starts, how it flies, what it is.
class _Particle {
  _Particle(
    this.origin,
    this.velocity,
    this.spin,
    this.color,
    this.heart,
    this.size,
  );

  final Offset origin;
  final Offset velocity;
  final double spin;
  final Color color;
  final bool heart;
  final double size;

  static List<_Particle> burst(math.Random random) {
    const colors = [
      Color(0xFFFF6A9A),
      Color(0xFFFFD36E),
      Color(0xFF7CC4FF),
      Color(0xFFFFFFFF),
      Color(0xFFB98CFF),
      Color(0xFF3BE08F),
    ];
    return [
      for (var i = 0; i < 90; i++)
        _Particle(
          Offset(.5 + (random.nextDouble() - .5) * .3, .28),
          Offset(
            (random.nextDouble() - .5) * 1.5,
            -(.5 + random.nextDouble() * .8),
          ),
          (random.nextDouble() - .5) * 14,
          colors[i % colors.length],
          i % 5 == 0,
          6 + random.nextDouble() * 7,
        ),
    ];
  }
}

/// The confetti: a burst from above the heading that falls under gravity
/// and fades, painted (never built) every frame of [progress].
class _ConfettiPainter extends CustomPainter {
  _ConfettiPainter(this.progress, this.particles) : super(repaint: progress);

  final Animation<double> progress;
  final List<_Particle> particles;

  @override
  void paint(Canvas canvas, Size size) {
    final t = progress.value * 3.2;
    if (t <= 0 || t >= 3.2) return;
    final fade = (1 - (t - 2.2).clamp(0, 1)).toDouble();
    final paint = Paint();
    for (final p in particles) {
      final x = (p.origin.dx + p.velocity.dx * t * .45) * size.width;
      final y =
          (p.origin.dy + p.velocity.dy * t * .55 + .35 * t * t) * size.height;
      if (y > size.height + 20) continue;
      paint.color = p.color.withValues(alpha: p.color.a * fade);
      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(p.spin * t);
      if (p.heart) {
        final s = p.size * 1.3;
        final path = Path()
          ..moveTo(0, s * .35)
          ..cubicTo(-s * .5, 0, -s * .5, -s * .45, 0, -s * .15)
          ..cubicTo(s * .5, -s * .45, s * .5, 0, 0, s * .35)
          ..close();
        canvas.drawPath(path, paint);
      } else {
        // A strip seen turning: its width breathes with the spin.
        final w = p.size * (.35 + .65 * math.cos(p.spin * t * 1.7).abs());
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(
              center: Offset.zero,
              width: w,
              height: p.size * .55,
            ),
            const Radius.circular(1.5),
          ),
          paint,
        );
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(_ConfettiPainter oldDelegate) => false;
}
