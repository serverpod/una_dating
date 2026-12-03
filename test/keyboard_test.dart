import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:una/una.dart';
import 'package:una_dating/data.dart';
import 'package:una_dating/screens/chat_screen.dart';
import 'package:una_dating/screens/edit_profile_screen.dart';
import 'package:una_dating/session.dart';
import 'package:una_dating/widgets/match_overlay.dart';
import 'package:una_dating/widgets/safety.dart';

import 'support.dart';

/// A phone with its keyboard up: 390 x 844, as una's keyboard guide asks.
const keyboardPhone = Size(390, 844);

/// Types in every text field on the screen with the keyboard up, and
/// expects each one to end above it and the screen not to overflow.
///
/// Copied from una's keyboard guide
/// (`skills/una-overview/guides/keyboard.md`).
Future<void> expectFieldsClearTheKeyboard(
  WidgetTester tester, {
  double keyboard = 336,
}) async {
  final view = tester.view;
  final ratio = view.devicePixelRatio;
  final keyboardTop = view.physicalSize.height / ratio - keyboard;
  addTearDown(view.resetViewInsets);

  final fields = find.byType(EditableText);
  final count = fields.evaluate().length;
  expect(count, greaterThan(0), reason: 'no text field on this screen');
  for (var i = 0; i < count; i++) {
    final field = fields.at(i);
    await tester.ensureVisible(field);
    await tester.pump();
    await tester.showKeyboard(field);
    view.viewInsets = FakeViewPadding(bottom: keyboard * ratio);
    for (var frame = 0; frame < 12; frame++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
    expect(
      tester.takeException(),
      isNull,
      reason: 'the screen overflowed with field $i focused',
    );
    expect(
      tester.getRect(field).bottom,
      lessThanOrEqualTo(keyboardTop),
      reason: 'field $i is behind the keyboard',
    );
    view.resetViewInsets();
    await tester.pump();
  }
}

/// Every page, sheet and overlay with a text field, on a phone with the
/// keyboard up: each field ends above the keys and nothing overflows.
void main() {
  setUpAll(setUpFonts);

  Future<void> pumpPhone(WidgetTester tester) =>
      pumpApp(tester, size: keyboardPhone);

  Future<void> pumpChat(WidgetTester tester) async {
    await pumpPhone(tester);
    openChat(appContext(tester), sessionOf(tester).matchWith('nadia')!);
    await settle(tester, frames: 20);
    expect(find.byType(ChatComposer), findsOneWidget);
  }

  testWidgets('a conversation\'s composer clears the keyboard', (tester) async {
    await pumpChat(tester);
    await expectFieldsClearTheKeyboard(tester);
  });

  testWidgets('the newest message stands on the composer, keyboard or not', (
    tester,
  ) async {
    await pumpChat(tester);

    // The composer is the scaffold's footer, laid over the end of the
    // messages: the newest one has to end above it.
    double newest() => tester
        .widgetList(find.byType(UnaChatBubble))
        .map((bubble) => tester.getRect(find.byWidget(bubble)).bottom)
        .reduce((a, b) => a > b ? a : b);
    double composer() => tester.getRect(find.byType(ChatComposer)).top;
    expect(newest(), lessThanOrEqualTo(composer()));
    expect(tester.getRect(find.byType(ChatComposer)).bottom, 844);

    tester.view.viewInsets = const FakeViewPadding(bottom: 336);
    addTearDown(tester.view.resetViewInsets);
    await settle(tester);
    expect(tester.getRect(find.byType(ChatComposer)).bottom, 844 - 336);
    expect(newest(), lessThanOrEqualTo(composer()));
  });

  testWidgets('Edit profile clears the keyboard', (tester) async {
    await pumpPhone(tester);
    await push(tester, (context) => const EditProfileScreen());
    // About me, the job and the city.
    expect(find.byType(EditableText), findsNWidgets(3));
    await expectFieldsClearTheKeyboard(tester);
  });

  testWidgets('a prompt\'s answer clears the keyboard', (tester) async {
    await pumpPhone(tester);
    await push(tester, (context) => const EditProfileScreen());
    final prompt = find.text(sessionOf(tester).myPrompts.first.answer);
    // To the middle of the page: at its top it would be under the bar.
    await Scrollable.ensureVisible(tester.element(prompt), alignment: .5);
    await tester.pump();
    await tester.tap(prompt);
    await settle(tester, frames: 20);
    expect(find.byType(UnaSheet), findsOneWidget);
    await expectFieldsClearTheKeyboard(tester);
  });

  testWidgets('a report\'s note clears the keyboard', (tester) async {
    await pumpPhone(tester);
    showReport(appContext(tester), deckProfiles[2]);
    await settle(tester, frames: 20);
    expect(find.text('Send report'), findsOneWidget);
    await expectFieldsClearTheKeyboard(tester);
  });

  testWidgets('the match moment\'s first message clears the keyboard', (
    tester,
  ) async {
    await pumpPhone(tester);
    final match = Match(deckProfiles[1], matchedAt: DateTime.now());
    showMatch(appContext(tester), match);
    await settle(tester, frames: 30);
    expect(find.text('Match!'), findsOneWidget);
    await expectFieldsClearTheKeyboard(tester);
  });
}
