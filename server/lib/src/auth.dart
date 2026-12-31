import 'dart:convert';

import 'package:http/http.dart' as http;

/// Who is on the other end of a connection.
class Identity {
  final String id;
  final String name;

  /// Guests can play casual games and watch, but cannot play rated games,
  /// paid tournaments or keep a rating.
  final bool guest;
  const Identity(this.id, this.name, {this.guest = false});
}

/// Checks the sign-in token the app sends.
abstract interface class Authenticator {
  /// The user behind [token], or null if the token is not valid.
  Future<Identity?> verify(String token);
}

/// Asks Supabase Auth who owns the token (GET /auth/v1/user). This works
/// with every Supabase key type and never needs the JWT secret here.
/// Answers are remembered for a few minutes so reconnects are fast.
class SupabaseAuthenticator implements Authenticator {
  final Uri base;
  final String anonKey;
  final http.Client _http;
  final _cache = <String, (Identity, DateTime)>{};

  SupabaseAuthenticator(String url, this.anonKey, {http.Client? client})
      : base = Uri.parse(url),
        _http = client ?? http.Client();

  @override
  Future<Identity?> verify(String token) async {
    final hit = _cache[token];
    if (hit != null && DateTime.now().isBefore(hit.$2)) return hit.$1;
    final res = await _http.get(base.resolve('/auth/v1/user'), headers: {
      'apikey': anonKey,
      'Authorization': 'Bearer $token',
    });
    if (res.statusCode != 200) return null;
    final userId = (jsonDecode(res.body) as Map<String, dynamic>)['id'] as String;
    final id = Identity(userId, await _username(userId));
    _cache[token] = (id, DateTime.now().add(const Duration(minutes: 5)));
    return id;
  }

  /// The public name, from the profile only. The sign-in itself also has a
  /// name, but it can be the real name (Google) and players can change it
  /// to somebody else's; usernames in profiles are unique.
  Future<String> _username(String userId) async {
    final res = await _http.get(
        base.resolve('/rest/v1/profiles').replace(
            queryParameters: {'id': 'eq.$userId', 'select': 'username'}),
        headers: {'apikey': anonKey});
    final rows = res.statusCode == 200 ? jsonDecode(res.body) as List : const [];
    return rows.isEmpty ? 'player' : (rows.first as Map)['username'] as String;
  }
}

/// For tests and local development: the token IS the user ("u1:Amina").
class DevAuthenticator implements Authenticator {
  @override
  Future<Identity?> verify(String token) async {
    final i = token.indexOf(':');
    if (i <= 0) return null;
    return Identity(token.substring(0, i), token.substring(i + 1));
  }
}
