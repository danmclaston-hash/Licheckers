import 'dart:async';
import 'dart:convert';
import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';

import '../push/push.dart';
import 'config.dart';

/// The signed-in player, or nobody.
class Account {
  final String id;
  final String email;
  final String username;

  /// The player asked to delete the account: it is erased on this day,
  /// unless they choose to keep it before then.
  final DateTime? deleteAfter;

  /// False until a new player has chosen a public name.
  final bool nameChosen;

  /// The profile picture: a path in the "avatars" store.
  final String? avatar;

  /// The player switched the account off: hidden until it is on again.
  final bool off;
  const Account(this.id, this.email, this.username,
      {this.deleteAfter,
      this.nameChosen = true,
      this.avatar,
      this.off = false});
}

/// Sign up, sign in and out with Supabase. When accounts are not switched
/// on (no Supabase settings), everything here quietly does nothing.
class AccountNotifier extends Notifier<Account?> {
  StreamSubscription<AuthState>? _sub;

  SupabaseClient? get _sb => OnlineConfig.accounts ? Supabase.instance.client : null;

  @override
  Account? build() {
    final sb = _sb;
    if (sb == null) return null;
    _sub ??= sb.auth.onAuthStateChange.listen((s) {
      // The link in the "forgot password" email signs in; the player must
      // still choose the new password.
      if (s.event == AuthChangeEvent.passwordRecovery) {
        ref.read(newPasswordProvider.notifier).state = true;
      }
      _refresh();
    });
    ref.onDispose(() => _sub?.cancel());
    final u = sb.auth.currentUser;
    if (u != null) unawaited(_refresh());
    return u == null ? null : Account(u.id, u.email ?? '', _nameFrom(u));
  }

  static String _nameFrom(User u) =>
      (u.userMetadata?['username'] as String?) ?? (u.email ?? '').split('@').first;

  Future<void> _refresh() async {
    final sb = _sb;
    final u = sb?.auth.currentUser;
    if (sb == null || u == null) {
      state = null;
      return;
    }
    var name = _nameFrom(u);
    var nameChosen = true;
    String? avatar;
    var off = false;
    DateTime? deleteAfter;
    try {
      final row = await sb.from('profiles').select('username, name_chosen, avatar, deactivated_at').eq('id', u.id).maybeSingle();
      name = (row?['username'] as String?) ?? name;
      nameChosen = row?['name_chosen'] != false;
      avatar = row?['avatar'] as String?;
      off = row?['deactivated_at'] != null;
    } catch (_) {
      // Offline: keep the name from the sign-in.
    }
    try {
      final row = await sb.from('account_deletions').select('delete_after').maybeSingle();
      final at = row?['delete_after'] as String?;
      deleteAfter = at == null ? null : DateTime.parse(at).toLocal();
    } catch (_) {
      // Offline, or the database does not have this part yet.
    }
    state = Account(u.id, u.email ?? '', name,
        deleteAfter: deleteAfter,
        nameChosen: nameChosen,
        avatar: avatar,
        off: off);
  }

  /// The token the game server checks: valid now, and renewed when it is
  /// not (or when [renew] says so). Null for a guest.
  Future<String?> token({bool renew = false}) async {
    final auth = _sb?.auth;
    if (auth?.currentSession == null) return null;
    final s = renew ? (await auth!.refreshSession()).session : await auth!.getSession();
    return s?.accessToken;
  }

  Future<void> signUp(String email, String password, String username) async {
    await _sb!.auth.signUp(
        email: email.trim(),
        password: password,
        emailRedirectTo: OnlineConfig.authRedirect,
        data: {'username': username.trim()});
    await _refresh();
  }

  Future<void> signIn(String email, String password) async {
    await _sb!.auth.signInWithPassword(email: email.trim(), password: password);
    await _refresh();
  }

  Future<void> signInWithGoogle() =>
      _sb!.auth.signInWithOAuth(OAuthProvider.google, redirectTo: OnlineConfig.authRedirect);

  Future<void> resetPassword(String email) =>
      _sb!.auth.resetPasswordForEmail(email.trim(), redirectTo: OnlineConfig.authRedirect);

  Future<void> signOut() async {
    await ref.read(pushProvider.notifier).forget(); // while still signed in
    await _sb?.auth.signOut();
    state = null;
  }

  /// Show [jpg] (made by the picture page) as the profile picture.
  Future<void> setPicture(Uint8List jpg) async {
    final r = Random.secure();
    final name = List.generate(24, (_) => r.nextInt(36).toRadixString(36)).join();
    final path = '${state!.id}/$name.jpg';
    await _sb!.storage.from('avatars').uploadBinary(path, jpg,
        fileOptions: const FileOptions(contentType: 'image/jpeg', cacheControl: '604800'));
    await _sb!.rpc('set_picture', params: {'p_path': path});
    await _refresh();
  }

