import 'package:flutter/widgets.dart';
import 'package:una/una.dart';
import 'package:una_dating/brand.dart';
import 'package:una_dating/data.dart';
import 'package:una_dating/session.dart';
import 'package:una_dating/widgets/pieces.dart';
import 'package:una_dating/widgets/safety.dart';

/// A whole profile, top to bottom: photographs, who they are, what they are
/// looking for, their bio, basics, interests (the ones you share
/// highlighted), prompts, their song and artists, more photographs, and
/// the safety actions at the end.
///
/// The page of a profile on a phone, and the panel beside the deck or a
/// conversation on a desktop.
class ProfileView extends StatelessWidget {
  const ProfileView({
    required this.profile,
    this.showPhotos = true,
    this.padding,
    this.bottomInset = 0,
    super.key,
  });

  final Profile profile;

  /// Whether the photographs lead the view; the desktop's panel beside the
  /// deck leaves them to the card.
  final bool showPhotos;

  final EdgeInsetsGeometry? padding;

  /// Room left at the end for a bar floating over it.
  final double bottomInset;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final scheme = theme.colorScheme;
    final text = theme.textTheme;
    final gap = theme.layoutTheme.gap(GapSize.lg);
    final mine = context.dating.myInterests;
    return ListView(
      padding:
          (padding ??
                  EdgeInsets.fromLTRB(
                    gap,
                    MediaQuery.paddingOf(context).top + gap,
                    gap,
                    gap,
                  ))
              .add(
                EdgeInsets.only(bottom: bottomInset),
              ),
      children: [
        if (showPhotos) ...[
          // A photograph as tall as the window allows, so who they are
          // is in view on a desktop too.
          Center(
            child: ConstrainedBox(
              constraints: BoxConstraints(
                maxWidth: (MediaQuery.sizeOf(context).height * .5).clamp(
                  280,
                  480,
                ),
              ),
              child: UnaCarousel(
                aspectRatio: 4 / 5,
                showIndicator: true,
                borderRadius: theme.radii.xl2,
                semanticLabel: '${profile.name}’s photos',
                children: [
                  for (final photo in profile.photos)
                    UnaRevealImage.asset(photo, fit: BoxFit.cover),
                ],
              ),
            ),
          ),
          SizedBox(height: gap),
        ],
        Row(
          children: [
            Flexible(
              child: Text.rich(
                TextSpan(
                  children: [
                    TextSpan(text: profile.name),
                    TextSpan(
                      text: '  ${profile.age}',
                      style: text.h2.copyWith(
                        color: scheme.mutedForeground,
                        fontWeight: FontWeight.w400,
                      ),
                    ),
                  ],
                ),
                style: text.h2.copyWith(
                  color: scheme.foreground,
                  fontWeight: FontWeight.w800,
                  letterSpacing: -.5,
                ),
              ),
            ),
            if (profile.verified) ...[
              const Gap.sm(),
              const VerifiedSeal(size: 24),
            ],
          ],
        ),
        const SizedBox(height: 6),
        _Fact(PhosphorIconsRegular.briefcase, profile.job),
        if (profile.school != null)
          _Fact(PhosphorIconsRegular.graduationCap, profile.school!),
        _Fact(
          PhosphorIconsRegular.mapPin,
          '${profile.city} · ${profile.distance}',
        ),
        _Fact(
          PhosphorIconsRegular.clock,
          profile.online ? 'Online now' : profile.lastActive,
          color: profile.online ? likeColor : null,
        ),
        SizedBox(height: gap),
        _LookingFor(profile.lookingFor),
        SizedBox(height: gap),
        _Section(
          title: 'About me',
          child: Text(
            profile.bio,
            style: text.p.copyWith(color: scheme.foreground, height: 1.5),
          ),
        ),
        _Section(
          title: 'Basics',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final b in profile.basics)
                UnaChip(
                  variant: UnaChipVariant.soft,
                  leading: PhosphorIcon(b.icon),
                  label: Text(b.label),
                ),
            ],
          ),
        ),
        _Section(
          title: 'Interests',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final i in profile.interests)
                UnaChip(
                  selected: mine.contains(i),
                  showCheckmark: false,
                  leading: mine.contains(i)
                      ? const PhosphorIcon(PhosphorIconsFill.sparkle)
                      : null,
                  label: Text(i),
                ),
            ],
          ),
        ),
        for (final prompt in profile.prompts) ...[
          _PromptCard(prompt),
          SizedBox(height: theme.layoutTheme.gap(GapSize.md)),
        ],
        if (profile.anthem != null) ...[
          SizedBox(height: theme.layoutTheme.gap(GapSize.sm)),
          _Anthem(profile.anthem!),
          SizedBox(height: gap),
        ],
        _Section(
          title: 'Top artists',
          child: Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final a in profile.artists)
                UnaChip(
                  variant: UnaChipVariant.soft,
                  leading: const PhosphorIcon(PhosphorIconsFill.musicNote),
                  label: Text(a),
                ),
            ],
          ),
        ),
        _Section(
          title: 'Recent photos',
          trailing: Text(
            '@${profile.name.toLowerCase()}.${profile.id.length}${profile.age}',
            style: text.small.copyWith(color: scheme.mutedForeground),
          ),
          child: _PhotoGrid(profile),
        ),
        SafetyActions(profile: profile),
      ],
    );
  }
}

