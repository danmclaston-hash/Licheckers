/// Where the online services live. Set at build time, never in the code:
///
///   flutter build web --dart-define=SUPABASE_URL=https://xyz.supabase.co \
///     --dart-define=SUPABASE_ANON_KEY=... \
///     --dart-define=GAME_SERVER=wss://play.example.com/ws
///
/// Without them the app still works fully offline, and the online parts
/// say that online play is not switched on yet.
abstract final class OnlineConfig {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const gameServer = String.fromEnvironment('GAME_SERVER');

  /// Google sign-in needs setting up in Supabase first.
  static const googleSignIn = bool.fromEnvironment('GOOGLE_SIGN_IN');

  /// Where invite links point (the web app).
  static const siteUrl = String.fromEnvironment('SITE_URL',
      defaultValue: 'https://danmclaston-hash.github.io/Licheckers/');

  static bool get accounts => supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
  static bool get play => gameServer.isNotEmpty;
}