  Future<void> removePicture() async {
    await _sb!.rpc('set_picture', params: {'p_path': null});
    await _refresh();
  }

  // ---- security (the rules are in the database: security.sql)

  /// The sign-in of this device.
  String? get _session {
    final t = _sb?.auth.currentSession?.accessToken;
    if (t == null) return null;
    final body = utf8.decode(base64Url.decode(base64Url.normalize(t.split('.')[1])));
    return (jsonDecode(body) as Map)['session_id'] as String?;
  }

  Future<MySecurity> security() async =>
      MySecurity.fromJson(await _sb!.rpc('my_security') as Map<String, dynamic>);

  /// Shows that it is this player. It makes a new sign-in for this device;
  /// the old one goes away.
  Future<void> provePassword(String password) async {
    final old = _session;
    try {
      await _sb!.auth.signInWithPassword(email: state!.email, password: password);
    } on AuthApiException catch (e) {
      throw e.code == 'invalid_credentials' ? const WrongPassword() : e;
    }
    await _forget(old);
  }

  /// The same with Google. On the web the page is gone before this ends.
  Future<void> proveWithGoogle() async {
    final old = _session, me = state!;
    final back = _sb!.auth.onAuthStateChange
        .firstWhere((s) => s.event == AuthChangeEvent.signedIn && _session != old)
        .timeout(const Duration(minutes: 10));
    await _sb!.auth.signInWithOAuth(OAuthProvider.google,
        redirectTo: OnlineConfig.authRedirect, queryParams: {'login_hint': me.email});
    if ((await back).session?.user.id != me.id) throw const OtherAccount();
    await _forget(old);
  }

  Future<void> _forget(String? session) async {
    if (session == null || session == _session) return;
    try {
      await signOutDevice(session);
    } catch (_) {
      // It stays in the list of devices, where the player can remove it.
    }
  }

  /// [current] is null for a player who has no password yet, or who came
  /// with the link from an email.
  Future<void> changePassword(String? current, String next) async {
    if (current != null) await provePassword(current);
    final auth = _sb!.auth;
    await auth.updateUser(UserAttributes(password: next, currentPassword: current));
    // Whoever knew the old password is out.
    await auth.signOut(scope: SignOutScope.others);
  }

  /// Returns true when the new address is in use at once, false when it
  /// waits for the link in an email.
  Future<bool> changeEmail(String current, String email) async {
    await provePassword(current);
    final res = await _sb!.auth.updateUser(UserAttributes(email: email.trim()),
        emailRedirectTo: OnlineConfig.authRedirect);
    await _refresh();
    return res.user?.email?.toLowerCase() == email.trim().toLowerCase();
  }

  Future<void> signOutOthers() => _sb!.auth.signOut(scope: SignOutScope.others);

  Future<void> signOutDevice(String id) => _sb!.rpc('sign_out_device', params: {'p_id': id});

  /// Hide the account until the player switches it on again, and sign out
  /// everywhere. Nothing is deleted.
  Future<void> switchOff() async {
    await _sb!.rpc('deactivate_account');
    try {
      await _sb!.auth.signOut(scope: SignOutScope.global);
    } finally {
      state = null;
    }
  }

  Future<void> switchOn() async {
    await _sb!.rpc('reactivate_account');
    await _refresh();
  }

  /// Tell the owner about a name or a picture ('name', 'picture').
  Future<void> reportProfile(String user, String reason) =>
      _sb!.rpc('report_profile', params: {'p_user': user, 'p_reason': reason});

  /// Ask for the account to be deleted in 10 days, and sign out on every
  /// device. The database refuses while there is money or a tournament.
  Future<DateTime> requestDeletion() async {
    final at = await _sb!.rpc('request_account_deletion') as String;
    try {
      await _sb!.auth.signOut(scope: SignOutScope.global);
    } finally {
      state = null;
    }
    return DateTime.parse(at).toLocal();
  }

  Future<void> keepAccount() async {
    await _sb!.rpc('cancel_account_deletion');
    await _refresh();
  }

  /// Everything the database holds about this player (the database itself
  /// only returns the player's own private rows).
  Future<Map<String, dynamic>> myData() async {
    final sb = _sb!, a = state!;
    final parts = await Future.wait<Object?>([
      sb.from('profiles').select().eq('id', a.id).maybeSingle(),
      sb.from('ratings').select().eq('user_id', a.id),
      sb.from('payout_details').select().maybeSingle(),
      sb.from('wallet_ledger').select().order('created_at').limit(5000),
      sb.from('payments').select().order('created_at').limit(5000),
      sb
          .from('games')
          .select()
          .or('white_id.eq.${a.id},black_id.eq.${a.id}')
          .order('ended_at', ascending: false)
          .limit(1000),
      sb.from('player_data').select('key, value'),
      sb.rpc('my_friends'),
      sb.rpc('my_matches'),
    ]);
    return {
      'email': a.email,
      'made_at': DateTime.now().toUtc().toIso8601String(),
      for (final (i, k) in const ['profile', 'ratings', 'payout_details', 'wallet', 'payments', 'games', 'settings_and_progress', 'friends', 'planned_games'].indexed)
        k: parts[i],
    };
  }

