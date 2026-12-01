import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/una.dart' show UnaBottomNavigationBar, UnaTheme;
import 'package:una_dating/data.dart';
import 'package:una_dating/navigation.dart';
import 'package:una_dating/screens/chat_screen.dart';
import 'package:una_dating/screens/discover_screen.dart';
import 'package:una_dating/screens/edit_profile_screen.dart';
import 'package:una_dating/screens/likes_screen.dart';
import 'package:una_dating/session.dart';
import 'package:una_dating/widgets/profile_card.dart';

import 'support.dart';

void main() {
  setUpAll(setUpFonts);

  group('the session', () {
    test('a right swipe on someone who likes you matches', () {
      final session = DatingSession();
      expect(session.swipe(deckProfiles[0], Swipe.like), isNull);
      final match = session.swipe(deckProfiles[1], Swipe.like);
      expect(match?.profile.id, 'maya');
      expect(session.newMatches.first.profile.id, 'maya');
      session.dispose();
    });

    test('a rewind puts the card back and takes the match away', () {
      final session = DatingSession();
      session.swipe(deckProfiles[0], Swipe.pass);
      session.swipe(deckProfiles[1], Swipe.superLike);
      expect(session.superLikes, 4);
      expect(session.matchWith('maya'), isNotNull);
      session.rewind();
      expect(session.deck.first.id, 'maya');
      expect(session.superLikes, 5);
      expect(session.matchWith('maya'), isNull);
      session.dispose();
    });

    test('profile strength rises with photos, prompts and interests', () {
      final session = DatingSession();
      final (before, tips) = session.profileStrength;
      expect(tips, isNotEmpty);
      session
        ..addPhoto()
        ..setPrompt(2, const Prompt('Typical Sunday', 'Markets and naps.'));
      final (after, _) = session.profileStrength;
      expect(after, greaterThan(before));
      session.dispose();
    });
  });

  group('the app', () {
    testWidgets('the like button likes, and Maya’s like back is a match', (
      tester,
    ) async {
      await pumpApp(tester, size: phoneSize);
      final session = sessionOf(tester);
      await tester.tap(find.bySemanticsLabel('Like'));
      await settle(tester);
      expect(session.deck.first.id, 'maya');
      await tester.tap(find.bySemanticsLabel('Like'));
      await settle(tester, frames: 30);
      expect(find.text('Match!'), findsOneWidget);
      await tester.tap(find.text('Keep swiping'));
      await settle(tester, frames: 20);
      expect(find.text('Match!'), findsNothing);
      expect(session.newMatches.first.profile.id, 'maya');
    });

    testWidgets('a card dragged far enough to the left is a pass', (
      tester,
    ) async {
      await pumpApp(tester, size: phoneSize);
      final session = sessionOf(tester);
      final card = find.byType(ProfileCard).last;
      await tester.drag(card, const Offset(-300, 0));
      await settle(tester);
      expect(session.deck.first.id, 'maya');
      expect(session.lastSwipe, Swipe.pass);
    });

    testWidgets('the deck loads the next cards before they come up', (
      tester,
    ) async {
      Future<bool> cached(String asset) async =>
          PaintingBinding.instance.imageCache.containsKey(
            await AssetImage(asset).obtainKey(ImageConfiguration.empty),
          );
      Future<void> expectAhead(List<Profile> deck) async {
        for (final photo in deck.first.photos) {
          expect(await cached(photo), isTrue, reason: photo);
        }
        for (final profile in deck.skip(1).take(3)) {
          expect(
            await cached(profile.photos.first),
            isTrue,
            reason: profile.id,
          );
        }
      }

      await pumpApp(tester, size: phoneSize);
      final session = sessionOf(tester);
      await tester.runAsync(() => expectAhead(session.deck));
      await tester.tap(find.bySemanticsLabel('Pass'));
      await settle(tester);
      expect(session.deck.first.id, 'maya');
      await tester.tap(find.bySemanticsLabel('Pass'));
      await settle(tester);
      await tester.runAsync(() => expectAhead(session.deck));
    });

    testWidgets('on a phone the card is the screen, the buttons over it', (
      tester,
    ) async {
      await pumpApp(tester, size: phoneSize);
      final card = find.byType(ProfileCard).last;
      expect(tester.getRect(card), Offset.zero & phoneSize);
      // The buttons sit above the bottom bar, the name below the top bar
      // and above the buttons.
      final insets = MediaQuery.paddingOf(
        tester.element(find.byType(DiscoverScreen)),
      );
      final like = tester.getRect(find.bySemanticsLabel('Like'));
      expect(like.bottom, lessThanOrEqualTo(phoneSize.height - insets.bottom));
      final name = tester.getRect(find.textContaining('Sofia').last);
      expect(name.top, greaterThan(insets.top));
      expect(name.bottom, lessThan(like.top));
    });

    testWidgets('on a phone what lies on the photograph is dark glass, in '
        'light mode too, and the bar is light again on another page', (
      tester,
    ) async {
      await pumpApp(tester, size: phoneSize);
      Brightness brightnessOf(Finder finder) =>
          UnaTheme.of(tester.element(finder.first)).brightness;
      final bar = find.byType(UnaBottomNavigationBar);
      expect(brightnessOf(bar), Brightness.dark);
      expect(brightnessOf(find.bySemanticsLabel('Like')), Brightness.dark);
      expect(
        brightnessOf(find.bySemanticsLabel('Open profile')),
        Brightness.dark,
      );
      final element = tester.element(bar);

      await goTo(tester, Destination.likes);
      expect(brightnessOf(bar), Brightness.light);
      // The same bar, so its lens slides rather than starting over.
      expect(identical(tester.element(bar), element), isTrue);

      await goTo(tester, Destination.discover);
      expect(brightnessOf(bar), Brightness.dark);
    });

    testWidgets('a super like rises off the top, frame by frame', (
      tester,
    ) async {
      await pumpApp(tester, size: phoneSize);
      await tester.tap(find.bySemanticsLabel(RegExp('^Super like')));
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 100));
      // The card on its way out is painted over the rest.
      final leaving = find.byType(ProfileCard).last;
      final early = tester.getRect(leaving).top;
      await tester.pump(const Duration(milliseconds: 150));
      final later = tester.getRect(leaving).top;
      expect(early, lessThan(0));
      expect(later, lessThan(early - 50));
      await settle(tester, frames: 30);
    });

    testWidgets('a button sends the card off at half a fling\'s pace', (
      tester,
    ) async {
      await pumpApp(tester, size: phoneSize);
      await tester.tap(find.bySemanticsLabel('Pass'));
      // Still on its way out after the time a flung card took to go.
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 600));
      expect(find.textContaining('Sofia'), findsWidgets);
      await settle(tester, frames: 20);
    });

    testWidgets('on a tablet the card is framed', (tester) async {
      await pumpApp(tester, size: tabletSize);
      final card = tester.getRect(find.byType(ProfileCard).last);
      expect(card.width, lessThan(tabletSize.width));
      expect(card.top, greaterThan(0));
    });

    testWidgets('a short drag springs back', (tester) async {
      await pumpApp(tester, size: phoneSize);
      final session = sessionOf(tester);
      await tester.drag(find.byType(ProfileCard).last, const Offset(40, 0));
      await settle(tester, frames: 20);
      expect(session.deck.first.id, 'sofia');
    });

    testWidgets('rewind brings the last card back', (tester) async {
      await pumpApp(tester, size: phoneSize);
      final session = sessionOf(tester);
      await tester.tap(find.bySemanticsLabel('Pass'));
      await settle(tester);
      expect(session.deck.first.id, 'maya');
      await tester.tap(find.bySemanticsLabel('Rewind'));
      await settle(tester, frames: 20);
      expect(session.deck.first.id, 'sofia');
    });

    testWidgets('the arrow keys swipe on a desktop', (tester) async {
      await pumpApp(tester);
      final session = sessionOf(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await settle(tester);
      expect(session.lastSwipe, Swipe.pass);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp);
      await settle(tester, frames: 30);
      expect(session.lastSwipe, Swipe.superLike);
      expect(find.text('Match!'), findsOneWidget);
    });

    testWidgets('a message is sent, read and answered', (tester) async {
      await pumpApp(tester, size: phoneSize);
      final session = sessionOf(tester);
      final match = session.matchWith('hana')!;
      openChat(appContext(tester), match);
      await settle(tester, frames: 20);
      await tester.tap(find.text(icebreakers.first));
      await settle(tester);
      expect(match.messages.single.text, icebreakers.first);
      await tester.pump(const Duration(milliseconds: 1300));
      await settle(tester, frames: 10);
      expect(match.messages.single.read, isTrue);
      expect(find.text('Read'), findsOneWidget);
      await tester.pump(const Duration(milliseconds: 2300));
      await settle(tester, frames: 10);
      expect(match.messages.length, 2);
      expect(match.messages.last.fromMe, isFalse);
    });

    testWidgets('typing a message and sending it', (tester) async {
      await pumpApp(tester, size: phoneSize);
      final session = sessionOf(tester);
      final match = session.matchWith('nadia')!;
      openChat(appContext(tester), match);
      await settle(tester, frames: 20);
      final before = match.messages.length;
      await tester.enterText(find.byType(EditableText), 'Graça it is!');
      await tester.testTextInput.receiveAction(TextInputAction.send);
      await settle(tester);
      expect(match.messages.length, before + 1);
      expect(match.messages.last.text, 'Graça it is!');
      await tester.pump(const Duration(seconds: 4));
      await settle(tester);
    });

    testWidgets('Gold shows who likes you', (tester) async {
      await pumpApp(tester, size: phoneSize);
      final session = sessionOf(tester);
      await goTo(tester, Destination.likes);
      expect(find.text('Maya, 29'), findsNothing);
      showUpgrade(appContext(tester));
      await settle(tester, frames: 20);
      await tester.tap(find.text('Get Una Gold'));
      await settle(tester, frames: 20);
      expect(session.gold, isTrue);
      expect(find.text('Maya, 29'), findsOneWidget);
    });

    testWidgets('editing the profile: interests and photos', (tester) async {
      await pumpApp(tester, size: phoneSize);
      final session = sessionOf(tester);
      await push(tester, (context) => const EditProfileScreen());
      session.setInterests({'Coffee', 'Hiking'});
      await settle(tester);
      expect(find.text('2 of 5'), findsOneWidget);
      final photos = session.myPhotos.length;
      await tester.tap(find.bySemanticsLabel('Remove photo').first);
      await settle(tester);
      expect(session.myPhotos.length, photos - 1);
      final first = session.myPhotos.first;
      session.reorderPhotos(0, 2);
      await settle(tester);
      expect(session.myPhotos[2], first);
    });

    testWidgets('blocking someone takes them off the deck', (tester) async {
      await pumpApp(tester, size: phoneSize);
      final session = sessionOf(tester);
      session.block(deckProfiles.first);
      await settle(tester);
      expect(session.deck.first.id, 'maya');
      expect(session.blocked.single.id, 'sofia');
    });
  });
}
