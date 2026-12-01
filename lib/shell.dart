import 'package:flutter/widgets.dart';
import 'package:flutter_solidart/flutter_solidart.dart';
import 'package:una/una.dart';
import 'package:una_dating/app_state.dart';
import 'package:una_dating/brand.dart';
import 'package:una_dating/data.dart';
import 'package:una_dating/navigation.dart';
import 'package:una_dating/screens/chat_screen.dart';
import 'package:una_dating/screens/discover_screen.dart';
import 'package:una_dating/screens/likes_screen.dart';
import 'package:una_dating/screens/messages_screen.dart';
import 'package:una_dating/screens/profile_screen.dart';
import 'package:una_dating/screens/settings_screen.dart';
import 'package:una_dating/session.dart';
import 'package:una_dating/theme.dart';
import 'package:una_dating/widgets/logo.dart';
import 'package:una_dating/widgets/pieces.dart';
import 'package:una_dating/widgets/profile_view.dart';

/// Una Dating's chrome around the selected destination.
///
/// * **Phone and tablet** — an app bar per destination and the floating
///   bottom bar: Discover, Likes, Messages and Profile.
/// * **Desktop** (from [wideShellFrom]) — a panel down the side with you,
///   your matches and your messages; beside it the deck, a conversation
///   (with the match's profile beside it on a wide window), Likes or your
///   profile.
class DatingShell extends StatefulWidget {
  const DatingShell({super.key});

  @override
  State<DatingShell> createState() => _DatingShellState();
}

class _DatingShellState extends State<DatingShell> {
  var _precached = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_precached) return;
    _precached = true;
    // Every portrait is on the first screens, and two of them are the match
    // moment's: decode them up front, so they are there rather than
    // revealed. (The deck precaches its own cards.)
    precachePhotos(context, [
      for (final p in profilesById.values) p.avatar,
      MyProfile.avatar,
    ]);
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final wide = constraints.maxWidth >= wideShellFrom;
        return SignalBuilder(
          builder: (context, _) {
            final destination = destinationProvider.of(context).value;
            final thread = openThreadProvider.of(context).value;
            final tab = panelTabProvider.of(context).value;
            return wide
                ? _DesktopShell(
                    destination: destination,
                    thread: thread,
                    tab: tab,
                    showProfile: constraints.maxWidth >= 1280,
                  )
                : _PhoneShell(destination: destination);
          },
        );
      },
    );
  }
}

List<UnaNavigationDestination> _destinations(DatingSession session) => [
  const UnaNavigationDestination(
    icon: PhosphorIcon(PhosphorIconsRegular.cards),
    selectedIcon: PhosphorIcon(PhosphorIconsFill.cards),
    label: 'Discover',
  ),
  UnaNavigationDestination(
    icon: const PhosphorIcon(PhosphorIconsRegular.heartStraight),
    selectedIcon: const PhosphorIcon(PhosphorIconsFill.heartStraight),
    label: 'Likes',
    badgeCount: session.likesYou.length,
  ),
  UnaNavigationDestination(
    icon: const PhosphorIcon(PhosphorIconsRegular.chatsCircle),
    selectedIcon: const PhosphorIcon(PhosphorIconsFill.chatsCircle),
    label: 'Messages',
    badgeCount: session.unreadCount,
  ),
  const UnaNavigationDestination(
    icon: PhotoAvatar(MyProfile.avatar, initials: 'A', size: 26),
    label: 'Profile',
  ),
];

class _PhoneShell extends StatelessWidget {
  const _PhoneShell({required this.destination});

  final Destination destination;

  @override
  Widget build(BuildContext context) {
    final session = context.dating;
    return UnaNavigationScaffold(
      layout: UnaNavigationLayout.bottomBar,
      selectedIndex: destination.index,
      onDestinationSelected: (i) => context.goTo(Destination.values[i]),
      destinations: _destinations(session),
      // On a phone Discover's card runs under the bar: the bar is dark
      // glass over it, and the app's own glass on every other page.
      bottomBarBuilder: (context, bar) => OnPhoto(
        onPhoto:
            destination == Destination.discover &&
            session.deck.isNotEmpty &&
            UnaTheme.of(context).formFactor == FormFactor.mobile,
        child: bar,
      ),
      mobileAppBar: _PhoneAppBar(destination: destination),
      body: DestinationStack(
        index: destination.index,
        builders: [
          (context) => const DiscoverScreen(),
          (context) => const LikesScreen(),
          (context) => const MessagesScreen(),
          (context) => const ProfileScreen(),
        ],
      ),
    );
  }
}

