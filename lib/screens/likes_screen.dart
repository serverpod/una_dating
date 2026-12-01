import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:una/una.dart';
import 'package:una_dating/brand.dart';
import 'package:una_dating/data.dart';
import 'package:una_dating/screens/chat_screen.dart';
import 'package:una_dating/screens/profile_page.dart';
import 'package:una_dating/session.dart';
import 'package:una_dating/widgets/match_overlay.dart';
import 'package:una_dating/widgets/pieces.dart';

enum _LikesTab { likes, picks }

/// Who likes you — blurred until Una Gold shows them — and today's top
/// picks.
class LikesScreen extends StatefulWidget {
  const LikesScreen({super.key});

  @override
  State<LikesScreen> createState() => _LikesScreenState();
}

class _LikesScreenState extends State<LikesScreen> {
  var _tab = _LikesTab.likes;

  Future<void> _decide(Profile profile, Swipe swipe) async {
    final session = context.datingNow;
    final match = session.swipe(profile, swipe);
    if (match == null || !mounted) return;
    final write = await showMatch(context, match);
    if (write == true && mounted) openChat(context, match);
  }

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final session = context.dating;
    final insets = MediaQuery.paddingOf(context);
    final gap = theme.layoutTheme.gap(GapSize.md);
    final likes = session.likesYou;
    final picks = [
      for (final p in session.deck)
        if (!p.likesYou) p,
    ];
    final people = _tab == _LikesTab.likes ? likes : picks;
    return LayoutBuilder(
      builder: (context, constraints) {
        final width = (constraints.maxWidth - gap * 2).clamp(0.0, 900.0);
        final columns = (width / 200).floor().clamp(2, 4);
        final roomy = MediaQuery.sizeOf(context).width >= 1024;
        const spacing = 12.0;
        final tile = (width - spacing * (columns - 1)) / columns;
        return ListView(
          padding: EdgeInsets.fromLTRB(
            gap,
            insets.top + (roomy ? 40 : gap),
            gap,
            insets.bottom + gap,
          ),
          children: [
            if (roomy) ...[
              Text(
                'Likes',
                textAlign: TextAlign.center,
                style: theme.textTheme.h2.copyWith(
                  color: theme.colorScheme.foreground,
                  fontWeight: FontWeight.w800,
                ),
              ),
              SizedBox(height: gap),
            ],
            Center(
              child: UnaTabBar<_LikesTab>(
                value: _tab,
                onChanged: (tab) => setState(() => _tab = tab),
                variant: UnaTabBarVariant.segmented,
                tabs: [
                  UnaTab(
                    value: _LikesTab.likes,
                    child: Text('${likes.length} likes'),
                  ),
                  const UnaTab(
                    value: _LikesTab.picks,
                    child: Text('Top picks'),
                  ),
                ],
              ),
            ),
            SizedBox(height: gap),
            Text(
              _tab == _LikesTab.likes
                  ? session.gold
                        ? 'These people already like you. Like them back to match.'
                        : 'Upgrade to Gold to see who already likes you.'
                  : 'Picked for you every day, from people who share your interests.',
              textAlign: TextAlign.center,
              style: theme.textTheme.muted,
            ),
            SizedBox(height: gap),
            if (people.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 60),
                child: Column(
                  children: [
                    GradientMask(
                      gradient: goldGradient,
                      child: const PhosphorIcon(
                        PhosphorIconsFill.heartStraight,
                        size: 56,
                      ),
                    ),
                    const Gap.md(),
                    Text(
                      _tab == _LikesTab.likes
                          ? 'No new likes right now. A boost brings more.'
                          : 'You have seen today’s picks. Come back tomorrow.',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.muted,
                    ),
                  ],
                ),
              )
            else
              Wrap(
                spacing: spacing,
                runSpacing: spacing,
                alignment: WrapAlignment.center,
                children: [
                  for (final p in people)
                    SizedBox(
                      width: tile,
                      height: tile / .72,
                      child: _LikeTile(
                        profile: p,
                        hidden: _tab == _LikesTab.likes && !session.gold,
                        pick: _tab == _LikesTab.picks,
                        onOpen: () => _tab == _LikesTab.likes && !session.gold
                            ? showUpgrade(context)
                            : openProfile(
                                context,
                                p,
                                onDecision: (swipe) => _decide(p, swipe),
                              ),
                        onLike: () => _decide(p, Swipe.like),
                        onPass: () => _decide(p, Swipe.pass),
                      ),
                    ),
                ],
              ),
            if (!session.gold && _tab == _LikesTab.likes) ...[
              SizedBox(height: theme.layoutTheme.gap(GapSize.lg)),
              Center(
                child: GradientButton(
                  label: 'See who likes you',
                  gradient: goldGradient,
                  leading: const PhosphorIcon(PhosphorIconsFill.crown),
                  onPressed: () => showUpgrade(context),
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

class _LikeTile extends StatelessWidget {
  const _LikeTile({
    required this.profile,
    required this.hidden,
    required this.pick,
    required this.onOpen,
    required this.onLike,
    required this.onPass,
  });

  final Profile profile;

  /// Blurred, with the name kept back: who likes you, without Gold.
  final bool hidden;
  final bool pick;
  final VoidCallback onOpen;
  final VoidCallback onLike;
  final VoidCallback onPass;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    const white = Color(0xFFFFFFFF);
    final photo = UnaRevealImage.asset(profile.photos.first, fit: BoxFit.cover);
    return Pressable(
      onPressed: onOpen,
      semanticLabel: hidden
          ? 'Someone who likes you'
          : '${profile.name}, ${profile.age}',
      pressScale: .97,
      builder: (context, states) => ClipRRect(
        borderRadius: theme.radii.xl2,
        child: Stack(
          fit: StackFit.expand,
          children: [
            if (hidden)
              ImageFiltered(
                imageFilter: ui.ImageFilter.blur(sigmaX: 16, sigmaY: 16),
                child: photo,
              )
            else
              photo,
            const DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  stops: [.45, 1],
                  colors: [Color(0x00000000), Color(0xB3000000)],
                ),
              ),
            ),
            if (pick)
              Positioned(
                top: 10,
                left: 10,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    gradient: goldGradient,
                    borderRadius: theme.radii.full,
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const PhosphorIcon(
                        PhosphorIconsFill.crown,
                        size: 12,
                        color: white,
                      ),
                      const Gap.xs(),
                      Text(
                        'Top pick',
                        style: theme.textTheme.caption.copyWith(
                          color: white,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            Positioned(
              left: 12,
              right: 12,
              bottom: 12,
              child: hidden
                  ? Row(
                      children: [
                        const PhosphorIcon(
                          PhosphorIconsFill.lockSimple,
                          size: 16,
                          color: white,
                        ),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            '${profile.distanceKm} km away',
                            style: theme.textTheme.small.copyWith(
                              color: white,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ),
                      ],
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          '${profile.name}, ${profile.age}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.large.copyWith(
                            color: white,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        const Gap.sm(),
                        Row(
                          children: [
                            Expanded(
                              child: _MiniAction(
                                PhosphorIconsBold.x,
                                passColor,
                                'Pass',
                                onPass,
                              ),
                            ),
                            const Gap.sm(),
                            Expanded(
                              child: _MiniAction(
                                PhosphorIconsFill.heart,
                                likeColor,
                                'Like',
                                onLike,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniAction extends StatelessWidget {
  const _MiniAction(this.icon, this.color, this.label, this.onPressed);

  final IconData icon;
  final Color color;
  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return Pressable(
      onPressed: onPressed,
      semanticLabel: label,
      semanticContainer: true,
      pressScale: .9,
      builder: (context, states) => Container(
        height: 34,
        decoration: BoxDecoration(
          color: states.contains(WidgetState.hovered)
              ? const Color(0xF2FFFFFF)
              : const Color(0xD9FFFFFF),
          borderRadius: BorderRadius.circular(99),
        ),
        child: Center(child: PhosphorIcon(icon, size: 18, color: color)),
      ),
    );
  }
}

/// The plans: Plus, Gold and Platinum, for a week, a month or six months.
/// A demo: choosing one charges nothing and turns Gold on.
Future<void> showUpgrade(BuildContext context) => showFlow<void>(
  context,
  title: 'Upgrade your dating',
  description: 'More matches, fewer missed chances. Cancel anytime.',
  maxWidth: 560,
  builder: (context) => const _Plans(),
);

class _Plan {
  const _Plan(
    this.name,
    this.tagline,
    this.weekly,
    this.gradient,
    this.features,
  );

  final String name;
  final String tagline;
  final double weekly;
  final Gradient gradient;
  final List<String> features;
}

const _plans = [
  _Plan(
    'Plus',
    'The essentials',
    2.49,
    LinearGradient(colors: [Color(0xFFFF8FA8), Color(0xFFF0306E)]),
    ['Unlimited likes', 'Unlimited rewinds', 'Passport to any city'],
  ),
  _Plan(
    'Gold',
    'Most popular',
    4.99,
    goldGradient,
    [
      'Everything in Plus',
      'See who likes you',
      'Top picks every day',
      '1 free boost a month',
    ],
  ),
  _Plan(
    'Platinum',
    'The full experience',
    7.99,
    LinearGradient(colors: [Color(0xFF8F8F9E), Color(0xFF3B3B48)]),
    [
      'Everything in Gold',
      'Message before matching',
      'Your likes seen first',
      'Super likes every week',
    ],
  ),
];

enum _Term { week, month, half }

class _Plans extends StatefulWidget {
  const _Plans();

  @override
  State<_Plans> createState() => _PlansState();
}

class _PlansState extends State<_Plans> {
  var _plan = 1;
  var _term = _Term.month;

  double get _discount => switch (_term) {
    _Term.week => 1,
    _Term.month => .8,
    _Term.half => .55,
  };

  int get _weeks => switch (_term) {
    _Term.week => 1,
    _Term.month => 4,
    _Term.half => 26,
  };

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final scheme = theme.colorScheme;
    final plan = _plans[_plan];
    final weekly = plan.weekly * _discount;
    final total = weekly * _weeks;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            for (var i = 0; i < _plans.length; i++) ...[
              if (i > 0) const Gap.sm(),
              Expanded(
                child: _PlanCard(
                  plan: _plans[i],
                  selected: i == _plan,
                  onTap: () => setState(() => _plan = i),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 16),
        UnaSegmentedControl<_Term>(
          expands: true,
          value: _term,
          onChanged: (t) => setState(() => _term = t),
          segments: const [
            UnaSegment(value: _Term.week, label: Text('1 week')),
            UnaSegment(value: _Term.month, label: Text('1 month')),
            UnaSegment(value: _Term.half, label: Text('6 months')),
          ],
        ),
        const SizedBox(height: 16),
        for (final f in plan.features)
          Padding(
            padding: const EdgeInsets.only(bottom: 8),
            child: Row(
              children: [
                GradientMask(
                  gradient: plan.gradient,
                  child: const PhosphorIcon(
                    PhosphorIconsFill.checkCircle,
                    size: 20,
                  ),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    f,
                    style: theme.textTheme.p.copyWith(color: scheme.foreground),
                  ),
                ),
              ],
            ),
          ),
        const Gap.sm(),
        Text(
          '€${weekly.toStringAsFixed(2)} a week · €${total.toStringAsFixed(2)} in total'
          '${_term == _Term.week ? '' : ' · save ${((1 - _discount) * 100).round()} %'}',
          textAlign: TextAlign.center,
          style: theme.textTheme.small.copyWith(color: scheme.mutedForeground),
        ),
        const Gap.md(),
        GradientButton(
          label: 'Get Una ${plan.name}',
          gradient: plan.gradient,
          expand: true,
          onPressed: () {
            final session = context.datingNow;
            Navigator.of(context).pop();
            session.setGold(true);
            showDatingToast(
              context,
              'Welcome to Una ${plan.name} ✨',
              description:
                  'A demo: nothing was charged. Your likes are unblurred.',
              variant: UnaToastVariant.success,
            );
          },
        ),
        const Gap.sm(),
        Text(
          'Una Dating is a demo app. No payment is taken.',
          textAlign: TextAlign.center,
          style: theme.textTheme.caption,
        ),
      ],
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard({
    required this.plan,
    required this.selected,
    required this.onTap,
  });

  final _Plan plan;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final scheme = theme.colorScheme;
    const white = Color(0xFFFFFFFF);
    return Pressable(
      onPressed: onTap,
      selected: selected,
      semanticLabel: 'Una ${plan.name}',
      pressScale: .97,
      builder: (context, states) => AnimatedContainer(
        duration: Motion.of(context).normal,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          borderRadius: theme.radii.xl,
          gradient: selected ? plan.gradient : null,
          color: selected ? null : scheme.border,
        ),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 14),
          decoration: BoxDecoration(
            borderRadius: theme.radii.lg,
            color: selected ? null : scheme.card,
            gradient: selected ? plan.gradient : null,
          ),
          child: Column(
            children: [
              PhosphorIcon(
                PhosphorIconsFill.crown,
                size: 22,
                color: selected ? white : scheme.mutedForeground,
              ),
              const SizedBox(height: 6),
              Text(
                plan.name,
                style: theme.textTheme.large.copyWith(
                  color: selected ? white : scheme.foreground,
                  fontWeight: FontWeight.w800,
                ),
              ),
              Text(
                plan.tagline,
                textAlign: TextAlign.center,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.caption.copyWith(
                  color: selected ? const Color(0xE6FFFFFF) : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
