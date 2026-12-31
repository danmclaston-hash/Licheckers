import 'dart:async';
import 'dart:convert';
import 'dart:js_interop';
import 'dart:js_interop_unsafe';

import 'package:web/web.dart' as web;

import 'push.dart';

bool get _supported =>
    globalContext.has('Notification') &&
    globalContext.has('PushManager') &&
    web.window.navigator.has('serviceWorker');

Future<PushState> state() async {
  if (!_supported) {
    final phone = RegExp('iPhone|iPad').hasMatch(web.window.navigator.userAgent);
    return phone ? PushState.needsInstall : PushState.unsupported;
  }
  if (web.Notification.permission == 'denied') return PushState.blocked;
  return await subscription() == null ? PushState.off : PushState.on;
}

Future<bool> ask() async =>
    (await web.Notification.requestPermission().toDart).toDart == 'granted';

Future<web.PushManager> _manager() async =>
    (await web.window.navigator.serviceWorker.ready.toDart).pushManager;

Future<PushSubscription?> subscription() async {
  final sub = await (await _manager()).getSubscription().toDart;
  return sub == null ? null : _read(sub);
}

Future<PushSubscription> subscribe(String key) async {
  final sub = await (await _manager())
      .subscribe(web.PushSubscriptionOptionsInit(
          userVisibleOnly: true, applicationServerKey: key.toJS))
      .toDart;
  return _read(sub);
}

Future<void> unsubscribe() async {
  final sub = await (await _manager()).getSubscription().toDart;
  await sub?.unsubscribe().toDart;
}

PushSubscription _read(web.PushSubscription s) {
  String key(String name) =>
      base64UrlEncode(s.getKey(name)!.toDart.asUint8List()).replaceAll('=', '');
  return PushSubscription(s.endpoint, key('p256dh'), key('auth'));
}

final StreamController<String> _arrived = StreamController.broadcast(onListen: _listen);
Stream<String> get arrived => _arrived.stream;

void _listen() {
  if (!_supported) return;
  // The service worker (web/sw.js) tells open pages about a message.
  web.window.navigator.serviceWorker.addEventListener(
      'message',
      ((web.MessageEvent e) {
        final data = e.data;
        if (data.isA<JSObject>() && (data as JSObject).has('notice')) {
          _arrived.add(data.getProperty<JSString?>('open'.toJS)?.toDart ?? '');
        }
      }).toJS);
}
