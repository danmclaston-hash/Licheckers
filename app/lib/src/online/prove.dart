import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import '../i18n.dart';
import '../settings.dart' show prefsProvider;
import '../settings_pages/parts.dart';
import 'account.dart';
import 'account_screen.dart' show GoogleButton;
import 'security_screens.dart' show PasswordField;

/// On the web Google takes the whole page. After it we tell the player to
/// do it once more (see opener.dart).
const proofPendingKey = 'online.proof';

/// The database wants to see that it is really this player (security.sql).
bool needsProof(Object e) => e is PostgrestException && e.message.contains('prove it is you');

/// Does [f]. When the database asks for it, the player first shows who they
/// are, and then [f] runs again. Null: the player did not want to.
Future<T?> withProof<T>(BuildContext context, WidgetRef ref, Future<T> Function() f) async {
  try {
    return await f();
  } catch (e) {
    if (!needsProof(e) || !context.mounted || !await proveItsMe(context, ref)) {
      if (needsProof(e)) return null;
      rethrow;
    }
  }
  return f();
}

/// "Is it you?": the password, or Google again.
Future<bool> proveItsMe(BuildContext context, WidgetRef ref) async =>
    await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 480),
      builder: (_) => const _ProofSheet(),
    ) ??
    false;

class _ProofSheet extends ConsumerStatefulWidget {
  const _ProofSheet();

  @override
  ConsumerState<_ProofSheet> createState() => _ProofSheetState();
}

class _ProofSheetState extends ConsumerState<_ProofSheet> {
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _password.dispose();
    super.dispose();
  }

  Future<void> _try(Future<void> Function() f, {bool leaves = false}) async {
    final l = context.l, email = ref.read(accountProvider)?.email ?? '';
    setState(() {
      _busy = !leaves; // coming back without an answer must not lock the sheet
      _error = null;
    });
    try {
      await f();
      if (mounted) Navigator.pop(context, true);
      return;
    } on WrongPassword {
      _error = l.wrongPassword;
    } on OtherAccount {
      _error = l.proveOther(email);
    } catch (_) {
      _error = l.errGeneric;
    }
    if (mounted) setState(() => _busy = false);
  }

  Future<void> _google() async {
    if (kIsWeb) await ref.read(prefsProvider).setBool(proofPendingKey, true);
    await ref.read(accountProvider.notifier).proveWithGoogle();
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final password = ref.watch(mySecurityProvider).valueOrNull?.password ?? false;
    final google = ref.watch(googleReadyProvider).valueOrNull ?? false;
    void go() => _try(() => ref.read(accountProvider.notifier).provePassword(_password.text));
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 4, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
        child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Text(l.proveTitle, textAlign: TextAlign.center, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 8),
          Text(l.proveWhy, textAlign: TextAlign.center),
          const SizedBox(height: 20),
          if (_error != null) SettingsNote(icon: Icons.error_outline, text: _error!, danger: true),
          if (password) ...[
            PasswordField(
                controller: _password, label: l.currentPassword, onSubmitted: _busy ? null : go),
            const SizedBox(height: 12),
            FilledButton(onPressed: _busy ? null : go, child: Text(l.next)),
            const SizedBox(height: 12),
          ],
          if (google) GoogleButton(onPressed: _busy ? null : () => _try(_google, leaves: true)),
        ]),
      ),
    );
  }
}
