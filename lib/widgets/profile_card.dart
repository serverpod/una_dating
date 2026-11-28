import 'package:flutter/widgets.dart';
import 'package:una/una.dart';
import 'package:una_dating/data.dart';
import 'package:una_dating/widgets/pieces.dart';

/// The corner radius of a card in the deck.
const cardRadius = BorderRadius.all(Radius.circular(24));

const _white = Color(0xFFFFFFFF);

/// A profile as a card in the deck: its photographs full bleed, a segment
/// per photograph across the top, and over a gradient at the bottom what
/// each photograph is for — who they are, then their bio, their interests
/// and a prompt.
///
/// A tap on the left or right third steps through the photographs; a tap
/// on the info button (or [onInfo] otherwise) opens the whole profile.
///
/// On a phone the card fills the screen under the bars and the deck's
/// buttons: [overlayPadding] says how much of it they cover, and the
/// segments, the text and the scrim under it keep clear of that.
class ProfileCard extends StatelessWidget {
  const ProfileCard({
    required this.profile,
    this.photoIndex = 0,
    this.onStep,
    this.onInfo,
    this.showDetails = true,
    this.borderRadius = cardRadius,
    this.overlayPadding = EdgeInsets.zero,
    super.key,
  });

  final Profile profile;
  final int photoIndex;

  /// A tap on the photo: -1 for the previous, 1 for the next.
  final ValueChanged<int>? onStep;

  /// Opens the whole profile.
  final VoidCallback? onInfo;

  /// Whether the text over the photo is shown; a card further down the
  /// stack is just its photo.
  final bool showDetails;

  final BorderRadius borderRadius;

  /// How much of the card the screen's chrome covers: the bars above, and
  /// below the bars and the deck's buttons. Zero for a card with nothing
  /// over it.
  final EdgeInsets overlayPadding;

  @override
  Widget build(BuildContext context) {
    final photos = profile.photos;
    final index = photoIndex.clamp(0, photos.length - 1);
    final covered = overlayPadding != EdgeInsets.zero;
    return DecoratedBox(
      decoration: BoxDecoration(
        borderRadius: borderRadius,
        boxShadow: const [
          BoxShadow(
            color: Color(0x2E1A0612),
            blurRadius: 30,
            offset: Offset(0, 14),
          ),
        ],
      ),
      child: ClipRRect(
        borderRadius: borderRadius,
        child: Stack(
          fit: StackFit.expand,
          children: [
            const ColoredBox(color: Color(0xFF2A1A22)),
            // The deck precaches what comes next, so this is there at once;
            // otherwise the card's own colour shows until it is revealed.
            RevealImage.asset(
              photos[index],
              fit: BoxFit.cover,
              alignment: const Alignment(0, -.4),
              placeholder: const SizedBox.expand(),
              semanticLabel:
                  '${profile.name}, photo ${index + 1} of ${photos.length}',
            ),
            // A long, soft gradient: the text sits on it, and the photo
            // still reads above it.
            if (covered)
              _CoveredScrim(padding: overlayPadding)
            else
              const DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    stops: [0, .16, .42, .72, 1],
                    colors: [
                      Color(0x47000000),
                      Color(0x00000000),
                      Color(0x00000000),
                      Color(0x8C000000),
                      Color(0xE6000000),
                    ],
                  ),
                ),
              ),
            if (onStep != null)
              Row(
                children: [
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onTap: () => onStep!(-1),
                    ),
                  ),
                  const Spacer(),
                  Expanded(
                    child: GestureDetector(
                      behavior: HitTestBehavior.translucent,
                      onTap: () => onStep!(1),
                    ),
                  ),
                ],
              ),
            if (photos.length > 1)
              PositionedDirectional(
                top: overlayPadding.top + 10,
                start: 10,
                end: 10,
                child: _Segments(count: photos.length, index: index),
              ),
            if (showDetails)
              PositionedDirectional(
                start: 20,
                end: 20,
                bottom: overlayPadding.bottom + 20,
                child: _Details(
                  profile: profile,
                  index: index,
                  onInfo: onInfo,
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// The scrim of a card the bars and buttons lie over, measured from the
/// edges rather than as a share of the card: a shade under the top bar for
/// the segments, and a long one from well above the text down under the
/// buttons and the bottom bar, darkest where the text and buttons are.
class _CoveredScrim extends StatelessWidget {
  const _CoveredScrim({required this.padding});

  final EdgeInsets padding;

  @override
  Widget build(BuildContext context) {
    return Stack(
      fit: StackFit.expand,
      children: [
        Positioned(
          top: 0,
          left: 0,
          right: 0,
          height: padding.top + 72,
          child: const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [Color(0x59000000), Color(0x00000000)],
              ),
            ),
          ),
        ),
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          height: padding.bottom + 320,
          child: const DecoratedBox(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                stops: [0, .16, .34, .52, 1],
                colors: [
                  Color(0x00000000),
                  Color(0x33000000),
                  Color(0x8C000000),
                  Color(0xB3000000),
                  Color(0xCC000000),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

class _Segments extends StatelessWidget {
  const _Segments({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (var i = 0; i < count; i++) ...[
          if (i > 0) const SizedBox(width: 4),
          Expanded(
            child: AnimatedContainer(
              duration: Motion.of(context).fast,
              height: 4,
              decoration: BoxDecoration(
                color: i == index ? _white : const Color(0x59FFFFFF),
                borderRadius: BorderRadius.circular(2),
                boxShadow: const [
                  BoxShadow(color: Color(0x26000000), blurRadius: 4),
                ],
              ),
            ),
          ),
        ],
      ],
    );
  }
}

class _Details extends StatelessWidget {
  const _Details({required this.profile, required this.index, this.onInfo});

  final Profile profile;
  final int index;
  final VoidCallback? onInfo;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final text = theme.textTheme;
    final name = Text.rich(
      TextSpan(
        children: [
          TextSpan(text: profile.name),
          TextSpan(
            text: '  ${profile.age}',
            style: text.h2.copyWith(
              color: _white,
              fontWeight: FontWeight.w400,
              fontSize: 26,
            ),
          ),
        ],
      ),
      maxLines: 1,
      overflow: TextOverflow.ellipsis,
      style: text.h2.copyWith(
        color: _white,
        fontWeight: FontWeight.w800,
        fontSize: 30,
        height: 1.1,
        letterSpacing: -.6,
        shadows: const [Shadow(color: Color(0x40000000), blurRadius: 12)],
      ),
    );
    final page = switch (index) {
      0 => _Facts(profile: profile),
      1 => Text(
        profile.bio,
        maxLines: 3,
        overflow: TextOverflow.ellipsis,
        style: text.p.copyWith(color: const Color(0xF2FFFFFF), height: 1.4),
      ),
      2 => _Chips(labels: profile.interests),
      _ when profile.prompts.isNotEmpty => _PromptLine(
        prompt: profile.prompts[(index - 3) % profile.prompts.length],
      ),
      _ => _Facts(profile: profile),
    };
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (profile.online)
                Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: _Pill(
                    leading: Container(
                      width: 8,
                      height: 8,
                      decoration: const BoxDecoration(
                        color: Color(0xFF3BE08F),
                        shape: BoxShape.circle,
                      ),
                    ),
                    label: 'Online now',
                  ),
                ),
              Row(
                children: [
                  Flexible(child: name),
                  if (profile.verified) ...[
                    const SizedBox(width: 8),
                    const VerifiedSeal(size: 24, onImage: true),
                  ],
                ],
              ),
              const SizedBox(height: 8),
              page,
            ],
          ),
        ),
        if (onInfo != null) ...[
          const SizedBox(width: 12),
          _InfoButton(onPressed: onInfo!),
        ],
      ],
    );
  }
}

