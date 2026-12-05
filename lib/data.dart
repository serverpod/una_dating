import 'package:flutter/widgets.dart';
import 'package:una/una.dart';

/// Everyone in Una Dating, and what the app starts with.
///
/// **Every person is fictional.** The names, ages, jobs and answers are
/// invented; the photographs (assets/images/README.md) only illustrate
/// them.

/// A detail of a profile's life, shown as a chip with an icon.
class Basic {
  const Basic(this.icon, this.label);

  final IconData icon;
  final String label;
}

/// A prompt and its answer, the way a profile tells a story.
class Prompt {
  const Prompt(this.question, this.answer);

  final String question;
  final String answer;
}

/// A person you can meet.
class Profile {
  const Profile({
    required this.id,
    required this.name,
    required this.age,
    required this.photoCount,
    required this.job,
    required this.distanceKm,
    required this.bio,
    required this.interests,
    required this.prompts,
    required this.basics,
    required this.artists,
    this.city = 'Lisbon',
    this.school,
    this.lookingFor = 'Long-term, open to short',
    this.verified = false,
    this.online = false,
    this.lastActive = 'Active today',
    this.likesYou = false,
    this.anthem,
    this.photoList,
    this.avatarAsset,
  });

  final String id;
  final String name;
  final int age;
  final int photoCount;
  final String job;
  final String? school;
  final String city;
  final int distanceKm;
  final String bio;
  final List<String> interests;
  final List<Prompt> prompts;
  final List<Basic> basics;
  final List<String> artists;
  final String lookingFor;
  final bool verified;
  final bool online;
  final String lastActive;

  /// Whether they already swiped right on you: a right swipe back matches.
  final bool likesYou;

  /// A song for the profile, as "Title · Artist".
  final String? anthem;

  /// Photographs in an order of their own, in place of the numbered ones.
  final List<String>? photoList;

  /// A portrait in place of the numbered one.
  final String? avatarAsset;

  /// The photographs, the portrait first.
  List<String> get photos =>
      photoList ??
      [for (var i = 1; i <= photoCount; i++) 'assets/images/${id}_$i.webp'];

  /// A square crop of the portrait.
  String get avatar => avatarAsset ?? 'assets/images/avatar_$id.webp';

  String get initials => name.characters.first;

  String get distance => distanceKm == 0
      ? 'Lives in $city'
      : distanceKm == 1
      ? 'Less than a km away'
      : '$distanceKm km away';
}

