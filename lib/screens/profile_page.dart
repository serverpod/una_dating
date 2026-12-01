import 'package:flutter/widgets.dart';
import 'package:una/una.dart';
import 'package:una_dating/brand.dart';
import 'package:una_dating/data.dart';
import 'package:una_dating/navigation.dart';
import 'package:una_dating/session.dart';
import 'package:una_dating/widgets/deck_actions.dart';
import 'package:una_dating/widgets/pieces.dart';
import 'package:una_dating/widgets/profile_view.dart';

/// Opens [profile] in full as a page. From the deck, [onDecision] puts a
/// pass, super like and like under it.
void openProfile(
  BuildContext context,
  Profile profile, {
  ValueChanged<Swipe>? onDecision,
}) {
  // From the deck they are there already; from a conversation or Likes
  // they load while the page slides in.
  precachePhotos(context, profile.photos);
  context.pushPage<void>(
    (context) => ProfilePage(profile: profile, onDecision: onDecision),
  );
}

/// A whole profile as a page, with the deck's decisions floating at the
/// bottom when it was opened from a card.
class ProfilePage extends StatelessWidget {
  const ProfilePage({required this.profile, this.onDecision, super.key});

  final Profile profile;
  final ValueChanged<Swipe>? onDecision;

  @override
  Widget build(BuildContext context) {
    void decide(Swipe swipe) {
      Navigator.of(context).pop();
      onDecision!(swipe);
    }

    return UnaScaffold(
      appBar: UnaAppBar(title: Text(profile.name)),
      body: Builder(
        builder: (context) {
          final bottom = MediaQuery.paddingOf(context).bottom;
          final background = UnaTheme.of(context).colorScheme.background;
          return Stack(
            children: [
              Positioned.fill(
                child: Center(
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 560),
                    child: ProfileView(
                      profile: profile,
                      bottomInset: onDecision == null ? bottom : 110 + bottom,
                    ),
                  ),
                ),
              ),
              if (onDecision != null)
                // A fade of the page under the buttons, so they float
                // over the profile without fighting its text.
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 0,
                  height: 150 + bottom,
                  child: IgnorePointer(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topCenter,
                          end: Alignment.bottomCenter,
                          colors: [
                            background.withValues(alpha: 0),
                            background.withValues(alpha: .92),
                            background,
                          ],
                          stops: const [0, .5, 1],
                        ),
                      ),
                    ),
                  ),
                ),
              if (onDecision != null)
                Positioned(
                  left: 0,
                  right: 0,
                  bottom: 20 + bottom,
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      DeckButton(
                        icon: PhosphorIconsBold.x,
                        color: passColor,
                        size: 64,
                        iconSize: 30,
                        semanticLabel: 'Pass',
                        onPressed: () => decide(Swipe.pass),
                      ),
                      const SizedBox(width: 18),
                      DeckButton(
                        icon: PhosphorIconsFill.star,
                        color: superColor,
                        size: 52,
                        semanticLabel: 'Super like',
                        onPressed: context.dating.superLikes > 0
                            ? () => decide(Swipe.superLike)
                            : null,
                      ),
                      const SizedBox(width: 18),
                      DeckButton(
                        icon: PhosphorIconsFill.heart,
                        color: likeColor,
                        size: 64,
                        iconSize: 30,
                        semanticLabel: 'Like',
                        onPressed: () => decide(Swipe.like),
                      ),
                    ],
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}
