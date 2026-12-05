# Working notes for `una_dating`

**Una Dating** is a fictional dating app built entirely from
[`una`](https://github.com/serverpod/una) widgets: one of the example apps
that show the package in a real product. It deploys to
<https://dating.unakit.dev/> on every push to `main`.

Una Social, Una Cowork, Una Banking and Una Scaffolding are sibling apps
set up the same way. `una`'s own `CLAUDE.md` is the reference for the
package: theme architecture, motion, glass, overlays, Flutter gotchas, test
habits.

## Depending on una

- `pubspec.yaml` takes `una` from git (`main`); `pubspec.lock` pins the
  commit. Move it with `flutter pub upgrade una` and commit the lock.
- A **gitignored** `pubspec_overrides.yaml` points it at a local checkout.
  With it in place the lock records a path: never commit that lock.
- Only the public barrel (`package:una/una.dart`); no Material.

## The app

- `theme.dart`: `themeFor` builds the themes once per (brightness, Liquid
  Glass) pair: the default style on `UnaColorScheme.fromSeed(brandSeed,
  neutral: brandNeutral)`, text (`appTextTheme`) in Bricolage Grotesque
  through a static `GoogleFonts` tear-off. `OnPhoto` puts the dark theme
  under the controls that lie on a photograph.
- `main.dart`: `App` and its providers (it re-exports `app_state.dart` and
  `theme.dart`); it fetches the font before the first frame. Light is the
  default theme mode. On the web it disables the browser's own context
  menu.
- `brand.dart`: the colours that are the brand's own rather than a role in
  the scheme — the gradient, and like (green), pass (rose), super like
  (blue), rewind and Gold (gold), boost (violet).
- `data.dart`: every profile (`deckProfiles` in deck order; Nadia, Mateo and
  Hana are matches from the start), you (`MyProfile`), the interests and
  prompts to choose from, openers and stickers. A profile's photos are
  `assets/images/<id>_<n>.webp` and its portrait `avatar_<id>.webp`, unless
  `photoList`/`avatarAsset` say otherwise (your own card does).
- `session.dart`: `DatingSession`, a `ChangeNotifier` with the deck and its
  history (for rewind), matches and messages (a reply is typed and sent on
  `Timer`s that `dispose` cancels), likes, Gold, your profile and settings.
  `SessionScope` (an `InheritedNotifier`, put in by `App`'s builder) is what
  `context.dating` reads; `context.datingNow` is for callbacks.
- `shell.dart`: below 1024 a `UnaNavigationScaffold` with the bottom bar and an
  app bar per destination; from 1024 a panel (you, matches, messages, Gold)
  beside the middle, which shows the deck, Likes, your profile or — when
  `openThreadProvider` names one — a conversation with the match's profile
  beside it from 1280. `openChat` picks the right one.
- `widgets/swipe_deck.dart` is the hero. The top card is driven by two
  `SpringController`s; a released card becomes a `_Leaving` with its own
  pair, flying off on a spring that starts from the fling's velocity, so a
  new top card can be grabbed while the last one is still in the air. The
  cards beneath grow into place with the top card's progress. The
  `DeckController` swipes from outside (buttons, keys, the profile page),
  brings a rewound card back from where it went, and publishes the drag so
  `DeckActions` fill with their colour. Moving the controllers in
  `didUpdateWidget` would notify those buttons during a build: the deck is
  quiet there and reports after the frame.
- **On a phone (`FormFactor.mobile`) the card is the screen.** The deck
  is `fullBleed`: the photo runs under both bars, square-cornered at rest
  and rounding as it is dragged away; the card beneath waits a little
  smaller in the middle. `DeckActions` float over it above the bottom bar,
  and `overlayPadding` (the bars' insets from the body's `MediaQuery`, plus
  the buttons) keeps the segments, text, stamps and the card's scrim clear
  of the chrome. A tablet and a desktop keep the framed card with the
  buttons under it.
- `widgets/profile_card.dart` is a card: photo segments, a tap on either
  side steps through the photos, and each photo shows something else (who,
  bio, interests, a prompt). `widgets/profile_view.dart` is the whole
  profile, a page on a phone and a panel on a desktop.
- `widgets/match_overlay.dart`: the match moment, pushed as a translucent
  route on the root navigator; the confetti is a painter on one controller.

## Rules the screens follow

- Copy theme text styles, never a bare `TextStyle(fontWeight:)` for a
  whole text.
- **Read the bars' insets inside the `UnaScaffold`.** A page's
  `UnaScaffold` lays its app bar over the body and reports it in the body's
  `MediaQuery`; read above it, the padding is zero and the content starts
  under the bar. A page that builds its own `UnaScaffold` reads it in a
  `Builder` in `body`.
- Nothing is a dead end: a control with nowhere to go answers with a toast
  (`showDemoToast`). Nothing is ever charged: Gold is a switch.
- **The keyboard is una's job; a screen only has to scroll** (una's
  keyboard guide). A phone's conversation (`ChatPage`) has `ChatMessages`
  as its scaffold's body and `ChatComposer` as its `footer`, which rides
  the keyboard; the `UnaChatList` has a padding of its own, which
  replaces its insets for the bars laid over a scaffold's body, so
  `underBars` adds their heights to it. The match moment is a route with no scaffold: what it says is
  in a `KeyboardAvoider`, over a picture that stays put. Nothing reads
  `MediaQuery.viewInsets`.
- **Photographs are `UnaRevealImage`s**, and what comes next is precached
  (`precachePhotos`) so a swipe never lands on a placeholder: the deck,
  whenever another card comes to the top, loads every photo of the top
  card and the first photo of the three after it; `openProfile` and
  `openChat` load the profile's photos; the shell loads every portrait,
  which is what the match moment shows. A card's placeholder is its own
  dark colour (`placeholder: SizedBox.expand()`), and the match moment's
  portraits are a `ClipOval` between a shadow and a foreground ring, as
  the decoration image they replace painted them.

## Tests

- `test/screens_test.dart` builds every destination, the pages, the flows,
  the match moment and the empty deck at a phone's, a tablet's and a
  desktop's size, light and dark; an overflow fails it. The test font is
  wider than the real one.
- `test/interactions_test.dart`: the session's rules, and in the app the
  like button and a match, a drag that passes and one that springs back,
  rewind, the arrow keys, a conversation that is read and answered, Gold,
  editing the profile and blocking.
- `test/keyboard_test.dart` gives a phone (390 × 844) a keyboard and
  types in every text field there is: a conversation's composer, Edit
  profile, a prompt's answer, a report's note and the match moment's
  first message. Each field has to end above the keys with nothing
  overflowing (`expectFieldsClearTheKeyboard`, from una's keyboard
  guide). A new screen with a text field gets a test there.
- `test/app_icons_test.dart` paints the logo mark; with
  `UPDATE_APP_ICONS=1` it writes the web icons.
- `test/support.dart`: the window sizes, `pumpApp` and `settle`.
- `pumpAndSettle` never returns here (springs, typing, confetti); pump
  fixed frames with `settle`.

## Screenshots

`docs/desktop.png` is headless Chrome at 1440 × 900 on a local build
(`--headless --screenshot --virtual-time-budget=60000
--run-all-compositor-stages-before-draw`; `--headless=new` captures a blank
page). Headless Chrome will not lay out narrower than about 500, so
`docs/phone.jpg` is the phone layout at 500 × 1000, scaled down.