/// The people in the deck, in the order they come.
///
/// Maya, second, already likes you, so a right swipe early on is a match.
const deckProfiles = <Profile>[
  Profile(
    id: 'sofia',
    name: 'Sofia',
    age: 27,
    photoCount: 4,
    job: 'Interior designer',
    school: 'Faculdade de Arquitetura',
    distanceKm: 3,
    verified: true,
    online: true,
    bio:
        'Rearranging furniture is my cardio. Looking for someone to get lost '
        'in Alfama with, and to argue about the best pastel de nata.',
    interests: ['Design', 'Vintage markets', 'Wine', 'Sunsets', 'Travel'],
    prompts: [
      Prompt(
        'My simple pleasures',
        'Golden hour, a balcony and a good playlist.',
      ),
      Prompt(
        'A shower thought I recently had',
        'Chairs are just tiny tables for people.',
      ),
      Prompt('We will get along if', 'You have opinions about lamps.'),
    ],
    basics: [
      Basic(PhosphorIconsRegular.ruler, '168 cm'),
      Basic(PhosphorIconsRegular.wine, 'Socially'),
      Basic(PhosphorIconsRegular.prohibit, 'Never smokes'),
      Basic(PhosphorIconsRegular.sparkle, 'Libra'),
    ],
    artists: ['Rosalía', 'Tame Impala', 'Fleetwood Mac'],
    anthem: 'Dreams · Fleetwood Mac',
  ),
  Profile(
    id: 'maya',
    name: 'Maya',
    age: 29,
    photoCount: 3,
    job: 'Wildlife biologist',
    school: 'Universidade de Lisboa',
    distanceKm: 6,
    verified: true,
    likesYou: true,
    lastActive: 'Active 2 h ago',
    lookingFor: 'Long-term partner',
    bio:
        'I count birds for a living (really). Weekends are for trails, cold '
        'lakes and the bakery on the way home.',
    interests: ['Hiking', 'Birdwatching', 'Camping', 'Photography', 'Baking'],
    prompts: [
      Prompt(
        'The best way to ask me out',
        'Suggest a hike with a good bakery at the end.',
      ),
      Prompt('I go crazy for', 'A clear night sky away from the city.'),
      Prompt(
        'Two truths and a lie',
        'I have held a falcon. I speak four languages. I hate cheese.',
      ),
    ],
    basics: [
      Basic(PhosphorIconsRegular.ruler, '172 cm'),
      Basic(PhosphorIconsRegular.pawPrint, 'Has a dog'),
      Basic(PhosphorIconsRegular.barbell, 'Active'),
      Basic(PhosphorIconsRegular.sparkle, 'Capricorn'),
    ],
    artists: ['Bon Iver', 'Phoebe Bridgers', 'Ólafur Arnalds'],
    anthem: 'Holocene · Bon Iver',
  ),
  Profile(
    id: 'felix',
    name: 'Felix',
    age: 30,
    photoCount: 4,
    job: 'Product designer at a studio',
    distanceKm: 4,
    online: true,
    bio:
        'Glasses, too many notebooks and a strong opinion on flat whites. '
        'I will make you a playlist within a week.',
    interests: [
      'Coffee',
      'Typography',
      'Indie music',
      'Cycling',
      'Board games',
    ],
    prompts: [
      Prompt(
        'Typical Sunday',
        'Flea market, long lunch, a film I have seen ten times.',
      ),
      Prompt(
        'I am overly competitive about',
        'Settlers of Catan. Sorry in advance.',
      ),
    ],
    basics: [
      Basic(PhosphorIconsRegular.ruler, '183 cm'),
      Basic(PhosphorIconsRegular.coffee, 'Coffee snob'),
      Basic(PhosphorIconsRegular.wine, 'Socially'),
      Basic(PhosphorIconsRegular.sparkle, 'Gemini'),
    ],
    artists: ['Arctic Monkeys', 'Khruangbin', 'Beach House'],
    anthem: 'Space Song · Beach House',
  ),
  Profile(
    id: 'elena',
    name: 'Elena',
    age: 31,
    photoCount: 4,
    job: 'Ceramicist',
    distanceKm: 9,
    verified: true,
    lastActive: 'Active yesterday',
    bio:
        'I make cups that are slightly wonky on purpose. Slow mornings, long '
        'walks, and a soft spot for anyone who reads on the train.',
    interests: ['Pottery', 'Coffee', 'Books', 'Museums', 'Yoga'],
    prompts: [
      Prompt('I am looking for', 'Someone who notices the small things.'),
      Prompt(
        'My most irrational fear',
        'Dropping a whole kiln of work. It happened once.',
      ),
    ],
    basics: [
      Basic(PhosphorIconsRegular.ruler, '165 cm'),
      Basic(PhosphorIconsRegular.leaf, 'Vegetarian'),
      Basic(PhosphorIconsRegular.moon, 'Early bird'),
      Basic(PhosphorIconsRegular.sparkle, 'Pisces'),
    ],
    artists: ['Nils Frahm', 'Norah Jones', 'Feist'],
  ),
  Profile(
    id: 'leo',
    name: 'Leo',
    age: 28,
    photoCount: 3,
    job: 'Physiotherapist',
    distanceKm: 2,
    likesYou: true,
    online: true,
    bio:
        'Morning surf, afternoon patients, evenings with my golden retriever '
        'Biscuit who will absolutely steal your sandwich.',
    interests: ['Surfing', 'Dogs', 'Running', 'Cooking', 'Beach'],
    prompts: [
      Prompt('Dating me is like', 'A sunrise surf: early, cold, worth it.'),
      Prompt('Green flags I look for', 'You laugh at your own jokes.'),
    ],
    basics: [
      Basic(PhosphorIconsRegular.ruler, '180 cm'),
      Basic(PhosphorIconsRegular.pawPrint, 'Has a dog'),
      Basic(PhosphorIconsRegular.barbell, 'Very active'),
      Basic(PhosphorIconsRegular.sparkle, 'Leo, obviously'),
    ],
    artists: ['Jack Johnson', 'Vampire Weekend', 'Kaytranada'],
    anthem: 'Banana Pancakes · Jack Johnson',
  ),
  Profile(
    id: 'amara',
    name: 'Amara',
    age: 28,
    photoCount: 3,
    job: 'Sound engineer',
    distanceKm: 7,
    verified: true,
    bio:
        'Concerts most weekends, pasta from scratch the rest. Tell me your '
        'favourite live album and I will tell you if we can be friends.',
    interests: ['Live music', 'Cooking', 'Festivals', 'Vinyl', 'Dancing'],
    prompts: [
      Prompt('My love language', 'Cooking for you, badly singing while I do.'),
      Prompt(
        'The key to my heart',
        'Front-row tickets and a late dinner after.',
      ),
    ],
    basics: [
      Basic(PhosphorIconsRegular.ruler, '170 cm'),
      Basic(PhosphorIconsRegular.wine, 'Socially'),
      Basic(PhosphorIconsRegular.moon, 'Night owl'),
      Basic(PhosphorIconsRegular.sparkle, 'Sagittarius'),
    ],
    artists: ['Little Simz', 'Sault', 'Anderson .Paak'],
    anthem: 'Gorilla · Little Simz',
  ),
  Profile(
    id: 'theo',
    name: 'Theo',
    age: 29,
    photoCount: 3,
    job: 'Architect',
    school: 'ETH Zürich',
    distanceKm: 12,
    lastActive: 'Active 4 h ago',
    bio:
        'Moved here for the light. I sketch buildings, climb mountains and '
        'still have not found the perfect bifana. Help me look?',
    interests: ['Architecture', 'Mountains', 'Sketching', 'Concerts', 'Travel'],
    prompts: [
      Prompt('A life goal of mine', 'Hike every Alpine hut I can reach.'),
      Prompt('I will fall for you if', 'You know a hidden viewpoint.'),
    ],
    basics: [
      Basic(PhosphorIconsRegular.ruler, '186 cm'),
      Basic(PhosphorIconsRegular.barbell, 'Active'),
      Basic(PhosphorIconsRegular.prohibit, 'Never smokes'),
      Basic(PhosphorIconsRegular.sparkle, 'Virgo'),
    ],
    artists: ['Radiohead', 'Bonobo', 'The National'],
  ),
  Profile(
    id: 'lucia',
    name: 'Lucía',
    age: 26,
    photoCount: 3,
    job: 'Marine biologist',
    distanceKm: 15,
    verified: true,
    online: true,
    lookingFor: 'Something casual, open to more',
    bio:
        'Half mermaid, half spreadsheet. I sail when I can, travel when I '
        'cannot sail, and make a mean tortilla either way.',
    interests: ['Sailing', 'Ocean', 'Travel', 'Snorkelling', 'Tortilla'],
    prompts: [
      Prompt('Never have I ever', 'Seen a whale shark. It is on the list.'),
      Prompt(
        'Weirdest gift I have given or received',
        'A jar of sand from every beach I have visited.',
      ),
    ],
    basics: [
      Basic(PhosphorIconsRegular.ruler, '163 cm'),
      Basic(PhosphorIconsRegular.waves, 'Swims daily'),
      Basic(PhosphorIconsRegular.wine, 'Socially'),
      Basic(PhosphorIconsRegular.sparkle, 'Cancer'),
    ],
    artists: ['Bad Bunny', 'Rosalía', 'Natalia Lafourcade'],
    anthem: 'Hasta la Raíz · Natalia Lafourcade',
  ),
  Profile(
    id: 'ravi',
    name: 'Ravi',
    age: 27,
    photoCount: 2,
    job: 'Software engineer',
    distanceKm: 5,
    likesYou: true,
    bio:
        'I write code by day and terrible poetry by night. My dog thinks I am '
        'great; looking for a second opinion.',
    interests: ['Dogs', 'Poetry', 'Cricket', 'Street food', 'Gaming'],
    prompts: [
      Prompt('Change my mind about', 'Pineapple on pizza is a war crime.'),
      Prompt('My go-to karaoke song', 'Anything by Queen, at full volume.'),
    ],
    basics: [
      Basic(PhosphorIconsRegular.ruler, '178 cm'),
      Basic(PhosphorIconsRegular.pawPrint, 'Has a dog'),
      Basic(PhosphorIconsRegular.prohibit, 'Never smokes'),
      Basic(PhosphorIconsRegular.sparkle, 'Aries'),
    ],
    artists: ['Prateek Kuhad', 'Coldplay', 'Queen'],
  ),
];