class _PhoneAppBar extends StatelessWidget {
  const _PhoneAppBar({required this.destination});

  final Destination destination;

  @override
  Widget build(BuildContext context) {
    final settings = UnaIconButton(
      icon: const PhosphorIcon(PhosphorIconsRegular.slidersHorizontal),
      semanticLabel: 'Settings',
      onPressed: () => openSettings(context),
    );
    return switch (destination) {
      Destination.discover => UnaAppBar(
        title: DatingLogo(onPressed: () => context.goTo(Destination.discover)),
        actions: [
          UnaIconButton(
            icon: const PhosphorIcon(PhosphorIconsRegular.shieldCheck),
            semanticLabel: 'Safety centre',
            onPressed: () => showDemoToast(
              context,
              'Safety centre',
              description: 'Meet in public, tell a friend, trust your gut.',
            ),
          ),
          settings,
        ],
      ),
      Destination.likes => const UnaAppBar(title: Text('Likes')),
      Destination.messages => const UnaAppBar(title: Text('Messages')),
      Destination.profile => UnaAppBar(
        title: const Text('Profile'),
        actions: [settings],
      ),
    };
  }
}

class _DesktopShell extends StatelessWidget {
  const _DesktopShell({
    required this.destination,
    required this.thread,
    required this.tab,
    required this.showProfile,
  });

  final Destination destination;
  final String? thread;
  final int tab;

  /// Whether a conversation has the match's profile beside it.
  final bool showProfile;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final session = context.dating;
    final match = thread == null ? null : session.matchWith(thread!);
    final Widget main;
    if (match != null) {
      main = Row(
        children: [
          Expanded(
            child: ChatView(
              key: ValueKey(match.profile.id),
              match: match,
              showHeader: true,
            ),
          ),
          if (showProfile)
            Container(
              width: 380,
              decoration: BoxDecoration(
                color: theme.colorScheme.card,
                border: BorderDirectional(
                  start: BorderSide(color: theme.colorScheme.border),
                ),
              ),
              child: ProfileView(
                key: ValueKey('profile-${match.profile.id}'),
                profile: match.profile,
              ),
            ),
        ],
      );
    } else {
      main = DestinationStack(
        index: destination == Destination.messages
            ? Destination.discover.index
            : destination.index,
        builders: [
          (context) => const DiscoverScreen(),
          (context) => const LikesScreen(),
          (context) => const DiscoverScreen(),
          (context) => const ProfileScreen(),
        ],
      );
    }
    return UnaScaffold(
      body: Row(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          SizedBox(
            width: 360,
            child: _Panel(tab: tab, thread: thread, destination: destination),
          ),
          Expanded(
            child: ColoredBox(
              color: theme.colorScheme.background,
              child: main,
            ),
          ),
        ],
      ),
    );
  }
}

/// The desktop's side panel: you at the top, then your matches or your
/// messages.
class _Panel extends StatelessWidget {
  const _Panel({
    required this.tab,
    required this.thread,
    required this.destination,
  });