  /// Why this name cannot be used, or null when it is free.
  Future<String?> nameProblem(String username) async =>
      await _sb!.rpc('name_problem', params: {'p_name': username.trim()}) as String?;

  /// Choose or change the public name. Throws with the reason when the
  /// database refuses it.
  Future<void> rename(String username) async {
    await _sb!.rpc('set_username', params: {'p_name': username.trim()});
    await _refresh();
  }

  /// Tell the owner about the opponent of a finished game.
  Future<void> report(String game, String reason) =>
      _sb!.rpc('report_player', params: {'p_game': game, 'p_reason': reason});
}

/// One sign-in of this account.
class SignedInDevice {
  final String id, agent;
  final DateTime seen;
  final bool here;
  const SignedInDevice(this.id, this.agent, this.seen, {this.here = false});

  /// "Chrome, Android", or null for the Licheckers app and for programs we
  /// do not know (see [isApp]).
  String? get browser {
    String? first(Map<String, String> names) =>
        names.entries.where((e) => agent.contains(e.key)).map((e) => e.value).firstOrNull;
    final name = first(const {
      'Edg': 'Edge', 'OPR/': 'Opera', 'SamsungBrowser': 'Samsung Internet',
      'Firefox': 'Firefox', 'Chrome': 'Chrome', 'Safari': 'Safari',
    });
    final system = first(const {
      'Android': 'Android', 'iPhone': 'iPhone', 'iPad': 'iPad',
      'Windows': 'Windows', 'Mac OS': 'Mac', 'Linux': 'Linux',
    });
    return name == null ? null : [name, ?system].join(', ');
  }

  bool get isApp => agent.startsWith('Dart/');
  bool get isPhone => isApp || agent.contains('Android') || agent.contains('iPhone');
}

/// What the security pages show.
class MySecurity {
  /// The account has a password (not only Google).
  final bool password;

  /// The player showed who they are a few minutes ago.
  final bool fresh;
  final List<SignedInDevice> devices;
  final List<({String kind, DateTime at})> events;
  const MySecurity(
      {required this.password, this.fresh = false, this.devices = const [], this.events = const []});

  factory MySecurity.fromJson(Map<String, dynamic> j) => MySecurity(
        password: j['password'] == true,
        fresh: j['fresh'] == true,
        devices: [
          for (final d in (j['devices'] as List).cast<Map<String, dynamic>>())
            SignedInDevice(d['id'] as String, d['agent'] as String? ?? '',
                DateTime.parse(d['seen'] as String).toLocal(), here: d['here'] == true)
        ],
        events: [
          for (final e in (j['events'] as List).cast<Map<String, dynamic>>())
            (kind: e['kind'] as String, at: DateTime.parse(e['at'] as String).toLocal())
        ],
      );
}

final mySecurityProvider = FutureProvider.autoDispose<MySecurity>((ref) {
  ref.watch(accountProvider.select((a) => a?.id));
  return ref.read(accountProvider.notifier).security();
});

/// Another Google account was chosen.
class OtherAccount implements Exception {
  const OtherAccount();
}

class WrongPassword implements Exception {
  const WrongPassword();
}

/// True after the link in the "forgot password" email, until the new
/// password is set.
final newPasswordProvider = StateProvider<bool>((_) => false);

/// Is "Continue with Google" switched on in Supabase? Asked from the server,
/// so the button appears by itself the day Google is set up there.
final googleReadyProvider = FutureProvider<bool>((ref) async {
  if (!OnlineConfig.accounts) return false;
  final res = await http.get(Uri.parse('${OnlineConfig.supabaseUrl}/auth/v1/settings'),
      headers: {'apikey': OnlineConfig.supabaseAnonKey});
  if (res.statusCode != 200) return false;
  return ((jsonDecode(res.body) as Map)['external'] as Map?)?['google'] == true;
});

/// Can the app send emails to players? Until then: new accounts only with
/// Google, no "forgot password", and no new email address.
final emailsReadyProvider = Provider<bool>((_) => OnlineConfig.emails);

final accountProvider = NotifierProvider<AccountNotifier, Account?>(AccountNotifier.new);

/// Usernames: 3 to 20 letters, numbers or _ (the database checks the same).
bool validUsername(String s) => RegExp(r'^[A-Za-z0-9_]{3,20}$').hasMatch(s.trim());
