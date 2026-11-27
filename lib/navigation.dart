import 'package:disco/disco.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_solidart/flutter_solidart.dart';
import 'package:una/una.dart';

/// The places the shell can show. The order is the bottom bar's, so an
/// index is a value.
enum Destination {
  discover('Discover'),
  likes('Likes'),
  messages('Messages'),
  profile('Profile');

  const Destination(this.label);

  final String label;
}

/// The destination the shell shows: on the web `?tab=likes` (or any
/// destination's name) opens on it, so a link can point at a page.
final destinationProvider = Provider(
  (_) => Signal(
    Destination.values
            .where((d) => kIsWeb && d.name == Uri.base.queryParameters['tab'])
            .firstOrNull ??
        Destination.discover,
  ),
);

/// The conversation the desktop shows beside its panel, by the match's
/// profile id; null shows the deck. A phone pushes a conversation instead.
final openThreadProvider = Provider((_) => Signal<String?>(null));

/// The desktop panel's tab: matches (0) or messages (1).
final panelTabProvider = Provider((_) => Signal(0));

/// Whether the shell is the desktop one, which shows a conversation beside
/// its panel instead of pushing it.
bool isWideShell(BuildContext context) =>
    MediaQuery.sizeOf(context).width >= wideShellFrom;

/// The width from which the desktop shell is used.
const wideShellFrom = 1024.0;

extension DatingNavigation on BuildContext {
  /// Shows [destination] in the shell; on the desktop it also closes an open
  /// conversation, so the destination is what the middle shows.
  void goTo(Destination destination) {
    openThreadProvider.of(this).value = null;
    destinationProvider.of(this).value = destination;
  }

  /// Closes every page over the shell, then shows [destination].
  void leaveTo(Destination destination) {
    final signal = destinationProvider.of(this);
    final thread = openThreadProvider.of(this);
    Navigator.of(this).popUntil((route) => route.isFirst);
    thread.value = null;
    signal.value = destination;
  }

  /// Pushes a page over the shell's bars.
  Future<T?> pushPage<T>(WidgetBuilder builder) =>
      Navigator.of(this).push(UnaPageRoute<T>(builder: builder));
}
