/// A route's push/pop transition animation.
///
/// Only the transitions AG's own generated routing has ever used; add
/// more here if a real need shows up.
enum AgTransition {
  /// Slides in from the right, out to the right — the default.
  rightToLeft,

  /// Cross-fades.
  fade,

  /// The platform's own, from the app's `PageTransitionsTheme`: on iOS with
  /// the swipe back from the edge, on Android with predictive back.
  platform,

  /// No animation.
  none,
}