/// The people you have matched with before the app opens.
const nadia = Profile(
  id: 'nadia',
  name: 'Nadia',
  age: 30,
  photoCount: 3,
  job: 'Travel writer',
  distanceKm: 4,
  verified: true,
  online: true,
  bio:
      'Writing my way around the Mediterranean, one golden alley at a time. '
      'My cat, Saffron, approves of no one. Prove her wrong.',
  interests: ['Writing', 'Cats', 'Travel', 'Old towns', 'Espresso'],
  prompts: [
    Prompt(
      'The one thing you should know about me',
      'I will always take the scenic route.',
    ),
    Prompt(
      'My favourite travel story',
      'Missing a ferry in Malta and finding the best café of my life.',
    ),
  ],
  basics: [
    Basic(PhosphorIconsRegular.ruler, '169 cm'),
    Basic(PhosphorIconsRegular.cat, 'Has a cat'),
    Basic(PhosphorIconsRegular.wine, 'Socially'),
    Basic(PhosphorIconsRegular.sparkle, 'Aquarius'),
  ],
  artists: ['Lana Del Rey', 'Mitski', 'Cigarettes After Sex'],
);

const mateo = Profile(
  id: 'mateo',
  name: 'Mateo',
  age: 32,
  photoCount: 4,
  job: 'Chef and sailing instructor',
  distanceKm: 8,
  lastActive: 'Active 20 min ago',
  bio:
      'Two jobs, both involve knots. I cook for everyone I like, so consider '
      'this a warning and an invitation.',
  interests: ['Sailing', 'Cooking', 'Wine', 'Markets', 'Football'],
  prompts: [
    Prompt('I bet you can not', 'Eat my carbonara without asking for seconds.'),
  ],
  basics: [
    Basic(PhosphorIconsRegular.ruler, '181 cm'),
    Basic(PhosphorIconsRegular.wine, 'Socially'),
    Basic(PhosphorIconsRegular.sparkle, 'Taurus'),
  ],
  artists: ['Buena Vista Social Club', 'Jorge Drexler'],
);

