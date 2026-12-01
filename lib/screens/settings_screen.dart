import 'package:flutter/widgets.dart';
import 'package:flutter_solidart/flutter_solidart.dart';
import 'package:una/una.dart';
import 'package:una_dating/app_state.dart';
import 'package:una_dating/navigation.dart';
import 'package:una_dating/session.dart';
import 'package:una_dating/widgets/pieces.dart';

/// Opens the settings as a page.
void openSettings(BuildContext context) =>
    context.pushPage<void>((context) => const SettingsScreen());

/// Discovery, notifications, appearance, safety and the account.
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    final session = context.dating;
    final gap = theme.layoutTheme.gap(GapSize.lg);
    final text = theme.textTheme;
    void set(VoidCallback change) => context.datingNow.update(change);
    return UnaScaffold(
      appBar: UnaAppBar(title: const Text('Settings')),
      body: Builder(
        builder: (context) {
          final insets = MediaQuery.paddingOf(context);
          return ListView(
            padding: EdgeInsets.fromLTRB(
              gap,
              insets.top + gap,
              gap,
              insets.bottom + gap,
            ),
            children: [
              Center(
                child: ConstrainedBox(
                  constraints: const BoxConstraints(maxWidth: 600),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      UnaListSection(
                        header: const Text('Discovery'),
                        children: [
                          UnaListTile(
                            leading: const PhosphorIcon(
                              PhosphorIconsRegular.mapPin,
                            ),
                            title: const Text('Location'),
                            value: const Text('Lisbon, Portugal'),
                            showChevron: true,
                            onTap: () => showDemoToast(
                              context,
                              'Passport is an Una Plus feature',
                            ),
                          ),
                          _SliderTile(
                            title: 'Maximum distance',
                            value: '${session.maxDistance.round()} km',
                            child: UnaSlider(
                              value: session.maxDistance,
                              min: 2,
                              max: 160,
                              onChanged: (v) =>
                                  set(() => session.maxDistance = v),
                            ),
                          ),
                          _SliderTile(
                            title: 'Age range',
                            value:
                                '${session.ageRange.first.round()}–${session.ageRange.last.round()}',
                            child: UnaRangeSlider(
                              values: session.ageRange,
                              min: 18,
                              max: 70,
                              onChanged: (v) => set(() => session.ageRange = v),
                            ),
                          ),
                          Padding(
                            padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: [
                                Text(
                                  'Show me',
                                  style: text.p.copyWith(
                                    color: theme.colorScheme.foreground,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                UnaSegmentedControl<ShowMe>(
                                  expands: true,
                                  value: session.showMe,
                                  onChanged: (v) =>
                                      set(() => session.showMe = v),
                                  segments: const [
                                    UnaSegment(
                                      value: ShowMe.women,
                                      label: Text('Women'),
                                    ),
                                    UnaSegment(
                                      value: ShowMe.men,
                                      label: Text('Men'),
                                    ),
                                    UnaSegment(
                                      value: ShowMe.everyone,
                                      label: Text('Everyone'),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          UnaSwitchListTile(
                            title: const Text('Global'),
                            subtitle: const Text(
                              'Meet people near and far when you run out nearby',
                            ),
                            value: session.global,
                            onChanged: (v) => set(() => session.global = v),
                          ),
                        ],
                      ),
                      SizedBox(height: gap),
                      UnaListSection(
                        header: const Text('Privacy'),
                        children: [
                          UnaSwitchListTile(
                            title: const Text('Show my age'),
                            value: session.showAge,
                            onChanged: (v) => set(() => session.showAge = v),
                          ),
                          UnaSwitchListTile(
                            title: const Text('Incognito'),
                            subtitle: const Text(
                              'Only people you like can see you',
                            ),
                            value: session.incognito,
                            onChanged: (v) => set(() => session.incognito = v),
                          ),
                        ],
                      ),
                      SizedBox(height: gap),
                      UnaListSection(
                        header: const Text('Notifications'),
                        children: [
                          for (final entry in session.notifications.entries)
                            UnaSwitchListTile(
                              title: Text(entry.key),
                              value: entry.value,
                              onChanged: (v) => set(
                                () => session.notifications[entry.key] = v,
                              ),
                            ),
                        ],
                      ),
                      SizedBox(height: gap),
                      const _Appearance(),
                      SizedBox(height: gap),
                      UnaListSection(
                        header: const Text('Safety'),
                        children: [
                          UnaListTile(
                            leading: const PhosphorIcon(
                              PhosphorIconsRegular.prohibit,
                            ),
                            title: const Text('Blocked'),
                            value: Text('${session.blocked.length}'),
                            showChevron: true,
                            onTap: () => _blocked(context),
                          ),
                          UnaListTile(
                            leading: const PhosphorIcon(
                              PhosphorIconsRegular.sealCheck,
                            ),
                            title: const Text('Photo verification'),
                            value: const Text('Verified'),
                          ),
                          UnaListTile(
                            leading: const PhosphorIcon(
                              PhosphorIconsRegular.shieldCheck,
                            ),
                            title: const Text('Safety centre'),
                            showChevron: true,
                            onTap: () => showDemoToast(
                              context,
                              'Safety centre',
                              description: 'Meet in public, tell a friend, trust your gut.',
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: gap),
                      UnaListSection(
                        children: [
                          UnaListTile(
                            leading: const PhosphorIcon(
                              PhosphorIconsRegular.signOut,
                            ),
                            title: const Text('Log out'),
                            onTap: () => showDemoToast(
                              context,
                              'You stay logged in',
                              description: 'There is nowhere to log out to. Stay a while!',
                            ),
                          ),
                          UnaListTile(
                            leading: const PhosphorIcon(
                              PhosphorIconsRegular.trash,
                            ),
                            title: const Text('Delete account'),
                            destructive: true,
                            onTap: () => showDemoToast(
                              context,
                              'Not today',
                              description: 'A demo account cannot be deleted.',
                            ),
                          ),
                        ],
                      ),
                      SizedBox(height: gap),
                      Center(
                        child: Text(
                          'Una Dating 1.0 · A demo of the Una kit Flutter package',
                          style: text.caption,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  void _blocked(BuildContext context) {
    showFlow<void>(
      context,
      title: 'Blocked',
      builder: (context) {
        final session = context.dating;
        if (session.blocked.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Text(
              'You have not blocked anyone.',
              style: UnaTheme.of(context).textTheme.muted,
            ),
          );
        }
        return UnaListSection(
          children: [
            for (final p in session.blocked)
              UnaListTile(
                leading: PersonAvatar(p, size: 36),
                title: Text(p.name),
                trailing: UnaButton.outline(
                  size: UnaButtonSize.sm,
                  onPressed: () => context.datingNow.unblock(p),
                  child: const Text('Unblock'),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _SliderTile extends StatelessWidget {
  const _SliderTile({
    required this.title,
    required this.value,
    required this.child,
  });

  final String title;
  final String value;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 10),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: theme.textTheme.p.copyWith(
                    color: theme.colorScheme.foreground,
                  ),
                ),
              ),
              Text(
                value,
                style: theme.textTheme.p.copyWith(
                  color: theme.colorScheme.tint,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ],
          ),
          const SizedBox(height: 6),
          child,
        ],
      ),
    );
  }
}

/// Light or dark, and Liquid Glass on, off or as the platform decides.
class _Appearance extends StatelessWidget {
  const _Appearance();

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return SignalBuilder(
      builder: (context, _) {
        final mode = themeModeProvider.of(context);
        final glass = liquidGlassProvider.of(context);
        final scale = textScaleProvider.of(context);
        final modeValue = mode.value;
        final glassValue = glass.value;
        final scaleValue = scale.value;
        Widget row(String title, Widget control) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(
                title,
                style: theme.textTheme.p.copyWith(
                  color: theme.colorScheme.foreground,
                ),
              ),
              const SizedBox(height: 10),
              control,
            ],
          ),
        );
        return UnaListSection(
          header: const Text('Appearance'),
          children: [
            row(
              'Theme',
              UnaSegmentedControl<UnaThemeMode>(
                expands: true,
                value: modeValue,
                onChanged: (v) => mode.value = v,
                segments: const [
                  UnaSegment(value: UnaThemeMode.light, label: Text('Light')),
                  UnaSegment(value: UnaThemeMode.dark, label: Text('Dark')),
                  UnaSegment(value: UnaThemeMode.system, label: Text('System')),
                ],
              ),
            ),
            row(
              'Liquid Glass',
              UnaSegmentedControl<LiquidGlassMode>(
                expands: true,
                value: glassValue,
                onChanged: (v) => glass.value = v,
                segments: const [
                  UnaSegment(value: LiquidGlassMode.auto, label: Text('Auto')),
                  UnaSegment(value: LiquidGlassMode.always, label: Text('On')),
                  UnaSegment(value: LiquidGlassMode.never, label: Text('Off')),
                ],
              ),
            ),
            _SliderTile(
              title: 'Text size',
              value: '${(scaleValue * 100).round()} %',
              child: UnaSlider(
                value: scaleValue,
                min: .85,
                max: 1.3,
                divisions: 9,
                onChanged: (v) => scale.value = v,
              ),
            ),
          ],
        );
      },
    );
  }
}
