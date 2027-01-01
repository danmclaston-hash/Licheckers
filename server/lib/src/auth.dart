import 'dart:convert';

import 'package:http/http.dart' as http;

import 'store.dart' show PatientClient;

/// Who is on the other end of a connection.
class Identity {
  final String id;
  final String name;

  /// The profile picture, if the player has one.
  final String? avatar;

  /// Guests can play casual games and watch, but cannot play rated games,
  /// paid tournaments or keep a rating.
  final bool guest;
  const Identity(this.id, this.name, {this.avatar, this.guest = false});
}

/// Checks the sign-in token the app sends.
abstract interface class Authenticator {
  /// The user behind [token], or null if the token is not valid. Throws when
  /// it could not be checked.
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
        _http = PatientClient(client ?? http.Client());

  @override
  Future<Identity?> verify(String token) async {
    final hit = _cache[token];
    if (hit != null && DateTime.now().isBefore(hit.$2)) return hit.$1;
    final res = await _http.get(base.resolve('/auth/v1/user'), headers: {
      'apikey': anonKey,
      'Authorization': 'Bearer $token',
    });
    if (res.statusCode == 401 || res.statusCode == 403) return null;
    if (res.statusCode != 200) throw StateError('sign-in check: ${res.statusCode}');
    final userId = (jsonDecode(res.body) as Map<String, dynamic>)['id'] as String;
    final id = await _profile(userId);
    _cache[token] = (id, DateTime.now().add(const Duration(minutes: 5)));
    return id;
  }

  /// The public name and picture, from the profile only. The sign-in itself also has a
  /// name, but it can be the real name (Google) and players can change it
  /// to somebody else's; usernames in profiles are unique.
  Future<Identity> _profile(String userId) async {
    final res = await _http.get(
        base.resolve('/rest/v1/profiles').replace(
            queryParameters: {'id': 'eq.$userId', 'select': 'username,avatar'}),
        headers: {'apikey': anonKey});
    final rows = res.statusCode == 200 ? jsonDecode(res.body) as List : const [];
    if (rows.isEmpty) return Identity(userId, 'player');
    final row = rows.first as Map;
    return Identity(userId, row['username'] as String, avatar: row['avatar'] as String?);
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
