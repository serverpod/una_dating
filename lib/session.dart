import 'dart:async';

import 'package:disco/disco.dart';
import 'package:flutter/widgets.dart';
import 'package:una/una.dart';
import 'package:una_dating/data.dart';

/// Which way a card left the deck.
enum Swipe { pass, like, superLike }

/// A message in a conversation.
class Message {
  Message({
    required this.id,
    required this.fromMe,
    required this.sentAt,
    this.text,
    this.photo,
    this.sticker,
    this.read = false,
  });

  final int id;
  final bool fromMe;
  final DateTime sentAt;
  final String? text;
  final String? photo;
  final String? sticker;

  /// For a message of yours: whether they have read it.
  bool read;
}

/// Someone you matched with.
class Match {
  Match(this.profile, {required this.matchedAt, this.superLike = false});

  final Profile profile;
  final DateTime matchedAt;

  /// Whether one of you super liked the other.
  final bool superLike;

  final messages = <Message>[];

  /// Whether they have written since you last looked.
  bool unread = false;

  bool get isNew => messages.isEmpty;

  Message? get last => messages.lastOrNull;
}

/// Who the deck shows.
enum ShowMe { women, men, everyone }

/// Everything that happens in the app, in memory: the deck, matches and
/// conversations, your profile and your settings.
///
/// [SessionScope] puts it in the tree; a widget that reads `context.dating`
/// in its `build` rebuilds when it changes.
class DatingSession extends ChangeNotifier {
  DatingSession() {
    final now = DateTime.now();
    final n = Match(nadia, matchedAt: now.subtract(const Duration(days: 2)));
    _seed(n, [
      (
        false,
        'Hey! Your photo from the Alps is unreal. Was that sunrise?',
        1460,
      ),
      (true, 'Thank you! Sunrise, after a very cold night in a tent 😅', 1452),
      (false, 'Worth it though. I spent last week writing in Valletta.', 1440),
      (true, 'Jealous. Is Saffron a travel cat or a guard cat?', 95),
      (false, 'Guard cat. She has opinions about everyone.', 62),
      (
        false,
        'Coffee this week? I know a place with the best view in Graça ☕',
        12,
      ),
    ]);
    n.unread = true;
    final m = Match(
      mateo,
      matchedAt: now.subtract(const Duration(days: 4)),
      superLike: true,
    );
    _seed(m, [
      (false, 'You super liked a man who makes carbonara. Bold move.', 2900),
      (true, 'I take carbonara very seriously', 2880),
      (false, 'Then you have to come to the Saturday market with me', 2870),
      (true, 'Deal. I will bring the camera, you bring the guanciale 📸', 2860),
    ]);
    m.messages.last.read = true;
    final h = Match(hana, matchedAt: now.subtract(const Duration(hours: 3)));
    matches.addAll([n, m, h]);
  }

  void _seed(Match match, List<(bool, String, int)> lines) {
    final now = DateTime.now();
    for (final (mine, text, minutesAgo) in lines) {
      match.messages.add(
        Message(
          id: _nextId++,
          fromMe: mine,
          sentAt: now.subtract(Duration(minutes: minutesAgo)),
          text: text,
          read: true,
        ),
      );
    }
  }

  var _nextId = 1;
  final _timers = <Timer>[];

  // The deck.

  final _queue = <Profile>[...deckProfiles];
  final _history = <(Profile, Swipe)>[];

  /// The cards still to come, the top one first.
  List<Profile> get deck => List.unmodifiable(_queue);

  /// Whether there is a swipe to take back.
  bool get canRewind => _history.isNotEmpty;

  /// The profile a rewind would bring back.
  Profile? get lastSwiped => _history.lastOrNull?.$1;

  /// How the profile a rewind would bring back was swiped.
  Swipe? get lastSwipe => _history.lastOrNull?.$2;

  int superLikes = 5;
  int boosts = 1;
  bool boostActive = false;

  /// Una Gold: who likes you, unblurred. A demo: nothing is charged.
  bool gold = false;

  /// Takes [profile] off the deck with [swipe], and returns the match when
  /// it is one.
  Match? swipe(Profile profile, Swipe swipe) {
    if (!_queue.remove(profile)) return null;
    _history.add((profile, swipe));
    if (swipe == Swipe.superLike) superLikes = (superLikes - 1).clamp(0, 99);
    Match? match;
    if (swipe != Swipe.pass && profile.likesYou) {
      match = Match(
        profile,
        matchedAt: DateTime.now(),
        superLike: swipe == Swipe.superLike,
      );
      matches.insert(0, match);
    }
    notifyListeners();
    return match;
  }

