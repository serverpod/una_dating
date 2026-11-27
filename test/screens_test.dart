import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/una.dart';
import 'package:una_dating/data.dart';
import 'package:una_dating/navigation.dart';
import 'package:una_dating/screens/chat_screen.dart';
import 'package:una_dating/screens/edit_profile_screen.dart';
import 'package:una_dating/screens/likes_screen.dart';
import 'package:una_dating/screens/profile_page.dart';
import 'package:una_dating/screens/settings_screen.dart';
import 'package:una_dating/session.dart';
import 'package:una_dating/widgets/match_overlay.dart';
import 'package:una_dating/widgets/safety.dart';

import 'support.dart';

/// Every destination, page, sheet and the match moment build at a phone's,
/// a tablet's and a desktop's size, light and dark, with nothing
/// overflowing: an overflow is reported as an error, which fails the test.
void main() {
  setUpAll(setUpFonts);

  for (final (name, size) in [
    ('phone', phoneSize),
    ('tablet', tabletSize),
    ('desktop', desktopSize),
  ]) {
    for (final brightness in Brightness.values) {
      group('$name, ${brightness.name}', () {
        testWidgets('picks the right form factor', (tester) async {
          await pumpApp(tester, size: size, brightness: brightness);
          expect(
            formFactorOf(tester),
            size == phoneSize ? FormFactor.mobile : FormFactor.desktop,
          );
        });

        for (final destination in Destination.values) {
          testWidgets('${destination.name} builds', (tester) async {
            await pumpApp(tester, size: size, brightness: brightness);
            await goTo(tester, destination);
          });
        }

        testWidgets('likes with Gold builds', (tester) async {
          await pumpApp(tester, size: size, brightness: brightness);
          sessionOf(tester).setGold(true);
          await goTo(tester, Destination.likes);
          expect(find.textContaining('Maya'), findsWidgets);
        });

        testWidgets('a conversation builds', (tester) async {
          await pumpApp(tester, size: size, brightness: brightness);
          openChat(appContext(tester), sessionOf(tester).matchWith('nadia')!);
          await settle(tester, frames: 20);
          expect(find.textContaining('Saffron'), findsWidgets);
        });

        testWidgets('a new match’s empty conversation builds', (tester) async {
          await pumpApp(tester, size: size, brightness: brightness);
          openChat(appContext(tester), sessionOf(tester).matchWith('hana')!);
          await settle(tester, frames: 20);
          expect(find.text(icebreakers.first), findsOneWidget);
        });

        testWidgets('a whole profile builds, with decisions', (tester) async {
          await pumpApp(tester, size: size, brightness: brightness);
          openProfile(
            appContext(tester),
            deckProfiles.first,
            onDecision: (_) {},
          );
          await settle(tester, frames: 20);
          expect(find.text('Looking for'), findsWidgets);
        });

        testWidgets('editing the profile builds', (tester) async {
          await pumpApp(tester, size: size, brightness: brightness);
          await push(tester, (context) => const EditProfileScreen());
          expect(find.text('Photos'), findsOneWidget);
        });

        testWidgets('settings build', (tester) async {
          await pumpApp(tester, size: size, brightness: brightness);
          await push(tester, (context) => const SettingsScreen());
          expect(find.text('Discovery'), findsOneWidget);
        });

        testWidgets('the plans build', (tester) async {
          await pumpApp(tester, size: size, brightness: brightness);
          showUpgrade(appContext(tester));
          await settle(tester, frames: 20);
          expect(find.text('Get Una Gold'), findsOneWidget);
        });

        testWidgets('the report flow builds', (tester) async {
          await pumpApp(tester, size: size, brightness: brightness);
          showReport(appContext(tester), deckProfiles[2]);
          await settle(tester, frames: 20);
          expect(find.text('Send report'), findsOneWidget);
        });

        testWidgets('the match moment builds', (tester) async {
          await pumpApp(tester, size: size, brightness: brightness);
          final match = Match(deckProfiles[1], matchedAt: DateTime.now());
          showMatch(appContext(tester), match);
          await settle(tester, frames: 30);
          expect(find.text('Match!'), findsOneWidget);
        });

        testWidgets('an empty deck builds', (tester) async {
          await pumpApp(tester, size: size, brightness: brightness);
          final session = sessionOf(tester);
          for (final p in session.deck) {
            session.swipe(p, Swipe.pass);
          }
          await settle(tester, frames: 20);
          expect(find.text('You’ve seen everyone nearby'), findsOneWidget);
        });
      });
    }
  }
}
