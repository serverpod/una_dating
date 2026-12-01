import 'package:flutter/widgets.dart';
import 'package:una/una.dart';
import 'package:una_dating/brand.dart';
import 'package:una_dating/data.dart';
import 'package:una_dating/navigation.dart';
import 'package:una_dating/screens/edit_profile_screen.dart';
import 'package:una_dating/screens/likes_screen.dart';
import 'package:una_dating/screens/settings_screen.dart';
import 'package:una_dating/session.dart';
import 'package:una_dating/widgets/pieces.dart';
import 'package:una_dating/widgets/profile_card.dart';

/// Your own profile: how complete it is, your plan, what you have left to
/// spend, and the way to editing, previewing and settings.
///
/// On a wide window your card sits beside it, as others see it.
class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final insets = MediaQuery.paddingOf(context);
    final gap = theme.layoutTheme.gap(GapSize.lg);
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= 900;
        final details = Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const _Header(),
            SizedBox(height: gap),
            const _PlanCard(),
            SizedBox(height: gap),
            const _Stats(),
            SizedBox(height: gap),
            const _Strength(),
            SizedBox(height: gap),
            UnaListSection(
              children: [
                UnaListTile(
                  leading: const PhosphorIcon(PhosphorIconsRegular.gearSix),
                  title: const Text('Settings'),
                  subtitle: const Text('Discovery, notifications, appearance'),
                  showChevron: true,
                  onTap: () => openSettings(context),
                ),
                UnaListTile(
                  leading: const PhosphorIcon(PhosphorIconsRegular.shieldCheck),
                  title: const Text('Safety centre'),
                  subtitle: const Text('Tips for meeting safely, and tools'),
                  showChevron: true,
                  onTap: () => showDemoToast(
                    context,
                    'Safety centre',
                    description:
                        'Meet in public, tell a friend, trust your gut.',
                  ),
                ),
                UnaListTile(
                  leading: const PhosphorIcon(PhosphorIconsRegular.lifebuoy),
                  title: const Text('Help and support'),
                  showChevron: true,
                  onTap: () => showDemoToast(context, 'We are here to help'),
                ),
              ],
            ),
          ],
        );
        return ListView(
          padding: EdgeInsets.fromLTRB(
            gap,
            insets.top + (MediaQuery.sizeOf(context).width >= 1024 ? 40 : gap),
            gap,
            insets.bottom + gap,
          ),
          children: [
            Center(
              child: ConstrainedBox(
                constraints: BoxConstraints(maxWidth: wide ? 1000 : 560),
                child: wide
                    ? Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const SizedBox(width: 340, child: _Preview()),
                          SizedBox(width: gap * 1.5),
                          Expanded(child: details),
                        ],
                      )
                    : details,
              ),
            ),
          ],
        );
      },
    );
  }
}

/// Your card, as the deck shows it to others.
class _Preview extends StatefulWidget {
  const _Preview();

  @override
  State<_Preview> createState() => _PreviewState();
}

class _PreviewState extends State<_Preview> {
  var _photo = 0;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final me = context.dating.me;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'How others see you',
          style: theme.textTheme.small.copyWith(
            color: theme.colorScheme.mutedForeground,
            fontWeight: FontWeight.w700,
          ),
        ),
        const SizedBox(height: 10),
        AspectRatio(
          aspectRatio: .66,
          child: ProfileCard(
            profile: me,
            photoIndex: _photo.clamp(0, me.photos.length - 1),
            onStep: (by) => setState(
              () => _photo = (_photo + by).clamp(0, me.photos.length - 1),
            ),
          ),
        ),
      ],
    );
  }
}

class _Header extends StatelessWidget {
  const _Header();

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final scheme = theme.colorScheme;
    final session = context.dating;
    final (strength, _) = session.profileStrength;
    return Column(
      children: [
        SizedBox(
          width: 132,
          height: 132,
          child: Stack(
            alignment: Alignment.center,
            children: [
              UnaProgressRing(
                value: strength,
                size: 132,
                strokeWidth: 5,
                color: scheme.tint,
                semanticLabel: 'Profile strength',
              ),
              const PhotoAvatar(MyProfile.avatar, initials: 'A', size: 112),
              Positioned(
                bottom: -2,
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    gradient: brandGradient,
                    borderRadius: theme.radii.full,
                    border: Border.all(color: scheme.background, width: 2),
                  ),
                  child: Text(
                    '${(strength * 100).round()} %',
                    style: theme.textTheme.small.copyWith(
                      color: const Color(0xFFFFFFFF),
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 14),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              '${MyProfile.name}, ${MyProfile.age}',
              style: theme.textTheme.h3.copyWith(
                color: scheme.foreground,
                fontWeight: FontWeight.w800,
              ),
            ),
            const SizedBox(width: 6),
            const VerifiedSeal(size: 22),
          ],
        ),
        Text(
          '${MyProfile.job} · ${MyProfile.city}',
          style: theme.textTheme.muted,
        ),
        const SizedBox(height: 16),
        Wrap(
          alignment: WrapAlignment.center,
          spacing: 8,
          runSpacing: 8,
          children: [
            UnaButton(
              leading: const PhosphorIcon(PhosphorIconsBold.pencilSimple),
              onPressed: () => context.pushPage<void>(
                (context) => const EditProfileScreen(),
              ),
              child: const Text('Edit profile'),
            ),
            UnaButton.outline(
              leading: const PhosphorIcon(PhosphorIconsRegular.eye),
              onPressed: () => _preview(context),
              child: const Text('Preview'),
            ),
          ],
        ),
      ],
    );
  }