  final int tab;
  final String? thread;
  final Destination destination;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final scheme = theme.colorScheme;
    final session = context.dating;
    return DecoratedBox(
      decoration: BoxDecoration(
        color: scheme.card,
        border: BorderDirectional(end: BorderSide(color: scheme.border)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _PanelHeader(),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 14, 16, 6),
            child: UnaTabBar<int>(
              value: tab,
              expandTabs: true,
              variant: UnaTabBarVariant.segmented,
              onChanged: (t) => panelTabProvider.of(context).value = t,
              tabs: [
                UnaTab(
                  value: 0,
                  child: Text('Matches · ${session.matches.length}'),
                ),
                UnaTab(
                  value: 1,
                  trailing: session.unreadCount > 0
                      ? Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            shape: BoxShape.circle,
                            gradient: brandGradient,
                          ),
                        )
                      : null,
                  child: const Text('Messages'),
                ),
              ],
            ),
          ),
          Expanded(
            child: tab == 0
                ? const _MatchesGrid()
                : SingleChildScrollView(
                    padding: const EdgeInsets.symmetric(vertical: 6),
                    child: ConversationList(selectedId: thread),
                  ),
          ),
          if (!session.gold)
            const Padding(
              padding: EdgeInsets.fromLTRB(16, 8, 16, 0),
              child: _GoldPromo(),
            ),
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 14),
            child: Row(
              children: [
                Expanded(
                  child: UnaButton(
                    variant:
                        destination == Destination.discover && thread == null
                        ? UnaButtonVariant.secondary
                        : UnaButtonVariant.ghost,
                    leading: const PhosphorIcon(PhosphorIconsFill.cards),
                    onPressed: () => context.goTo(Destination.discover),
                    child: const Text('Discover'),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  child: UnaButton(
                    variant: destination == Destination.likes && thread == null
                        ? UnaButtonVariant.secondary
                        : UnaButtonVariant.ghost,
                    leading: GradientMask(
                      gradient: goldGradient,
                      child: const PhosphorIcon(PhosphorIconsFill.crown),
                    ),
                    onPressed: () => context.goTo(Destination.likes),
                    child: Text('Likes · ${session.likesYou.length}'),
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

class _PanelHeader extends StatelessWidget {
  const _PanelHeader();

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    const white = Color(0xFFFFFFFF);
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 18, 10, 18),
      decoration: const BoxDecoration(gradient: brandGradient),
      child: Row(
        children: [
          Pressable(
            onPressed: () => context.goTo(Destination.profile),
            semanticLabel: 'Your profile',
            builder: (context, states) => Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  padding: const EdgeInsets.all(2),
                  decoration: const BoxDecoration(
                    shape: BoxShape.circle,
                    color: white,
                  ),
                  child: const PhotoAvatar(
                    MyProfile.avatar,
                    initials: 'A',
                    size: 40,
                  ),
                ),
                const SizedBox(width: 10),
                Text(
                  'My profile',
                  style: theme.textTheme.p.copyWith(
                    color: white,
                    fontWeight: FontWeight.w700,
                    decoration: states.contains(WidgetState.hovered)
                        ? TextDecoration.underline
                        : null,
                    decorationColor: white,
                  ),
                ),
              ],
            ),
          ),
          const Spacer(),
          const _ShellMenu(),
        ],
      ),
    );
  }
}

/// The desktop panel's menu: settings, appearance and Liquid Glass.
class _ShellMenu extends StatelessWidget {
  const _ShellMenu();

  @override
  Widget build(BuildContext context) {
    final dark = themeModeProvider.of(context).value == UnaThemeMode.dark;
    final glass = liquidGlassProvider.of(context);
    const white = Color(0xFFFFFFFF);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        UnaIconButton.ghost(
          icon: PhosphorIcon(
            dark ? PhosphorIconsRegular.sun : PhosphorIconsRegular.moon,
            color: white,
          ),
          semanticLabel: dark ? 'Light mode' : 'Dark mode',
          onPressed: () => toggleThemeMode(context),
        ),
        UnaDropdownMenu(
          items: [
            UnaMenuItem(
              leading: const PhosphorIcon(PhosphorIconsRegular.gearSix),
              onPressed: () => openSettings(context),
              child: const Text('Settings'),
            ),
            UnaMenuItem(
              leading: const PhosphorIcon(PhosphorIconsRegular.drop),
              items: [
                for (final mode in LiquidGlassMode.values)
                  UnaMenuItem(
                    leading: mode == glass.value
                        ? const PhosphorIcon(PhosphorIconsBold.check)
                        : const SizedBox.square(dimension: 16),
                    onPressed: () => glass.value = mode,
                    child: Text(switch (mode) {
                      LiquidGlassMode.auto => 'Automatic',
                      LiquidGlassMode.always => 'On',
                      LiquidGlassMode.never => 'Off',
                    }),
                  ),
              ],
              child: const Text('Liquid Glass'),
            ),
            const UnaMenuDivider(),
            UnaMenuItem(
              leading: const PhosphorIcon(PhosphorIconsRegular.signOut),
              onPressed: () => showDemoToast(
                context,
                'You stay logged in',
                description: 'There is nowhere to log out to. Stay a while!',
              ),
              child: const Text('Log out'),
            ),
          ],
          builder: (context, controller, _) => UnaIconButton.ghost(
            icon: const PhosphorIcon(
              PhosphorIconsRegular.dotsThreeOutline,
              color: white,
            ),
            semanticLabel: 'More',
            onPressed: controller.toggle,
          ),
        ),
      ],
    );
  }
}

