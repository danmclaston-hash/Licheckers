import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import '../online/account.dart';
import '../online/config.dart';
import 'push_stub.dart' if (dart.library.js_interop) 'push_web.dart' as device;

/// Notifications outside the app: friend requests and planned games. The
/// server side is supabase/functions/notify.

/// needsInstall: an iPhone gives notifications only to an app on the Home
/// Screen, not to a page in the browser.
enum PushState { unsupported, needsInstall, off, on, blocked }

class PushNotifier extends AsyncNotifier<PushState> {
  @override
  Future<PushState> build() async {
    if (!OnlineConfig.accounts || ref.watch(accountProvider.select((a) => a?.id)) == null) {
      return PushState.unsupported;
    }
    final now = await device.state();
    if (now == PushState.on) {
      // Tell the database again: the address may have changed, or another
      // player uses this device now.
      final sub = await device.subscription();
      if (sub != null) await _save(sub).catchError((_) {});
    }
    return now;
  }

  /// Ask the player (the browser shows its own question) and switch on.
  Future<void> enable() async {
    if (!await device.ask()) {
      state = AsyncData(await device.state());
      return;
    }
    final res = await http.get(Uri.parse('${OnlineConfig.supabaseUrl}/functions/v1/notify/key'));
    if (res.statusCode != 200) throw StateError('notify key ${res.statusCode}');
    await _save(await device.subscribe((jsonDecode(res.body) as Map)['key'] as String));
    state = const AsyncData(PushState.on);
  }

  /// The player switched them off on this device.
  Future<void> disable() async {
    await forget();
    state = AsyncData(await device.state());
  }

  /// This device gets no more messages for this account.
  Future<void> forget() async {
    try {
      final sub = await device.subscription();
      if (sub == null) return;
      await Supabase.instance.client
          .rpc('forget_push_device', params: {'p_endpoint': sub.endpoint});
      await device.unsubscribe();
    } catch (e) {
      debugPrint('push: $e'); // signing out must work without internet too
    }
  }

  Future<void> _save(PushSubscription s) =>
      Supabase.instance.client.rpc('save_push_device', params: {
        'p_endpoint': s.endpoint,
        'p_p256dh': s.p256dh,
        'p_auth': s.auth,
        'p_lang': ref.read(pushLanguageProvider),
      });
}

class PushSubscription {
  final String endpoint, p256dh, auth;
  const PushSubscription(this.endpoint, this.p256dh, this.auth);
}

/// The language of the messages (set by the app from its own language).
final pushLanguageProvider = StateProvider<String>((_) => 'en');

final pushProvider = AsyncNotifierProvider<PushNotifier, PushState>(PushNotifier.new);

/// A message arrived while the app is open; the text is the page to open when
/// the player tapped on it ('friends'), or empty.
Stream<String> get pushArrived => device.arrived;
