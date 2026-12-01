import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:una/una.dart';
import 'package:una_dating/brand.dart';
import 'package:una_dating/navigation.dart';
import 'package:una_dating/screens/chat_screen.dart';
import 'package:una_dating/session.dart';
import 'package:una_dating/widgets/pieces.dart';

/// Matches and messages, on a phone: new matches in a row across the top
/// (Likes first), then every conversation.
class MessagesScreen extends StatelessWidget {
  const MessagesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final insets = MediaQuery.paddingOf(context);
    final gap = theme.layoutTheme.gap(GapSize.md);
    return ListView(
      padding: EdgeInsets.only(
        top: insets.top + gap,
        bottom: insets.bottom + gap,
      ),
      children: [
        Padding(
          padding: EdgeInsets.symmetric(horizontal: gap),
          child: const SectionHeading('New matches'),
        ),
        const SizedBox(height: 12),
        const NewMatchesRow(),
        SizedBox(height: theme.layoutTheme.gap(GapSize.lg)),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: gap),
          child: const SectionHeading('Messages'),
        ),
        const SizedBox(height: 4),
        const ConversationList(),
        if (context.dating.newMatches.isNotEmpty)
          Padding(
            padding: EdgeInsets.all(gap),
            child: _Nudge(match: context.dating.newMatches.first),
          ),
      ],
    );
  }
}