  /// Puts the last swiped profile back on top of the deck, and undoes the
  /// match it made.
  Profile? rewind() {
    if (_history.isEmpty) return null;
    final (profile, swipe) = _history.removeLast();
    if (swipe == Swipe.superLike) superLikes++;
    matches.removeWhere((m) => m.profile.id == profile.id && m.isNew);
    _queue.insert(0, profile);
    notifyListeners();
    return profile;
  }

  /// Starts over with everyone you passed on, for a deck that ran out.
  void recycle() {
    final passed = [
      for (final (p, s) in _history)
        if (s == Swipe.pass) p,
    ];
    _history.clear();
    _queue.addAll(passed);
    notifyListeners();
  }

  void boost() {
    if (boosts == 0 || boostActive) return;
    boosts--;
    boostActive = true;
    notifyListeners();
    _timers.add(
      Timer(const Duration(seconds: 30), () {
        boostActive = false;
        notifyListeners();
      }),
    );
  }

  void setGold(bool value) {
    gold = value;
    notifyListeners();
  }

  // Matches and conversations.

  final matches = <Match>[];

  /// Who likes you and is still in the deck: the Likes page.
  List<Profile> get likesYou => [
    for (final p in _queue)
      if (p.likesYou) p,
  ];

  Match? matchWith(String id) =>
      matches.where((m) => m.profile.id == id).firstOrNull;

  /// New matches with no messages yet, newest first.
  List<Match> get newMatches => [
    for (final m in matches)
      if (m.isNew) m,
  ];

  /// Conversations, most recent first.
  List<Match> get conversations => [
    for (final m in matches)
      if (!m.isNew) m,
  ]..sort((a, b) => b.last!.sentAt.compareTo(a.last!.sentAt));

  int get unreadCount => matches.where((m) => m.unread).length;

  final _typing = <String>{};

  bool isTyping(Match match) => _typing.contains(match.profile.id);

  void markRead(Match match) {
    if (!match.unread) return;
    match.unread = false;
    notifyListeners();
  }

  /// Sends a message, which they read and answer a moment later.
  void send(Match match, {String? text, String? photo, String? sticker}) {
    match.messages.add(
      Message(
        id: _nextId++,
        fromMe: true,
        sentAt: DateTime.now(),
        text: text,
        photo: photo,
        sticker: sticker,
      ),
    );
    notifyListeners();
    _scheduleReply(match);
  }

  void _scheduleReply(Match match) {
    final id = match.profile.id;
    if (_typing.contains(id)) return;
    _timers.add(
      Timer(const Duration(milliseconds: 1200), () {
        for (final m in match.messages) {
          if (m.fromMe) m.read = true;
        }
        _typing.add(id);
        notifyListeners();
        _timers.add(
          Timer(const Duration(milliseconds: 2200), () {
            _typing.remove(id);
            if (!matches.contains(match)) return;
            match.messages.add(
              Message(
                id: _nextId++,
                fromMe: false,
                sentAt: DateTime.now(),
                text: _replyFor(match),
              ),
            );
            match.unread = true;
            notifyListeners();
          }),
        );
      }),
    );
  }

  String _replyFor(Match match) {
    const replies = [
      'Haha, I like where this is going 😄',
      'Okay, you have my attention.',
      'That sounds perfect. When are you free?',
      'Ha! Tell me more.',
      'I was hoping you would say that ✨',
    ];
    final mine = match.messages.where((m) => !m.fromMe).length;
    return replies[(mine + match.profile.age) % replies.length];
  }

  /// Ends a match, and with it the conversation.
  void unmatch(Match match) {
    matches.remove(match);
    notifyListeners();
  }

  final blocked = <Profile>[];

  void block(Profile profile) {
    blocked.add(profile);
    matches.removeWhere((m) => m.profile == profile);
    _queue.remove(profile);
    notifyListeners();
  }

  void unblock(Profile profile) {
    blocked.remove(profile);
    notifyListeners();
  }

  // Your profile.

  final myPhotos = <String>[...MyProfile.photos];
  String myBio = MyProfile.bio;
  final myPrompts = <Prompt>[...MyProfile.prompts];
  final myInterests = <String>{...MyProfile.interests};

