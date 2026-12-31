import 'push.dart';

// Android and iPhone apps need Firebase for this (docs/PLAN.md).
Future<PushState> state() async => PushState.unsupported;
Future<bool> ask() async => false;
Future<PushSubscription?> subscription() async => null;
Future<PushSubscription> subscribe(String key) => throw UnsupportedError('push');
Future<void> unsubscribe() async {}
Stream<String> get arrived => const Stream.empty();
