import 'package:flutter/widgets.dart';
import 'package:flutter_solidart/flutter_solidart.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:una/una.dart';
import 'package:una_dating/app_state.dart';
import 'package:una_dating/brand.dart';

/// Every text role in Bricolage Grotesque: a grotesque with a wink in it —
/// friendly at a name on a card, still plain enough for a long chat. One
/// object for the whole run; the method is a static tear-off, so the theme
/// compares equal however often it is built.
final appTextTheme = UnaTextTheme.fromGoogleFont(
  GoogleFonts.bricolageGrotesque,
);

final _lightScheme = UnaColorScheme.fromSeed(brandSeed, neutral: brandNeutral);
final _darkScheme = UnaColorScheme.fromSeed(
  brandSeed,
  neutral: brandNeutral,
  brightness: Brightness.dark,
);

/// The package's default look (Fluid: soft glass, large radii, lively
/// motion) on the brand colours, built once per setting: an unequal theme
/// per build would be a theme change on every rebuild.
UnaThemeData themeFor(Brightness brightness, LiquidGlassMode mode) =>
    _themes[(brightness, mode)] ??= UnaThemeData(
      colorScheme: brightness == Brightness.dark ? _darkScheme : _lightScheme,
      textTheme: appTextTheme,
      liquidGlass: mode == LiquidGlassMode.auto
          ? null
          : LiquidGlassTheme(mode: mode),
    );

final _themes = <(Brightness, LiquidGlassMode), UnaThemeData>{};

/// [child] in the app's dark theme while [onPhoto]: dark Liquid Glass on
/// iOS and macOS (dark frosted glass elsewhere) with light ink, for the
/// controls that lie on a photograph — the deck's buttons, the card's,
/// and the bottom bar while Discover's card is under it. Off a photograph
/// [child] keeps the app's theme, light in light mode.
///
/// The [UnaTheme] is there either way, so a control that goes from one to
/// the other keeps its state (the tab bar its lens).
class OnPhoto extends StatelessWidget {
  const OnPhoto({required this.child, this.onPhoto = true, super.key});

  final Widget child;
  final bool onPhoto;

  @override
  Widget build(BuildContext context) {
    final theme = UnaTheme.of(context);
    return SignalBuilder(
      builder: (context, _) {
        // Read every build: the builder has to depend on a signal.
        final glass = liquidGlassProvider.of(context).value;
        return UnaTheme(
          data: onPhoto && theme.brightness != Brightness.dark
              ? themeFor(Brightness.dark, glass)
              : theme,
          child: child,
        );
      },
    );
  }
}
