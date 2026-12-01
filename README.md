# Una Dating

A fictional dating app — a deck of profiles to swipe, matches with a moment
to remember, conversations, who likes you and your own profile — built
entirely from the widgets of [una](https://github.com/serverpod/una), a
Flutter UI package.

**Try it:** <https://dating.unakit.dev/>

<p>
  <img src="docs/desktop.png" alt="Una Dating on a desktop: your matches down the side, Sofia's card in the middle with the pass, super like and like buttons under it, and her whole profile beside it" width="72%">
  <img src="docs/phone.jpg" alt="Una Dating on a phone: Sofia's card full bleed, with the five round buttons and the floating bottom bar" width="24%">
</p>

It is one of the example apps that show what una looks like in a real
product. Everything adapts: a phone gets the deck as its hero, a floating
bottom bar and pages and sheets for the rest; a desktop gets a panel of
your matches and messages, the deck in the middle and the top card's whole
profile beside it. On an iPhone, iPad or Mac the bars, sheets and menus are
Liquid Glass; Settings turns it off to show what every other platform
gets, and switches between light and dark.

## What is in it

- **Discover** — cards to swipe: right to like, left to pass, up to super
  like. A card follows the finger (or the mouse) and tilts, a LIKE, NOPE or
  SUPER LIKE stamp fades in, and on release it flies off on a spring that
  keeps the fling's speed — or springs back. The buttons light up as you
  drag their way; rewind brings the last card back from where it went; a
  boost puts a glow round the deck. Tap the sides of a photo to step
  through them, each with something else about the person. The arrow keys
  swipe on a desktop.
- **A profile** — photographs, what they are looking for, about, basics,
  interests (the ones you share highlighted), prompts, their song and top
  artists, more photos, and share, block and report.
- **It's a match** — both portraits swinging in, a heart popping between
  them, confetti, and a message to send straight away.
- **Messages** — new matches in a row, then conversations with whose turn
  it is. A conversation has typing, read receipts, stickers, photos, and
  openers for a new match; your match answers.
- **Likes** — who already likes you, blurred until Una Gold (a demo: no
  payment is ever taken) and today's top picks.
- **Your profile** — its strength and what would raise it, your card as
  others see it, and editing: hold and drag photos to reorder them, prompts,
  interests and basics.
- **Settings** — distance and age range, who to show, privacy,
  notifications, appearance, the people you blocked.

Everything works in memory: matches, messages and your profile change as
you use it, and nothing leaves the app. `?tab=likes` (or `messages`,
`profile`) opens on a page.

## The look

The package's default style (Fluid) on its own colours:
`UnaColorScheme.fromSeed` with a hot rose (`#E6336F`) and warm greys with a
blush in them, a rose-to-magenta gradient for the brand, and the three
colours a swipe speaks in: green for a like, rose for a pass and blue for a
super like. Text is Bricolage Grotesque. The logo is drawn in code
(`lib/widgets/logo.dart`) and the web icons are rendered from it
(`UPDATE_APP_ICONS=1 flutter test test/app_icons_test.dart`).

Every person in the app is fictional. The photographs are from
[Unsplash](https://unsplash.com), credited in
[`assets/images/README.md`](assets/images/README.md).

## Running it

```bash
flutter pub get
flutter run -d chrome
```

una comes from git on purpose. `pubspec.yaml` follows its `main` branch,
since this app is a test bed for changes to una that are not released yet,
and `pubspec.lock` pins the commit. To work against a local checkout of una,
add a `pubspec_overrides.yaml` (it is gitignored):

```yaml
dependency_overrides:
  una:
    path: ../una
```

`flutter analyze`, `flutter test` and
`dart format --output=none --set-exit-if-changed lib test` are what CI runs.

## Licence

MIT; see [LICENSE](LICENSE). The photographs are under the
[Unsplash License](https://unsplash.com/license).
