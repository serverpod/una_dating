import 'package:flutter/widgets.dart';

/// Una Dating's colours, beside the theme's.
///
/// The theme is `UnaColorScheme.fromSeed(brandSeed, neutral: brandNeutral)`;
/// these are the few colours that are the brand's own rather than a role in
/// the scheme: the gradient of the logo, the match screen and the like
/// button, and the three colours a swipe speaks in.

/// A hot rose: warm, bright and unmistakably a dating app, without the
/// red of an error.
const brandSeed = Color(0xFFE6336F);

/// Warm greys with a blush in them, so the page reads soft rather than
/// cold beside the photographs.
const brandNeutral = Color(0xFF85707A);

/// The brand gradient, from a coral rose to a deep magenta.
const brandGradientColors = [
  Color(0xFFFF6A6A),
  Color(0xFFF0306E),
  Color(0xFFB4179C),
];

const brandGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: brandGradientColors,
);

/// A like: a fresh green, the colour of yes.
const likeColor = Color(0xFF22C58B);

/// A pass: the brand's rose, softer than an error.
const passColor = Color(0xFFF2456E);

/// A super like: a clear sky blue.
const superColor = Color(0xFF2E9BFF);

/// Rewind, gold: Una Gold's colour too.
const goldColor = Color(0xFFF5B02E);

/// A boost: violet.
const boostColor = Color(0xFF9A5BFF);

const goldGradient = LinearGradient(
  begin: Alignment.topLeft,
  end: Alignment.bottomRight,
  colors: [Color(0xFFFFD36E), Color(0xFFF2A11B), Color(0xFFD9822B)],
);
