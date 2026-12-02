import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'config.dart';

/// The signed-in player, or nobody.
class Account {
  final String id;
  final String email;
  final String username;
  const Account(this.id, this.email, this.username);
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
    _sub ??= sb.auth.onAuthStateChange.listen((_) => _refresh());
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
    try {
      final row = await sb.from('profiles').select('username').eq('id', u.id).maybeSingle();
      name = (row?['username'] as String?) ?? name;
    } catch (_) {
      // Offline: keep the name from the sign-in.
    }
    state = Account(u.id, u.email ?? '', name);
  }

  /// The token the game server and payment functions check.
  String? get token => _sb?.auth.currentSession?.accessToken;

  Future<void> signUp(String email, String password, String username) async {
    await _sb!.auth.signUp(
        email: email.trim(), password: password, data: {'username': username.trim()});
    await _refresh();
  }

  Future<void> signIn(String email, String password) async {
    await _sb!.auth.signInWithPassword(email: email.trim(), password: password);
    await _refresh();
  }

  Future<void> signInWithGoogle() =>
      _sb!.auth.signInWithOAuth(OAuthProvider.google, redirectTo: OnlineConfig.siteUrl);

  Future<void> resetPassword(String email) =>
      _sb!.auth.resetPasswordForEmail(email.trim(), redirectTo: OnlineConfig.siteUrl);

  Future<void> signOut() async {
    await _sb?.auth.signOut();
    state = null;
  }

  /// Change the public name. Throws if the name is taken.
  Future<void> rename(String username) async {
    final a = state;
    if (a == null) return;
    await _sb!.from('profiles').update({'username': username.trim()}).eq('id', a.id);
    await _refresh();
  }
}

final accountProvider = NotifierProvider<AccountNotifier, Account?>(AccountNotifier.new);

/// Usernames: 3 to 20 letters, numbers or _ (the database checks the same).
bool validUsername(String s) => RegExp(r'^[A-Za-z0-9_]{3,20}$').hasMatch(s.trim());
