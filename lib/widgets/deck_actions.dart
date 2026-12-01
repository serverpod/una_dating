import 'package:flutter/widgets.dart';
import 'package:una/una.dart';
import 'package:una_dating/brand.dart';
import 'package:una_dating/session.dart';
import 'package:una_dating/widgets/swipe_deck.dart';

/// The row under the deck: rewind, pass, super like, like and boost.
///
/// The pass, like and super like buttons fill with their colour as the top
/// card is dragged their way, so the hand and the buttons agree on what a
/// release will do.
class DeckActions extends StatelessWidget {
  const DeckActions({
    required this.controller,
    required this.onRewind,
    required this.onBoost,
    required this.canRewind,
    required this.boostActive,
    required this.superLikes,
    required this.enabled,
    super.key,
  });

  final DeckController controller;
  final VoidCallback onRewind;
  final VoidCallback onBoost;
  final bool canRewind;
  final bool boostActive;
  final int superLikes;

  /// Whether there is a card to act on.
  final bool enabled;

  /// The row's height: its largest buttons'.
  static const height = 64.0;

  @override
  Widget build(BuildContext context) {
    return ValueListenableBuilder<Offset>(
      valueListenable: controller.drag,
      builder: (context, drag, _) {
        final like = drag.dx.clamp(0.0, 1.0);
        final pass = (-drag.dx).clamp(0.0, 1.0);
        final up = (-drag.dy).clamp(0.0, 1.0) * (1 - drag.dx.abs());
        return Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            DeckButton(
              icon: PhosphorIconsBold.arrowCounterClockwise,
              color: goldColor,
              size: 48,
              semanticLabel: 'Rewind',
              onPressed: canRewind ? onRewind : null,
            ),
            const SizedBox(width: 14),
            DeckButton(
              icon: PhosphorIconsBold.x,
              color: passColor,
              size: height,
              iconSize: 30,
              fill: pass,
              semanticLabel: 'Pass',
              onPressed: enabled ? () => controller.swipe(Swipe.pass) : null,
            ),
            const SizedBox(width: 14),
            DeckButton(
              icon: PhosphorIconsFill.star,
              color: superColor,
              size: 48,
              fill: up,
              badge: superLikes,
              semanticLabel: 'Super like, $superLikes left',
              onPressed: enabled && superLikes > 0
                  ? () => controller.swipe(Swipe.superLike)
                  : null,
            ),
            const SizedBox(width: 14),
            DeckButton(
              icon: PhosphorIconsFill.heart,
              color: likeColor,
              size: height,
              iconSize: 30,
              fill: like,
              semanticLabel: 'Like',
              onPressed: enabled ? () => controller.swipe(Swipe.like) : null,
            ),
            const SizedBox(width: 14),
            DeckButton(
              icon: PhosphorIconsFill.lightning,
              color: boostColor,
              size: 48,
              fill: boostActive ? 1 : 0,
              semanticLabel: boostActive ? 'Boost is on' : 'Boost',
              onPressed: onBoost,
            ),
          ],
        );
      },
    );
  }
}

/// A round button under the deck, over the photograph: an icon in its
/// colour on a disc of glass — Liquid Glass on iOS and macOS, frosted
/// glass elsewhere — filling with that colour as [fill] goes to 1.
class DeckButton extends StatelessWidget {
  const DeckButton({
    required this.icon,
    required this.color,
    required this.semanticLabel,
    required this.onPressed,
    this.size = 56,
    this.iconSize,
    this.fill = 0,
    this.badge,
    super.key,
  });

  final IconData icon;
  final Color color;
  final String semanticLabel;
  final VoidCallback? onPressed;
  final double size;
  final double? iconSize;
  final double fill;

  /// A count shown in a small bubble (super likes left).
  final int? badge;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final dark = theme.brightness == Brightness.dark;
    final liquid = LiquidGlass.isActive(
      context,
      theme.glassTheme.liquidGlass,
    );
    final f = fill.clamp(0.0, 1.0);
    final foreground = Color.lerp(
      color,
      const Color(0xFFFFFFFF),
      (f * 1.4).clamp(0.0, 1.0),
    )!;
    Widget button = Transform.scale(
      scale: 1 + f * .12,
      child: UnaIconButton.glass(
        icon: PhosphorIcon(icon, size: iconSize ?? size * .44),
        semanticLabel: semanticLabel,
        onPressed: onPressed,
        style: UnaButtonTheme(
          width: size,
          height: size,
          pressScale: .88,
          foregroundColor: foreground,
          hoverForegroundColor: foreground,
          // The colour rises over the glass as the card goes its way.
          backgroundColor: f == 0 ? null : color.withValues(alpha: f * .86),
          hoverBackgroundColor: color.withValues(alpha: .14 + f * .86),
          pressedBackgroundColor: color.withValues(alpha: .22 + f * .78),
          // Liquid Glass casts its own shadow.
          shadows: liquid
              ? null
              : [
                  BoxShadow(
                    color: (dark ? const Color(0xFF000000) : color).withValues(
                      alpha: dark ? .4 : .18 + f * .2,
                    ),
                    blurRadius: 18 + f * 10,
                    offset: const Offset(0, 6),
                  ),
                ],
        ),
      ),
    );
    if (badge != null) {
      button = UnaIndicatorBadge(
        count: badge,
        color: color,
        showZero: true,
        child: button,
      );
    }
    return button;
  }
}