/// Every match as a portrait tile, Likes first; new matches carry a dot.
class _MatchesGrid extends StatelessWidget {
  const _MatchesGrid();

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final session = context.dating;
    final matches = [...session.newMatches, ...session.conversations];
    const white = Color(0xFFFFFFFF);
    return LayoutBuilder(
      builder: (context, constraints) {
        const spacing = 10.0;
        final w = (constraints.maxWidth - 32 - spacing * 2) / 3;
        final h = w / .74;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
          child: Wrap(
            spacing: spacing,
            runSpacing: spacing,
            children: [
              LikesTile(width: w, height: h - 22),
              for (final m in matches)
                Pressable(
                  onPressed: () => openChat(context, m),
                  semanticLabel: m.profile.name,
                  pressScale: .96,
                  builder: (context, states) => SizedBox(
                    width: w,
                    height: h,
                    child: ClipRRect(
                      borderRadius: theme.radii.xl,
                      child: Stack(
                        fit: StackFit.expand,
                        children: [
                          UnaRevealImage.asset(
                            m.profile.photos.first,
                            fit: BoxFit.cover,
                          ),
                          const DecoratedBox(
                            decoration: BoxDecoration(
                              gradient: LinearGradient(
                                begin: Alignment.topCenter,
                                end: Alignment.bottomCenter,
                                stops: [.55, 1],
                                colors: [Color(0x00000000), Color(0xB3000000)],
                              ),
                            ),
                          ),
                          if (m.isNew || m.unread)
                            Positioned(
                              top: 8,
                              right: 8,
                              child: Container(
                                width: 10,
                                height: 10,
                                decoration: BoxDecoration(
                                  shape: BoxShape.circle,
                                  gradient: brandGradient,
                                  border: Border.all(color: white, width: 1.5),
                                ),
                              ),
                            ),
                          Positioned(
                            left: 8,
                            right: 8,
                            bottom: 8,
                            child: Text(
                              m.profile.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: theme.textTheme.small.copyWith(
                                color: white,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }
}

/// Una Gold, offered at the foot of the desktop panel.
class _GoldPromo extends StatelessWidget {
  const _GoldPromo();

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    const white = Color(0xFFFFFFFF);
    final likes = context.dating.likesYou.length;
    return Pressable(
      onPressed: () => showUpgrade(context),
      semanticLabel: 'Get Una Gold',
      pressScale: .98,
      builder: (context, states) => Container(
        padding: const EdgeInsets.fromLTRB(14, 12, 14, 12),
        decoration: ShadowDecoration.box(
          gradient: goldGradient,
          borderRadius: theme.radii.xl,
          shadows: [
            BoxShadow(
              color: const Color(0xFFD9822B).withValues(
                alpha: states.contains(WidgetState.hovered) ? .4 : .22,
              ),
              blurRadius: 18,
              offset: const Offset(0, 6),
            ),
          ],
        ),
        child: Row(
          children: [
            const PhosphorIcon(PhosphorIconsFill.crown, color: white, size: 26),
            const Gap.md(),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    '$likes people like you',
                    style: theme.textTheme.p.copyWith(
                      color: white,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  Text(
                    'See who with Una Gold',
                    style: theme.textTheme.small.copyWith(
                      color: const Color(0xF2FFFFFF),
                    ),
                  ),
                ],
              ),
            ),
            const PhosphorIcon(
              PhosphorIconsBold.caretRight,
              color: white,
              size: 18,
            ),
          ],
        ),
      ),
    );
  }
}