class _Facts extends StatelessWidget {
  const _Facts({required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context) {
    final style = Theme.of(context).textTheme.p.copyWith(
      color: const Color(0xF2FFFFFF),
      height: 1.3,
    );
    Widget line(IconData icon, String label) => Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          PhosphorIcon(icon, size: 18, color: const Color(0xE6FFFFFF)),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              label,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: style,
            ),
          ),
        ],
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        line(PhosphorIconsRegular.briefcase, profile.job),
        line(PhosphorIconsRegular.mapPin, profile.distance),
      ],
    );
  }
}

class _Chips extends StatelessWidget {
  const _Chips({required this.labels});

  final List<String> labels;

  @override
  Widget build(BuildContext context) => Wrap(
    spacing: 6,
    runSpacing: 6,
    children: [for (final label in labels.take(5)) _Pill(label: label)],
  );
}

class _PromptLine extends StatelessWidget {
  const _PromptLine({required this.prompt});

  final Prompt prompt;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      mainAxisSize: MainAxisSize.min,
      children: [
        Text(
          prompt.question,
          style: text.small.copyWith(color: const Color(0xCCFFFFFF)),
        ),
        const SizedBox(height: 2),
        Text(
          prompt.answer,
          maxLines: 2,
          overflow: TextOverflow.ellipsis,
          style: text.large.copyWith(
            color: _white,
            fontWeight: FontWeight.w600,
            height: 1.3,
          ),
        ),
      ],
    );
  }
}

/// A frosted pill over a photograph.
class _Pill extends StatelessWidget {
  const _Pill({required this.label, this.leading});

  final String label;
  final Widget? leading;

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: const Color(0x33FFFFFF),
        borderRadius: BorderRadius.circular(99),
        border: Border.all(color: const Color(0x40FFFFFF)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (leading != null) ...[leading!, const SizedBox(width: 6)],
          Text(
            label,
            style: text.small.copyWith(
              color: _white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}

class _InfoButton extends StatelessWidget {
  const _InfoButton({required this.onPressed});

  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Pressable(
      onPressed: onPressed,
      semanticLabel: 'Open profile',
      semanticContainer: true,
      builder: (context, states) => FocusRing(
        visible: states.contains(WidgetState.focused),
        borderRadius: theme.radii.full,
        child: Container(
          width: 36,
          height: 36,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: states.contains(WidgetState.hovered)
                ? const Color(0x59FFFFFF)
                : const Color(0x40FFFFFF),
            border: Border.all(color: const Color(0x59FFFFFF)),
          ),
          child: const Center(
            child: PhosphorIcon(
              PhosphorIconsBold.arrowUp,
              size: 18,
              color: _white,
            ),
          ),
        ),
      ),
    );
  }
}
