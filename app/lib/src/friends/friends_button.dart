import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../i18n.dart';
import '../online/account.dart';
import '../online/account_screen.dart';
import '../push/push.dart';
import 'friends_api.dart';
import 'friends_screen.dart';

/// "Friends" on the Play page, with the number of things that wait for you.
/// It keeps that number fresh: when a message arrives, when you come back to
/// the app, and every two minutes.
class FriendsButton extends ConsumerStatefulWidget {
  const FriendsButton({super.key});

  @override
  ConsumerState<FriendsButton> createState() => _FriendsButtonState();
}

class _FriendsButtonState extends ConsumerState<FriendsButton> {
  late final StreamSubscription<String> _push;
  late final Timer _timer;
  late final AppLifecycleListener _life;
  bool _here = true;

  @override
  void initState() {
    super.initState();
    _push = pushArrived.listen((open) {
      _refresh();
      if (open == 'friends') _open();
    });
    _timer = Timer.periodic(const Duration(minutes: 2), (_) {
      if (_here) _refresh();
    });
    _life = AppLifecycleListener(
      onResume: () {
        _here = true;
        _refresh();
      },
      onHide: () => _here = false,
    );
    // The app was opened by tapping a notification: ...?open=friends
    if (Uri.base.queryParameters['open'] == 'friends' && !_opened) {
      _opened = true;
      WidgetsBinding.instance.addPostFrameCallback((_) => _open());
    }
  }

  /// The address stays the same while the app runs: follow it only once.
  static bool _opened = false;

  void _refresh() {
    if (mounted && ref.read(accountProvider) != null) ref.invalidate(socialProvider);
  }

  void _open() {
    if (!mounted) return;
    final signedIn = ref.read(accountProvider) != null;
    Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => signedIn ? const FriendsScreen() : const SignInScreen()));
  }

  @override
  void dispose() {
    _push.cancel();
    _timer.cancel();
    _life.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    // The language of the notifications is the language of the app.
    final lang = Localizations.localeOf(context).languageCode;
    if (ref.read(pushLanguageProvider) != lang) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        ref.read(pushLanguageProvider.notifier).state = lang;
        ref.invalidate(pushProvider);
      });
    }
    ref.listen(pushProvider, (_, _) {}); // registers this device again
    final n = ref.watch(socialProvider).valueOrNull?.waiting(DateTime.now()) ?? 0;
    return OutlinedButton.icon(
      onPressed: _open,
      icon: Badge(
          isLabelVisible: n > 0, label: Text('$n'), child: const Icon(Icons.group_outlined)),
      label: Text(l.friends, overflow: TextOverflow.ellipsis),
    );
  }
}