  void _preview(BuildContext context) {
    showUnaDialog<void>(
      context: context,
      builder: (context) => UnaDialog(
        title: const Text('Your card'),
        style: const UnaDialogTheme(constraints: BoxConstraints(maxWidth: 380)),
        child: const _Preview(),
      ),
    );
  }
}

class _PlanCard extends StatelessWidget {
  const _PlanCard();

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final gold = context.dating.gold;
    const white = Color(0xFFFFFFFF);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: ShadowDecoration.box(
        gradient: goldGradient,
        borderRadius: theme.radii.xl2,
        shadows: const [
          BoxShadow(
            color: Color(0x33D9822B),
            blurRadius: 24,
            offset: Offset(0, 8),
          ),
        ],
      ),
      child: Row(
        children: [
          const PhosphorIcon(PhosphorIconsFill.crown, color: white, size: 34),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  gold ? 'You are on Una Gold' : 'Una Gold',
                  style: theme.textTheme.large.copyWith(
                    color: white,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                Text(
                  gold
                      ? 'See who likes you, top picks and a boost a month.'
                      : 'See who likes you and get top picks every day.',
                  style: theme.textTheme.small.copyWith(
                    color: const Color(0xF2FFFFFF),
                  ),
                ),
              ],
            ),
          ),
          if (!gold) ...[
            const Gap.md(),
            Pressable(
              onPressed: () => showUpgrade(context),
              semanticLabel: 'Get Una Gold',
              pressScale: .95,
              builder: (context, states) => Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 10,
                ),
                decoration: BoxDecoration(
                  color: white,
                  borderRadius: theme.radii.full,
                ),
                child: Text(
                  'Get Gold',
                  style: theme.textTheme.small.copyWith(
                    color: const Color(0xFFB4650F),
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _Stats extends StatelessWidget {
  const _Stats();

  @override
  Widget build(BuildContext context) {
    final session = context.dating;
    return Row(
      children: [
        Expanded(
          child: _Stat(
            icon: PhosphorIconsFill.star,
            color: superColor,
            value: '${session.superLikes}',
            label: 'Super likes',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _Stat(
            icon: PhosphorIconsFill.lightning,
            color: boostColor,
            value: session.boostActive ? 'On' : '${session.boosts}',
            label: 'Boosts',
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _Stat(
            icon: PhosphorIconsFill.heart,
            color: passColor,
            value: '${session.matches.length}',
            label: 'Matches',
          ),
        ),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({
    required this.icon,
    required this.color,
    required this.value,
    required this.label,
  });

  final IconData icon;
  final Color color;
  final String value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return UnaCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          SizedBox(width: double.infinity),
          PhosphorIcon(icon, color: color, size: 26),
          const SizedBox(height: 6),
          Text(
            value,
            style: theme.textTheme.h3.copyWith(
              color: theme.colorScheme.foreground,
              fontWeight: FontWeight.w800,
            ),
          ),
          Text(label, style: theme.textTheme.caption, maxLines: 1),
        ],
      ),
    );
  }
}

class _Strength extends StatelessWidget {
  const _Strength();

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final (strength, tips) = context.dating.profileStrength;
    return UnaCard(
      title: const Text('Profile strength'),
      description: Text(
        tips.isEmpty
            ? 'Your profile is complete. Nice work!'
            : 'Complete profiles get up to 3× more matches.',
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          UnaProgressBar(value: strength, color: theme.colorScheme.tint),
          if (tips.isNotEmpty) const Gap.sm(),
          for (final tip in tips)
            UnaButton.ghost(
              leading: PhosphorIcon(
                PhosphorIconsRegular.plusCircle,
                color: theme.colorScheme.tint,
              ),
              style: const UnaButtonTheme(
                mainAxisAlignment: MainAxisAlignment.start,
              ),
              onPressed: () => context.pushPage<void>(
                (context) => const EditProfileScreen(),
              ),
              child: Text(tip),
            ),
        ],
      ),
    );
  }
}