class _Fact extends StatelessWidget {
  const _Fact(this.icon, this.label, {this.color});

  final IconData icon;
  final String label;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final muted = theme.colorScheme.mutedForeground;
    return Padding(
      padding: const EdgeInsets.only(top: 4),
      child: Row(
        children: [
          PhosphorIcon(icon, size: 18, color: color ?? muted),
          const Gap.sm(),
          Expanded(
            child: Text(
              label,
              style: theme.textTheme.p.copyWith(color: color ?? muted),
            ),
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const _Section({required this.title, required this.child, this.trailing});

  final String title;
  final Widget child;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return Padding(
      padding: EdgeInsets.only(bottom: theme.layoutTheme.gap(GapSize.lg)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.small.copyWith(
                    color: theme.colorScheme.mutedForeground,
                    fontWeight: FontWeight.w700,
                    letterSpacing: .4,
                  ),
                ),
              ),
              ?trailing,
            ],
          ),
          const SizedBox(height: 10),
          child,
        ],
      ),
    );
  }
}

class _LookingFor extends StatelessWidget {
  const _LookingFor(this.value);

  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final scheme = theme.colorScheme;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: theme.radii.xl,
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            brandGradientColors.first.withValues(alpha: .14),
            brandGradientColors.last.withValues(alpha: .12),
          ],
        ),
        border: Border.all(color: scheme.tint.withValues(alpha: .18)),
      ),
      child: Row(
        children: [
          const Text('💘', style: TextStyle(fontSize: 26)),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Looking for',
                  style: theme.textTheme.small.copyWith(
                    color: scheme.mutedForeground,
                  ),
                ),
                Text(
                  value,
                  style: theme.textTheme.large.copyWith(
                    color: scheme.foreground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PromptCard extends StatelessWidget {
  const _PromptCard(this.prompt);

  final Prompt prompt;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final scheme = theme.colorScheme;
    return UnaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            prompt.question,
            style: theme.textTheme.small.copyWith(
              color: scheme.mutedForeground,
              fontWeight: FontWeight.w600,
            ),
          ),
          const SizedBox(height: 6),
          Text(
            prompt.answer,
            style: theme.textTheme.h4.copyWith(
              color: scheme.foreground,
              fontWeight: FontWeight.w700,
              height: 1.3,
            ),
          ),
        ],
      ),
    );
  }
}

class _Anthem extends StatelessWidget {
  const _Anthem(this.anthem);

  /// "Title · Artist".
  final String anthem;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final scheme = theme.colorScheme;
    final parts = anthem.split(' · ');
    return UnaCard(
      child: Row(
        children: [
          Container(
            width: 52,
            height: 52,
            decoration: BoxDecoration(
              gradient: brandGradient,
              borderRadius: theme.radii.lg,
            ),
            child: const Center(
              child: PhosphorIcon(
                PhosphorIconsFill.musicNotes,
                color: Color(0xFFFFFFFF),
                size: 24,
              ),
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'My anthem',
                  style: theme.textTheme.small.copyWith(
                    color: scheme.mutedForeground,
                  ),
                ),
                Text(
                  parts.first,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.p.copyWith(
                    color: scheme.foreground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                if (parts.length > 1)
                  Text(
                    parts.last,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.small.copyWith(
                      color: scheme.mutedForeground,
                    ),
                  ),
              ],
            ),
          ),
          UnaIconButton.ghost(
            icon: PhosphorIcon(PhosphorIconsFill.play, color: scheme.tint),
            semanticLabel: 'Play ${parts.first}',
            onPressed: () => showDemoToast(
              context,
              'Playing ${parts.first}',
              description: 'A demo: there is no music service behind it.',
            ),
          ),
        ],
      ),
    );
  }
}

class _PhotoGrid extends StatelessWidget {
  const _PhotoGrid(this.profile);

  final Profile profile;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final photos = [...profile.photos.skip(1), profile.photos.first];
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 4.0;
        final side = (constraints.maxWidth - spacing * 2) / 3;
        return ClipRRect(
          borderRadius: theme.radii.xl,
          child: Wrap(
            spacing: spacing,
            runSpacing: spacing,
            children: [
              for (final photo in photos.take(6))
                SizedBox.square(
                  dimension: side,
                  child: UnaRevealImage.asset(photo, fit: BoxFit.cover),
                ),
            ],
          ),
        );
      },
    );
  }
}
