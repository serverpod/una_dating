import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';
import 'package:una_dating/theme.dart';
import 'package:una_dating/brand.dart';
import 'package:una_dating/data.dart';
import 'package:una_dating/screens/chat_screen.dart';
import 'package:una_dating/screens/profile_page.dart';
import 'package:una_dating/screens/settings_screen.dart';
import 'package:una_dating/session.dart';
import 'package:una_dating/widgets/deck_actions.dart';
import 'package:una_dating/widgets/match_overlay.dart';
import 'package:una_dating/widgets/pieces.dart';
import 'package:una_dating/widgets/profile_view.dart';
import 'package:una_dating/widgets/swipe_deck.dart';

/// The deck: swipe, or use the buttons under it, or the arrow keys.
///
/// On a phone the card is the screen: its photo runs edge to edge under
/// the bars, and the buttons float over it above the bottom bar. On a wide
/// window the top card's whole profile sits beside the deck, so a decision
/// can be made with everything in view.
class DiscoverScreen extends StatefulWidget {
  const DiscoverScreen({super.key});

  /// From this width the profile panel sits beside the deck.
  static const panelFrom = 1240.0;

  @override
  State<DiscoverScreen> createState() => _DiscoverScreenState();
}

class _DiscoverScreenState extends State<DiscoverScreen> {
  final _deck = DeckController();

  @override
  void initState() {
    super.initState();
    HardwareKeyboard.instance.addHandler(_onKey);
  }

  @override
  void dispose() {
    HardwareKeyboard.instance.removeHandler(_onKey);
    _deck.dispose();
    super.dispose();
  }

  bool _onKey(KeyEvent event) {
    if (event is! KeyDownEvent || !mounted) return false;
    if (!isShownOnTop(context)) return false;
    // Keys typed into a field are the field's.
    final focus = FocusManager.instance.primaryFocus?.context;
    if (focus != null && focus.widget is EditableText) return false;
    final session = context.datingNow;
    switch (event.logicalKey) {
      case LogicalKeyboardKey.arrowRight:
        _deck.swipe(Swipe.like);
      case LogicalKeyboardKey.arrowLeft:
        _deck.swipe(Swipe.pass);
      case LogicalKeyboardKey.arrowUp:
        if (session.superLikes > 0) _deck.swipe(Swipe.superLike);
      case LogicalKeyboardKey.backspace:
        _rewind();
      default:
        return false;
    }
    return true;
  }

  Future<void> _onSwiped(Profile profile, Swipe swipe) async {
    final session = context.datingNow;
    final match = session.swipe(profile, swipe);
    if (match == null) return;
    // Let the card get on its way before the moment takes the screen.
    await Future<void>.delayed(const Duration(milliseconds: 280));
    if (!mounted) return;
    final write = await showMatch(context, match);
    if (write == true && mounted) openChat(context, match);
  }

  void _rewind() {
    final session = context.datingNow;
    final profile = session.lastSwiped;
    final swipe = session.lastSwipe;
    if (profile == null || swipe == null) return;
    _deck.comeBack(profile, swipe);
    session.rewind();
    Haptics.selection(context);
  }

  void _boost() {
    final session = context.datingNow;
    if (session.boostActive) {
      showDemoToast(
        context,
        'You are boosted',
        description: 'You are one of the top profiles nearby for a while.',
      );
      return;
    }
    if (session.boosts == 0) {
      showDemoToast(
        context,
        'No boosts left',
        description: 'Una Gold gives you one a month.',
      );
      return;
    }
    session.boost();
    showDatingToast(
      context,
      'Boost is on ⚡',
      description: 'You are a top profile nearby for the next 30 minutes.',
      variant: UnaToastVariant.success,
    );
  }

