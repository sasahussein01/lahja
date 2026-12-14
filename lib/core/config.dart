/// Small build-time knobs.
class AppConfig {
  /// Longest text the app will send in one go. Long enough for a paragraph or
  /// two, short enough to stay inside a free tier request.
  static const int maxInputChars = 2000;

  static const String version = '1.0.0';
}