const hana = Profile(
  id: 'hana',
  name: 'Hana',
  age: 27,
  photoCount: 3,
  job: 'Climbing coach',
  distanceKm: 10,
  verified: true,
  bio:
      'Happiest halfway up a rock at sunset. Also very good at choosing the '
      'right gig and the wrong snacks.',
  interests: ['Climbing', 'Sunflowers', 'Concerts', 'Road trips', 'Snacks'],
  prompts: [
    Prompt(
      'Let us make sure we are on the same page about',
      'Splitting the last chip.',
    ),
  ],
  basics: [
    Basic(PhosphorIconsRegular.ruler, '160 cm'),
    Basic(PhosphorIconsRegular.barbell, 'Very active'),
    Basic(PhosphorIconsRegular.sparkle, 'Scorpio'),
  ],
  artists: ['Florence + the Machine', 'HAIM'],
);

/// Every profile by id.
final profilesById = {
  for (final p in [...deckProfiles, nadia, mateo, hana]) p.id: p,
};

/// You.
class MyProfile {
  static const name = 'Alex';
  static const age = 29;
  static const job = 'Photographer';
  static const city = 'Lisbon';
  static const avatar = 'assets/images/avatar_me.webp';

  /// Your photographs, in the order you start with.
  static const photos = [
    'assets/images/me_1.webp',
    'assets/images/me_3.webp',
    'assets/images/me_2.webp',
    'assets/images/me_4.webp',
    'assets/images/me_5.webp',
  ];

  static const bio =
      'Photographer chasing good light. Surfing badly, coffee seriously. '
      'Ask me about the time I got lost in the Alps.';

  static const prompts = [
    Prompt(
      'My simple pleasures',
      'The first coffee and the last light of the day.',
    ),
    Prompt(
      'The best way to ask me out',
      'Pick a viewpoint, I will bring the camera.',
    ),
  ];

  static const interests = {
    'Photography',
    'Surfing',
    'Coffee',
    'Hiking',
    'Travel',
  };
}

/// Every interest a profile can choose from.
const allInterests = [
  'Photography',
  'Surfing',
  'Coffee',
  'Hiking',
  'Travel',
  'Cooking',
  'Live music',
  'Wine',
  'Dogs',
  'Cats',
  'Yoga',
  'Climbing',
  'Books',
  'Museums',
  'Cycling',
  'Sailing',
  'Design',
  'Festivals',
  'Board games',
  'Running',
  'Vinyl',
  'Dancing',
  'Sunsets',
  'Pottery',
];

/// Every prompt a profile can answer.
const allPrompts = [
  'My simple pleasures',
  'The best way to ask me out',
  'I go crazy for',
  'Typical Sunday',
  'Two truths and a lie',
  'We will get along if',
  'My most irrational fear',
  'I am looking for',
];

/// Openers offered in an empty conversation.
const icebreakers = [
  'What is your perfect Sunday?',
  'Best pastel de nata in town, go.',
  'If we went on a trip tomorrow, where to?',
];

/// Stickers, drawn as large emoji.
const stickers = ['👋', '😍', '🥐', '🌅', '🏄', '🐶', '🍝', '🎶'];