  /// Your profile as others see it.
  Profile get me => Profile(
    id: 'me',
    name: MyProfile.name,
    age: MyProfile.age,
    photoCount: myPhotos.length,
    photoList: List.of(myPhotos),
    avatarAsset: MyProfile.avatar,
    job: MyProfile.job,
    distanceKm: 0,
    verified: true,
    online: true,
    bio: myBio,
    interests: myInterests.toList(),
    prompts: List.of(myPrompts),
    basics: const [
      Basic(PhosphorIconsRegular.ruler, '178 cm'),
      Basic(PhosphorIconsRegular.camera, 'Always has a camera'),
      Basic(PhosphorIconsRegular.wine, 'Socially'),
      Basic(PhosphorIconsRegular.sparkle, 'Sagittarius'),
    ],
    artists: const ['Bon Iver', 'Khruangbin', 'Rosalía'],
    anthem: 'Holocene · Bon Iver',
  );

  void reorderPhotos(int from, int to) {
    final photo = myPhotos.removeAt(from);
    myPhotos.insert(to, photo);
    notifyListeners();
  }

  void removePhoto(String photo) {
    myPhotos.remove(photo);
    notifyListeners();
  }

  void addPhoto() {
    final missing = MyProfile.photos.where((p) => !myPhotos.contains(p));
    if (missing.isEmpty) return;
    myPhotos.add(missing.first);
    notifyListeners();
  }

  void setBio(String value) {
    myBio = value;
    notifyListeners();
  }

  void setInterests(Set<String> value) {
    myInterests
      ..clear()
      ..addAll(value);
    notifyListeners();
  }

  void setPrompt(int index, Prompt prompt) {
    if (index < myPrompts.length) {
      myPrompts[index] = prompt;
    } else {
      myPrompts.add(prompt);
    }
    notifyListeners();
  }

  void removePrompt(int index) {
    myPrompts.removeAt(index);
    notifyListeners();
  }

  /// How complete your profile is, from 0 to 1, and what would raise it.
  (double, List<String>) get profileStrength {
    final tips = <String>[];
    var score = 0.0;
    score += (myPhotos.length.clamp(0, 6) / 6) * .4;
    if (myPhotos.length < 6) {
      tips.add(
        'Add ${6 - myPhotos.length} more photo${myPhotos.length == 5 ? '' : 's'}',
      );
    }
    score += myBio.trim().length >= 40 ? .2 : myBio.trim().length / 200;
    if (myBio.trim().length < 40) tips.add('Write a little more about you');
    score += (myPrompts.length.clamp(0, 3) / 3) * .25;
    if (myPrompts.length < 3) {
      final left = 3 - myPrompts.length;
      tips.add('Answer $left more prompt${left == 1 ? '' : 's'}');
    }
    score += (myInterests.length.clamp(0, 5) / 5) * .15;
    if (myInterests.length < 5) {
      tips.add('Pick ${5 - myInterests.length} more interests');
    }
    return (score.clamp(0, 1), tips);
  }

  // Settings.

  double maxDistance = 25;
  List<double> ageRange = [24, 36];
  ShowMe showMe = ShowMe.everyone;
  bool global = false;
  bool showAge = true;
  bool incognito = false;

  final notifications = <String, bool>{
    'New matches': true,
    'Messages': true,
    'Super likes': true,
    'Likes you': true,
    'Tips and offers': false,
  };

  void update(VoidCallback change) {
    change();
    notifyListeners();
  }

  @override
  void dispose() {
    for (final t in _timers) {
      t.cancel();
    }
    super.dispose();
  }
}

/// The session for the whole app, made once above it.
final sessionProvider = Provider(
  (_) => DatingSession(),
  dispose: (session) => session.dispose(),
);

/// Puts the session in the tree: a widget that reads `context.dating` in its
/// `build` rebuilds when it changes.
class SessionScope extends InheritedNotifier<DatingSession> {
  const SessionScope({
    required DatingSession super.notifier,
    required super.child,
    super.key,
  });
}

extension SessionContext on BuildContext {
  /// The session, and a dependency on it.
  DatingSession get dating =>
      dependOnInheritedWidgetOfExactType<SessionScope>()!.notifier!;

  /// The session, without a dependency: for callbacks.
  DatingSession get datingNow =>
      getInheritedWidgetOfExactType<SessionScope>()!.notifier!;
}