/// The likes tile and the new matches, as portrait tiles in a scrolling
/// row.
class NewMatchesRow extends StatelessWidget {
  const NewMatchesRow({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final session = context.dating;
    final gap = theme.layoutTheme.gap(GapSize.md);
    final fresh = session.newMatches;
    return SizedBox(
      height: 154,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.symmetric(horizontal: gap),
        children: [
          const LikesTile(),
          for (final m in fresh) ...[
            const SizedBox(width: 10),
            _MatchTile(match: m),
          ],
          if (fresh.isEmpty) ...[
            const SizedBox(width: 14),
            SizedBox(
              width: 180,
              child: Center(
                child: Text(
                  'Your new matches will show up here. Keep swiping!',
                  style: theme.textTheme.muted,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

/// A portrait tile in the new-matches row.
class _MatchTile extends StatelessWidget {
  const _MatchTile({required this.match});

  final Match match;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final profile = match.profile;
    return Pressable(
      onPressed: () => openChat(context, match),
      semanticLabel: 'New match, ${profile.name}',
      pressScale: .96,
      builder: (context, states) => SizedBox(
        width: 96,
        child: Column(
          children: [
            Stack(
              clipBehavior: Clip.none,
              children: [
                ClipRRect(
                  borderRadius: theme.radii.xl,
                  child: UnaRevealImage.asset(
                    profile.photos.first,
                    width: 96,
                    height: 124,
                    fit: BoxFit.cover,
                  ),
                ),
                if (match.superLike)
                  const Positioned(
                    right: -4,
                    bottom: -4,
                    child: _Badge(PhosphorIconsFill.star, superColor),
                  ),
              ],
            ),
            const SizedBox(height: 6),
            Text(
              profile.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.small.copyWith(
                color: theme.colorScheme.foreground,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge(this.icon, this.color);

  final IconData icon;
  final Color color;

  @override
  Widget build(BuildContext context) => Container(
    width: 26,
    height: 26,
    decoration: BoxDecoration(
      shape: BoxShape.circle,
      color: color,
      border: Border.all(
        color: UnaTheme.of(context).colorScheme.background,
        width: 2.5,
      ),
    ),
    child: Center(
      child: PhosphorIcon(icon, size: 13, color: const Color(0xFFFFFFFF)),
    ),
  );
}

/// How many people like you, over a blurred photograph of one of them:
/// the way to the Likes page.
class LikesTile extends StatelessWidget {
  const LikesTile({this.width = 96, this.height = 124, super.key});

  final double width;
  final double height;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final session = context.dating;
    final likes = session.likesYou;
    const white = Color(0xFFFFFFFF);
    return Pressable(
      onPressed: () => context.goTo(Destination.likes),
      semanticLabel: '${likes.length} likes',
      pressScale: .96,
      builder: (context, states) => SizedBox(
        width: width,
        child: Column(
          children: [
            Container(
              width: width,
              height: height,
              decoration: BoxDecoration(
                borderRadius: theme.radii.xl,
                border: Border.all(color: goldColor, width: 2.5),
              ),
              child: ClipRRect(
                borderRadius: theme.radii.lg,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (likes.isNotEmpty && session.gold)
                      UnaRevealImage.asset(
                        likes.first.photos.first,
                        fit: BoxFit.cover,
                      )
                    else if (likes.isNotEmpty)
                      ImageFiltered(
                        imageFilter: ui.ImageFilter.blur(
                          sigmaX: 12,
                          sigmaY: 12,
                        ),
                        child: UnaRevealImage.asset(
                          likes.first.photos.first,
                          fit: BoxFit.cover,
                        ),
                      )
                    else
                      const DecoratedBox(
                        decoration: BoxDecoration(gradient: goldGradient),
                      ),
                    const ColoredBox(color: Color(0x33000000)),
                    Center(
                      child: Container(
                        width: 40,
                        height: 40,
                        decoration: const BoxDecoration(
                          shape: BoxShape.circle,
                          gradient: goldGradient,
                        ),
                        child: Center(
                          child: Text(
                            '${likes.length}',
                            style: theme.textTheme.p.copyWith(
                              color: white,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Likes',
              style: theme.textTheme.small.copyWith(
                color: theme.colorScheme.foreground,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Every conversation, the latest first: portrait, name, the last line and
/// whose turn it is.
class ConversationList extends StatelessWidget {
  const ConversationList({this.selectedId, super.key});

  /// The open conversation, highlighted (on a desktop).
  final String? selectedId;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final session = context.dating;
    final threads = session.conversations;
    if (threads.isEmpty) {
      return Padding(
        padding: EdgeInsets.all(theme.layoutTheme.gap(GapSize.lg)),
        child: Text(
          'No conversations yet. Say hi to a new match!',
          style: theme.textTheme.muted,
        ),
      );
    }
    return Column(
      children: [
        for (final m in threads)
          _ThreadRow(match: m, selected: m.profile.id == selectedId),
      ],
    );
  }
}

class _ThreadRow extends StatelessWidget {
  const _ThreadRow({required this.match, required this.selected});

  final Match match;
  final bool selected;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final scheme = theme.colorScheme;
    final session = context.dating;
    final profile = match.profile;
    final last = match.last!;
    final typing = session.isTyping(match);
    final preview = typing
        ? 'typing…'
        : last.sticker != null
        ? '${last.fromMe ? 'You' : profile.name} sent a sticker ${last.sticker}'
        : last.photo != null
        ? '${last.fromMe ? 'You' : profile.name} sent a photo'
        : '${last.fromMe ? 'You: ' : ''}${last.text}';
    final yourTurn = !last.fromMe;
    return UnaListTile(
      selected: selected,
      onTap: () => openChat(context, match),
      leading: PersonAvatar(profile, size: 56, online: profile.online),
      title: Row(
        children: [
          Flexible(
            child: Text(
              profile.name,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.p.copyWith(
                color: scheme.foreground,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
          if (profile.verified) ...[
            const Gap.xs(),
            const VerifiedSeal(size: 15),
          ],
          if (yourTurn && !match.unread) ...[
            const Gap.sm(),
            UnaBadge(
              variant: UnaBadgeVariant.secondary,
              child: const Text('Your turn'),
            ),
          ],
        ],
      ),
      subtitle: Text(
        preview,
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
        style: theme.textTheme.small.copyWith(
          color: typing
              ? likeColor
              : match.unread
              ? scheme.foreground
              : scheme.mutedForeground,
          fontWeight: match.unread ? FontWeight.w700 : FontWeight.w400,
        ),
      ),
      trailing: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.end,
        children: [
          Text(ago(last.sentAt), style: theme.textTheme.caption),
          const SizedBox(height: 6),
          AnimatedOpacity(
            opacity: match.unread ? 1 : 0,
            duration: Motion.of(context).fast,
            child: Container(
              width: 10,
              height: 10,
              decoration: const BoxDecoration(
                shape: BoxShape.circle,
                gradient: brandGradient,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// A nudge to write to a new match, under the conversations.
class _Nudge extends StatelessWidget {
  const _Nudge({required this.match});

  final Match match;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final scheme = theme.colorScheme;
    final name = match.profile.name;
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        borderRadius: theme.radii.xl2,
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
          PersonAvatar(match.profile, size: 52, ring: true),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Say hi to $name',
                  style: theme.textTheme.p.copyWith(
                    color: scheme.foreground,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  'Matches who hear from you within a day are three times as likely to reply.',
                  style: theme.textTheme.small.copyWith(
                    color: scheme.mutedForeground,
                  ),
                ),
                const SizedBox(height: 10),
                GradientButton(
                  label: 'Write to $name',
                  height: 38,
                  leading: const PhosphorIcon(PhosphorIconsFill.chatCircleDots),
                  onPressed: () => openChat(context, match),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
