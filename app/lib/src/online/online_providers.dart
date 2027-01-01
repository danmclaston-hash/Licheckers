import 'dart:math';

import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../settings.dart';
import 'account.dart';
import 'client.dart';
import 'config.dart';

/// A random guest number, made once and kept on this device. It is the key to
/// the guest's games: others only see [guestPublicId] of it.
String guestIdFrom(Ref ref) {
  final prefs = ref.read(prefsProvider);
  var id = prefs.getString('guest.id');
  if (id == null || !RegExp(r'^g_[A-Za-z0-9]{20}$').hasMatch(id)) {
    const abc = 'abcdefghijkmnpqrstuvwxyzABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final r = Random.secure();
    id = 'g_${String.fromCharCodes([for (var i = 0; i < 20; i++) abc.codeUnitAt(r.nextInt(abc.length))])}';
    prefs.setString('guest.id', id);
  }
  return id;
}

/// The connection to the game server; null when online play is not
/// switched on in this build. Tests override this with a local server.
final onlineClientProvider = ChangeNotifierProvider<OnlineClient?>((ref) {
  if (!OnlineConfig.play) return null;
  // Sign in or out: reconnect with the new identity.
  ref.watch(accountProvider.select((a) => a?.id));
  final c = OnlineClient(
    server: OnlineConfig.gameServerUri,
    token: ref.read(accountProvider.notifier).token,
    guestId: guestIdFrom(ref),
  );
  return c;
});

/// A page where we wait for another player. Signing in or out gives a new
/// connection, which knows nothing of this page: then we enter again.
mixin WaitingRoom<T extends ConsumerStatefulWidget> on ConsumerState<T> {
  OnlineClient? client;

  void enter(OnlineClient c);
  void leave(OnlineClient c);

  /// Call this in build.
  OnlineClient? watchClient() {
    final c = ref.watch(onlineClientProvider);
    if (!identical(c, client)) {
      client = c;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted && c != null && identical(c, client)) enter(c);
      });
    }
    return c;
  }

  @override
  void dispose() {
    if (client case final c?) leave(c);
    super.dispose();
  }
}