  void _open(Profile profile) =>
      openProfile(context, profile, onDecision: _deck.swipe);

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final session = context.dating;
    final insets = MediaQuery.paddingOf(context);
    final gap = theme.layoutTheme.gap(GapSize.md);
    final deck = session.deck;
    final actions = DeckActions(
      controller: _deck,
      onRewind: _rewind,
      onBoost: _boost,
      canRewind: session.canRewind,
      boostActive: session.boostActive,
      superLikes: session.superLikes,
      enabled: deck.isNotEmpty,
    );
    final empty = _OutOfPeople(onStartOver: session.recycle);
    if (theme.formFactor == FormFactor.mobile) {
      // The insets are the bars' (the scaffold lays them over its body) and
      // the home indicator's: the photo runs under them, what is on it
      // keeps clear of them.
      final actionsBottom = insets.bottom + gap;
      final covered = EdgeInsets.only(
        top: insets.top,
        bottom: actionsBottom + DeckActions.height,
      );
      return Stack(
        children: [
          Positioned.fill(
            child: SwipeDeck(
              profiles: deck,
              controller: _deck,
              onSwiped: _onSwiped,
              onOpen: _open,
              fullBleed: true,
              overlayPadding: covered,
              empty: Padding(
                padding: covered + EdgeInsets.symmetric(vertical: gap),
                child: empty,
              ),
            ),
          ),
          PositionedDirectional(
            start: 0,
            end: 0,
            bottom: actionsBottom,
            // On the photograph, while there is a card to be on.
            child: OnPhoto(onPhoto: deck.isNotEmpty, child: actions),
          ),
        ],
      );
    }
    return LayoutBuilder(
      builder: (context, constraints) {
        final panel =
            constraints.maxWidth >= DiscoverScreen.panelFrom - 360 &&
            MediaQuery.sizeOf(context).width >= DiscoverScreen.panelFrom;
        final roomy = MediaQuery.sizeOf(context).width >= 1024;
        final column = Column(
          children: [
            Expanded(
              child: Padding(
                padding: EdgeInsets.fromLTRB(
                  gap,
                  insets.top + (roomy ? 32 : gap),
                  gap,
                  roomy ? 30 : 22,
                ),
                child: Center(
                  child: AspectRatio(
                    aspectRatio: .66,
                    child: _BoostGlow(
                      active: session.boostActive,
                      child: SwipeDeck(
                        profiles: deck,
                        controller: _deck,
                        onSwiped: _onSwiped,
                        onOpen: _open,
                        empty: empty,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            actions,
            SizedBox(height: insets.bottom + (roomy ? 28 : gap + 4)),
          ],
        );
        if (!panel || deck.isEmpty) return column;
        return Row(
          children: [
            Expanded(child: column),
            Container(
              width: 400,
              decoration: BoxDecoration(
                color: theme.colorScheme.card,
                border: BorderDirectional(
                  start: BorderSide(color: theme.colorScheme.border),
                ),
              ),
              child: ContentSwitch(
                value: deck.first.id,
                child: ProfileView(
                  key: ValueKey(deck.first.id),
                  profile: deck.first,
                  showPhotos: false,
                  padding: EdgeInsets.fromLTRB(24, insets.top + 24, 24, 24),
                ),
              ),
            ),
          ],
        );
      },
    );
  }
}

/// A violet glow around the deck while a boost is on.
class _BoostGlow extends StatelessWidget {
  const _BoostGlow({required this.active, required this.child});

  final bool active;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    return AnimatedContainer(
      duration: Motion.of(context).slow,
      decoration: ShadowDecoration.box(
        borderRadius: BorderRadius.circular(26),
        shadows: [
          BoxShadow(
            color: boostColor.withValues(alpha: active ? .45 : 0),
            blurRadius: 40,
            spreadRadius: 2,
          ),
        ],
      ),
      child: child,
    );
  }
}

/// The deck has run out: your portrait under a radar sweeping for more,
/// and the two ways on.
class _OutOfPeople extends StatelessWidget {
  const _OutOfPeople({required this.onStartOver});

  final VoidCallback onStartOver;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return Center(
      child: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox(
              width: 220,
              height: 220,
              child: _Radar(),
            ),
            const SizedBox(height: 16),
            Text(
              'You’ve seen everyone nearby',
              textAlign: TextAlign.center,
              style: theme.textTheme.h3.copyWith(
                color: theme.colorScheme.foreground,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(height: 6),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Text(
                'Widen your distance or age range to meet more people, or '
                'take another look at the ones you passed.',
                textAlign: TextAlign.center,
                style: theme.textTheme.muted,
              ),
            ),
            const SizedBox(height: 20),
            GradientButton(
              label: 'Change my preferences',
              leading: const PhosphorIcon(PhosphorIconsBold.slidersHorizontal),
              onPressed: () => openSettings(context),
            ),
            const Gap.sm(),
            UnaButton.ghost(
              onPressed: onStartOver,
              child: const Text('Start over'),
            ),
          ],
        ),
      ),
    );
  }
}

class _Radar extends StatefulWidget {
  const _Radar();

  @override
  State<_Radar> createState() => _RadarState();
}

class _RadarState extends State<_Radar> with SingleTickerProviderStateMixin {
  late final _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2400),
  );

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (Motion.of(context).reduced) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final tint = UnaTheme.of(context).colorScheme.tint;
    return Stack(
      alignment: Alignment.center,
      children: [
        RepaintBoundary(
          child: CustomPaint(
            size: const Size.square(220),
            painter: _RadarPainter(_controller, tint),
          ),
        ),
        const PhotoAvatar(
          MyProfile.avatar,
          initials: 'A',
          size: 92,
          ring: true,
        ),
      ],
    );
  }
}

/// Rings widening from the centre and fading as they go, painted every
/// frame of [progress].
class _RadarPainter extends CustomPainter {
  _RadarPainter(this.progress, this.color) : super(repaint: progress);

  final Animation<double> progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final center = size.center(Offset.zero);
    final max = size.shortestSide / 2;
    for (var i = 0; i < 3; i++) {
      final t = (progress.value + i / 3) % 1;
      final radius = 46 + (max - 46) * t;
      final alpha = (1 - t) * .5;
      canvas.drawCircle(
        center,
        radius,
        Paint()..color = color.withValues(alpha: alpha * .25),
      );
      canvas.drawCircle(
        center,
        radius,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.5
          ..color = color.withValues(alpha: alpha),
      );
    }
    // A sweep turning once a cycle.
    final sweep = progress.value * 2 * math.pi;
    canvas.drawArc(
      Rect.fromCircle(center: center, radius: max),
      sweep,
      .9,
      true,
      Paint()
        ..shader = SweepGradient(
          endAngle: .9,
          transform: GradientRotation(sweep),
          colors: [color.withValues(alpha: 0), color.withValues(alpha: .18)],
        ).createShader(Rect.fromCircle(center: center, radius: max)),
    );
  }

  @override
  bool shouldRepaint(_RadarPainter oldDelegate) => oldDelegate.color != color;
}
