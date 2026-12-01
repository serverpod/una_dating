import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';
import 'package:una_dating/brand.dart';
import 'package:una_dating/data.dart';
import 'package:una_dating/session.dart';
import 'package:una_dating/widgets/pieces.dart';
import 'package:una_dating/widgets/profile_card.dart';

/// Drives a [SwipeDeck] from outside: the buttons under it and the keys.
class DeckController extends ChangeNotifier {
  _SwipeDeckState? _state;

  /// Where the top card is being dragged, as a share of the distance that
  /// decides a swipe: x from -1 (a pass) to 1 (a like), y from 0 to -1 (a
  /// super like). The buttons light up with it.
  final drag = ValueNotifier<Offset>(Offset.zero);

  /// Sends the top card off as [swipe], as if it had been flung.
  void swipe(Swipe swipe) => _state?._swipeTop(swipe);

  /// Brings [profile] back on top, flying in from where [swipe] sent it.
  void comeBack(Profile profile, Swipe swipe) =>
      _state?._comeBack(profile, swipe);

  @override
  void dispose() {
    drag.dispose();
    super.dispose();
  }
}

/// A stack of profile cards to swipe: right for a like, left for a pass,
/// up for a super like.
///
/// The top card follows the finger (or the mouse) and tilts as it goes,
/// with a LIKE, NOPE or SUPER LIKE stamp fading in. Let go past the line,
/// or fast enough, and it flies off on a spring that keeps the fling's
/// speed; short of it, it springs back. The cards below grow into place as
/// the top one leaves, and a new top card can be taken hold of while the
/// last one is still in the air.
///
/// [fullBleed] is the phone's deck: the cards fill the screen with square
/// corners, rounding as they are dragged away, and the card beneath waits
/// a little smaller, centred, growing to fill the screen.
class SwipeDeck extends StatefulWidget {
  const SwipeDeck({
    required this.profiles,
    required this.controller,
    required this.onSwiped,
    required this.onOpen,
    required this.empty,
    this.fullBleed = false,
    this.overlayPadding = EdgeInsets.zero,
    super.key,
  });

  /// The cards still to come, the top one first.
  final List<Profile> profiles;

  final DeckController controller;

  /// A card has left the deck. The parent takes it off [profiles].
  final void Function(Profile profile, Swipe swipe) onSwiped;

  /// Opens a profile in full.
  final ValueChanged<Profile> onOpen;

  /// What shows when the deck is empty.
  final Widget empty;

  /// Whether the cards fill the screen, square-cornered at rest.
  final bool fullBleed;

  /// How much of each card the screen's chrome covers (see
  /// [ProfileCard.overlayPadding]); the stamps keep clear of it too.
  final EdgeInsets overlayPadding;

  @override
  State<SwipeDeck> createState() => _SwipeDeckState();
}

/// A card on its way out, still drawn while it flies.
class _Leaving {
  _Leaving(this.profile, this.x, this.y, this.tilt, this.photo, this.swipe);

  final Profile profile;
  final SpringController x;
  final SpringController y;

  /// Which way a horizontal move turns the card: 1 when it was held by its
  /// upper half, -1 by its lower.
  final double tilt;
  final int photo;
  final Swipe swipe;
}

class _SwipeDeckState extends State<SwipeDeck> with TickerProviderStateMixin {
  late final _x = SpringController(vsync: this, tolerance: .05);
  late final _y = SpringController(vsync: this, tolerance: .05);
  final _leaving = <_Leaving>[];
  final _photo = <String, int>{};
  var _tilt = 1.0;
  var _dragging = false;
  var _pastLine = false;
  Size _size = Size.zero;

  /// A card that is coming back with a rewind, and where it flies in from.
  (String, Offset)? _enter;

  Profile? get _top => widget.profiles.firstOrNull;

  @override
  void initState() {
    super.initState();
    widget.controller._state = this;
    _x.animation.addListener(_reportDrag);
    _y.animation.addListener(_reportDrag);
  }

