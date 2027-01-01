import 'package:flutter/foundation.dart';

/// Where the online services live. Set at build time, never in the code:
///
///   flutter build web --dart-define=SUPABASE_URL=https://xyz.supabase.co \
///     --dart-define=SUPABASE_ANON_KEY=... \
///     --dart-define=GAME_SERVER=wss://play.example.com/ws
///
/// GAME_SERVER may also be a path such as /ws when the web app and the game
/// server share one address (the Cloudflare deployment, wrangler.toml).
///
/// Without them the app still works fully offline, and the online parts
/// say that online play is not switched on yet.
abstract final class OnlineConfig {
  static const supabaseUrl = String.fromEnvironment('SUPABASE_URL');
  static const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');
  static const gameServer = String.fromEnvironment('GAME_SERVER');

  /// Where Google sign-in and email links come back to: this page on the
  /// web, the app itself on Android (see AndroidManifest.xml). Both must be
  /// in Supabase > Authentication > URL Configuration.
  static String get authRedirect =>
      kIsWeb ? Uri.base.replace(query: '', fragment: '').toString().replaceAll(RegExp(r'[?#]+$'), '') : 'licheckers://login';

  /// Emails to players work (Brevo). Switch it on together with the database:
  /// drop the trigger guard_sign_in for new accounts and addresses.
  static const emails = bool.fromEnvironment('EMAILS');

  /// Where invite links point (the web app).
  static const siteUrl = String.fromEnvironment('SITE_URL',
      defaultValue: 'https://danmclaston-hash.github.io/Licheckers/');

  static bool get accounts => supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;
  static bool get play => gameServer.isNotEmpty;

  /// The game server's WebSocket address. A path is taken from the page's
  /// own address (https becomes wss).
  static Uri get gameServerUri => serverUri(gameServer, Uri.base);

  static Uri serverUri(String setting, Uri page) {
    final u = Uri.parse(setting);
    if (u.hasScheme) return u;
    final at = page.resolveUri(u);
    return at.replace(scheme: at.scheme == 'https' ? 'wss' : 'ws');
  }
}