  @override
  void didUpdateWidget(SwipeDeck oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.controller != widget.controller) {
      oldWidget.controller._state = null;
      widget.controller._state = this;
    }
    final oldTop = oldWidget.profiles.firstOrNull;
    if (oldTop?.id != _top?.id) {
      _precache();
      // Moving the controllers here would tell the buttons during a build:
      // they hear of it after the frame instead.
      _quiet = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        _quiet = false;
        if (mounted) _reportDrag();
      });
      final enter = _enter;
      if (enter != null && enter.$1 == _top?.id) {
        _enter = null;
        _x.jumpTo(enter.$2.dx);
        _y.jumpTo(enter.$2.dy);
        final spring = Motion.of(context).smooth;
        _x.animateTo(0, spring: spring);
        _y.animateTo(0, spring: spring);
      } else if (!_dragging) {
        _x.jumpTo(0);
        _y.jumpTo(0);
      }
    }
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _precache();
  }

  /// Loads what the deck shows next, so a swipe never lands on a
  /// placeholder: every photo of the top card (a tap steps through them,
  /// and the profile opens on them), and the first photo of the three
  /// cards after it — the two beneath it and the one that comes up when
  /// it goes. Asked again whenever another card comes to the top.
  void _precache() {
    final top = _top;
    precachePhotos(context, [
      ...?top?.photos,
      for (final p in widget.profiles.skip(1).take(3)) p.photos.first,
    ]);
  }

  @override
  void dispose() {
    if (widget.controller._state == this) widget.controller._state = null;
    _x.dispose();
    _y.dispose();
    for (final l in _leaving) {
      l.x.dispose();
      l.y.dispose();
    }
    super.dispose();
  }

  /// The distance a card has to travel to count as a swipe.
  double get _lineX => _size.width * .32;
  double get _lineY => _size.height * .22;

  /// Whether the controllers are being moved during a build.
  var _quiet = false;

  void _reportDrag() {
    if (_size.isEmpty || _quiet) return;
    widget.controller.drag.value = Offset(
      (_x.value / _lineX).clamp(-1.0, 1.0),
      (_y.value / _lineY).clamp(-1.0, 0.0),
    );
  }

  // Dragging.

  void _onPanStart(DragStartDetails details) {
    if (_top == null) return;
    _dragging = true;
    _x.stop();
    _y.stop();
    _tilt = details.localPosition.dy < _size.height * .55 ? 1 : -1;
  }

  void _onPanUpdate(DragUpdateDetails details) {
    if (!_dragging) return;
    _x.jumpTo(_x.value + details.delta.dx);
    _y.jumpTo(_y.value + details.delta.dy);
    final past = _decide(Offset.zero) != null;
    if (past != _pastLine) {
      _pastLine = past;
      Haptics.selection(context);
    }
  }

  void _onPanEnd(DragEndDetails details) {
    if (!_dragging) return;
    _dragging = false;
    _pastLine = false;
    final velocity = details.velocity.pixelsPerSecond;
    final swipe = _decide(velocity);
    if (swipe == null) {
      final spring = Motion.of(context).bouncy;
      _x.animateTo(0, spring: spring, velocity: velocity.dx);
      _y.animateTo(0, spring: spring, velocity: velocity.dy);
      return;
    }
    _flyOut(swipe, velocity);
  }

  void _onPanCancel() {
    if (!_dragging) return;
    _dragging = false;
    _pastLine = false;
    final spring = Motion.of(context).bouncy;
    _x.animateTo(0, spring: spring);
    _y.animateTo(0, spring: spring);
  }

  /// The swipe the card's position (and the fling's [velocity]) makes, or
  /// null to spring back.
  Swipe? _decide(Offset velocity) {
    final x = _x.value;
    final y = _y.value;
    const fling = 900.0;
    final up =
        y < -_lineY ||
        (velocity.dy < -fling && velocity.dy.abs() > velocity.dx.abs());
    if (up && x.abs() < _lineX) return Swipe.superLike;
    if (x > _lineX || velocity.dx > fling) return Swipe.like;
    if (x < -_lineX || velocity.dx < -fling) return Swipe.pass;
    return null;
  }

  // Leaving.

  void _swipeTop(Swipe swipe) {
    if (_top == null || _dragging) return;
    // A card sent by a button sets off with a little lift, as a hand would
    // throw it — at half a fling's pace, so the eye can follow where it
    // went: thrown as fast as a flick, it was simply gone.
    _y.jumpTo(_y.value);
    _tilt = 1;
    _flyOut(
      swipe,
      switch (swipe) {
        Swipe.like => const Offset(700, -75),
        Swipe.pass => const Offset(-700, -75),
        Swipe.superLike => const Offset(0, -900),
      },
      duration: const Duration(milliseconds: 840),
    );
  }

  /// Sends the top card off with [velocity] on a spring of [duration]: a
  /// hand's fling keeps its own speed; a button's goes at half of one.
  void _flyOut(
    Swipe swipe,
    Offset velocity, {
    Duration duration = const Duration(milliseconds: 420),
  }) {
    final profile = _top;
    if (profile == null) return;
    final x = SpringController(vsync: this, value: _x.value, tolerance: 1);
    final y = SpringController(vsync: this, value: _y.value, tolerance: 1);
    final leaving = _Leaving(
      profile,
      x,
      y,
      _tilt,
      _photo[profile.id] ?? 0,
      swipe,
    );
    final w = _size.width;
    final h = _size.height;
    final Offset target;
    switch (swipe) {
      case Swipe.like:
      case Swipe.pass:
        final sign = swipe == Swipe.like ? 1 : -1;
        target = Offset(
          sign * w * 1.5,
          (_y.value + velocity.dy * .25).clamp(-h, h),
        );
      case Swipe.superLike:
        target = Offset(
          (_x.value + velocity.dx * .2).clamp(-w * .5, w * .5),
          -h * 1.6,
        );
    }
    final motion = Motion.of(context);
    final spring = motion.reduced
        ? MotionSpring.instant
        : MotionSpring(duration: duration);
    // Both: a super like goes straight up, and with only the sideways
    // spring listened to it never redrew — the card hung where it was,
    // stamped, until it vanished.
    x.animation.addListener(_redraw);
    y.animation.addListener(_redraw);
    Future.wait([
      x.animateTo(target.dx, spring: spring, velocity: velocity.dx).orCancel,
      y.animateTo(target.dy, spring: spring, velocity: velocity.dy).orCancel,
    ]).then((_) => _land(leaving), onError: (_) => _land(leaving));
    Haptics.impact(context, HapticImpact.light);
    setState(() => _leaving.add(leaving));
    _x.jumpTo(0);
    _y.jumpTo(0);
    widget.controller.drag.value = Offset.zero;
    widget.onSwiped(profile, swipe);
  }

  void _redraw() {
    if (mounted) setState(() {});
  }

  void _land(_Leaving leaving) {
    if (!mounted) return;
    setState(() => _leaving.remove(leaving));
    leaving.x.dispose();
    leaving.y.dispose();
  }

  void _comeBack(Profile profile, Swipe swipe) {
    final w = _size.width;
    final h = _size.height;
    _enter = (
      profile.id,
      switch (swipe) {
        Swipe.like => Offset(w * 1.3, -h * .1),
        Swipe.pass => Offset(-w * 1.3, -h * .1),
        Swipe.superLike => Offset(0, -h * 1.3),
      },
    );
    _tilt = 1;
  }

  // Building.

  void _step(Profile profile, int by) {
    final count = profile.photos.length;
    final current = _photo[profile.id] ?? 0;
    final next = current + by;
    if (next < 0 || next >= count) {
      // At either end the card gives a little nudge instead.
      final spring = Motion.of(context).bouncy;
      _x.jumpTo(by * 10);
      _x.animateTo(0, spring: spring);
      return;
    }
    setState(() => _photo[profile.id] = next);
    Haptics.selection(context);
  }

  double _angle(double x, double tilt) =>
      _size.width == 0 ? 0 : (x / _size.width) * .32 * tilt;

  /// How far a card at [x], [y] has gone, from 0 at rest to 1 at the line.
  double _progress(double x, double y) => _size.isEmpty
      ? 0
      : math.max(x.abs() / _lineX, -y / _lineY).clamp(0.0, 1.0);

  /// A card's corners: always rounded in a framed deck; in a full-bleed one
  /// square at rest and rounding by [t], how far it is from resting.
  BorderRadius _radius(double t) => widget.fullBleed
      ? BorderRadius.all(Radius.circular(cardRadius.topLeft.x * t))
      : cardRadius;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        _size = constraints.biggest;
        final visible = widget.profiles.take(3).toList();
        if (visible.isEmpty && _leaving.isEmpty) return widget.empty;
        return AnimatedBuilder(
          animation: Listenable.merge([_x.animation, _y.animation]),
          builder: (context, _) {
            // How far the top card has gone, from 0 to 1: the cards
            // beneath grow into place with it.
            final progress = _progress(_x.value, _y.value);
            return Stack(
              clipBehavior: Clip.none,
              children: [
                if (visible.isEmpty) Positioned.fill(child: widget.empty),
                for (var depth = visible.length - 1; depth >= 1; depth--)
                  _backCard(visible[depth], depth, progress),
                if (visible.isNotEmpty) _topCard(visible.first),
                for (final l in _leaving) _leavingCard(l),
              ],
            );
          },
        );
      },
    );
  }

  Widget _backCard(Profile profile, int depth, double progress) {
    final full = widget.fullBleed;
    // A framed deck peeks the next cards out below the top one; a
    // full-bleed one shows the next card only as the top one moves, a
    // little smaller in the middle of the screen.
    double scale(double d) => 1 - (full ? .06 : .045) * d;
    double offset(double d) => full ? 0 : 9 * d;
    final d = depth - progress;
    return Positioned.fill(
      key: ValueKey(profile.id),
      child: IgnorePointer(
        child: Transform.translate(
          offset: Offset(0, offset(d)),
          child: Transform.scale(
            scale: scale(d),
            alignment: full ? Alignment.center : Alignment.bottomCenter,
            child: RepaintBoundary(
              child: ProfileCard(
                profile: profile,
                photoIndex: _photo[profile.id] ?? 0,
                showDetails: depth == 1,
                borderRadius: _radius(d.clamp(0.0, 1.0)),
                overlayPadding: widget.overlayPadding,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _topCard(Profile profile) {
    final x = _x.value;
    final y = _y.value;
    final card = RepaintBoundary(
      child: ProfileCard(
        profile: profile,
        photoIndex: _photo[profile.id] ?? 0,
        onStep: (by) => _step(profile, by),
        onInfo: () => widget.onOpen(profile),
        borderRadius: _radius(_progress(x, y)),
        overlayPadding: widget.overlayPadding,
      ),
    );
    return Positioned.fill(
      key: ValueKey(profile.id),
      child: Semantics(
        customSemanticsActions: {
          const CustomSemanticsAction(label: 'Like'): () =>
              _swipeTop(Swipe.like),
          const CustomSemanticsAction(label: 'Pass'): () =>
              _swipeTop(Swipe.pass),
          const CustomSemanticsAction(label: 'Super like'): () =>
              _swipeTop(Swipe.superLike),
        },
        child: GestureDetector(
          onPanStart: _onPanStart,
          onPanUpdate: _onPanUpdate,
          onPanEnd: _onPanEnd,
          onPanCancel: _onPanCancel,
          child: MouseRegion(
            cursor: _dragging
                ? SystemMouseCursors.grabbing
                : SystemMouseCursors.grab,
            child: Transform.translate(
              offset: Offset(x, y),
              child: Transform.rotate(
                angle: _angle(x, _tilt),
                alignment: _tilt > 0
                    ? const Alignment(0, 1.6)
                    : const Alignment(0, -1.6),
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    card,
                    _Stamps(
                      x: x / _lineX,
                      y: y / _lineY,
                      padding: widget.overlayPadding,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _leavingCard(_Leaving l) {
    final x = l.x.value;
    final y = l.y.value;
    return Positioned.fill(
      key: ValueKey('leaving-${l.profile.id}'),
      child: IgnorePointer(
        child: Transform.translate(
          offset: Offset(x, y),
          child: Transform.rotate(
            angle: _angle(x, l.tilt),
            alignment: l.tilt > 0
                ? const Alignment(0, 1.6)
                : const Alignment(0, -1.6),
            child: Stack(
              fit: StackFit.expand,
              children: [
                RepaintBoundary(
                  child: ProfileCard(
                    profile: l.profile,
                    photoIndex: l.photo,
                    borderRadius: _radius(_progress(x, y)),
                    overlayPadding: widget.overlayPadding,
                  ),
                ),
                _Stamps(
                  padding: widget.overlayPadding,
                  x: switch (l.swipe) {
                    Swipe.like => 1,
                    Swipe.pass => -1,
                    Swipe.superLike => 0,
                  },
                  y: l.swipe == Swipe.superLike ? -1 : 0,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// LIKE, NOPE and SUPER LIKE, fading in as the card heads their way.
class _Stamps extends StatelessWidget {
  const _Stamps({required this.x, required this.y, required this.padding});

  /// The drag as a share of the line, horizontally and vertically.
  final double x;
  final double y;

  /// What of the card the screen's chrome covers.
  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    final like = (x * 1.6).clamp(0.0, 1.0);
    final nope = (-x * 1.6).clamp(0.0, 1.0);
    final up = (-y * 1.6).clamp(0.0, 1.0) * (1 - x.abs()).clamp(0.0, 1.0);
    return IgnorePointer(
      child: Stack(
        children: [
          if (like > 0)
            Positioned(
              top: padding.top + 48,
              left: 28,
              child: _Stamp('LIKE', likeColor, -.26, like),
            ),
          if (nope > 0)
            Positioned(
              top: padding.top + 48,
              right: 28,
              child: _Stamp('NOPE', passColor, .26, nope),
            ),
          if (up > 0)
            Positioned(
              bottom: padding.bottom + 150,
              left: 0,
              right: 0,
              child: Center(child: _Stamp('SUPER\nLIKE', superColor, -.12, up)),
            ),
        ],
      ),
    );
  }
}

class _Stamp extends StatelessWidget {
  const _Stamp(this.label, this.color, this.angle, this.opacity);

  final String label;
  final Color color;
  final double angle;
  final double opacity;

  @override
  Widget build(BuildContext context) {
    final text = UnaTheme.of(context).textTheme;
    return Opacity(
      opacity: opacity,
      child: Transform.rotate(
        angle: angle,
        child: Transform.scale(
          scale: 1.25 - .25 * opacity,
          child: Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
            decoration: BoxDecoration(
              border: Border.all(color: color, width: 4),
              borderRadius: BorderRadius.circular(10),
              color: color.withValues(alpha: .08),
            ),
            child: Text(
              label,
              textAlign: TextAlign.center,
              style: text.h1.copyWith(
                color: color,
                fontSize: 38,
                height: 1,
                fontWeight: FontWeight.w800,
                letterSpacing: 2,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
