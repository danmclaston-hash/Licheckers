import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../i18n.dart';
import '../tournament/tournament_rules.dart' show ugx;
import 'account.dart';
import 'config.dart';
import 'wallet.dart';

/// A player's ratings, one per game and speed ("international/blitz").
final myRatingsProvider = FutureProvider.autoDispose<Map<String, (int, bool)>>((ref) async {
  final a = ref.watch(accountProvider);
  if (a == null || !OnlineConfig.accounts) return const {};
  final rows = await Supabase.instance.client
      .from('ratings')
      .select('perf,rating,deviation')
      .eq('user_id', a.id);
  return {
    for (final r in rows)
      r['perf'] as String: ((r['rating'] as num).round(), (r['deviation'] as num) > 110)
  };
});

/// The account entry in Settings: sign in, or your name, wallet and ratings.
class AccountCard extends ConsumerWidget {
  const AccountCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    if (!OnlineConfig.accounts) {
      return Card(
        child: ListTile(
          leading: const Icon(Icons.cloud_off_outlined),
          title: Text(l.account),
          subtitle: Text(l.accountsOff),
        ),
      );
    }
    final a = ref.watch(accountProvider);
    return Card(
      child: ListTile(
        leading: CircleAvatar(child: Text(a == null ? '?' : a.username[0].toUpperCase())),
        title: Text(a?.username ?? l.signIn),
        subtitle: Text(a == null ? l.signInWhy : a.email),
        trailing: const Icon(Icons.chevron_right),
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => a == null ? const SignInScreen() : const ProfileScreen())),
      ),
    );
  }
}

class SignInScreen extends ConsumerStatefulWidget {
  const SignInScreen({super.key});

  @override
  ConsumerState<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends ConsumerState<SignInScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _username = TextEditingController();
  bool _newAccount = false;
  bool _busy = false;
  String? _error, _info;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _username.dispose();
    super.dispose();
  }

  Future<void> _go() async {
    final l = context.l;
    final n = ref.read(accountProvider.notifier);
    setState(() {
      _error = null;
      _info = null;
    });
    if (_newAccount && !validUsername(_username.text)) {
      setState(() => _error = l.usernameRule);
      return;
    }
    if (_password.text.length < 8) {
      setState(() => _error = l.passwordRule);
      return;
    }
    setState(() => _busy = true);
    try {
      if (_newAccount) {
        await n.signUp(_email.text, _password.text, _username.text);
      } else {
        await n.signIn(_email.text, _password.text);
      }
      if (!mounted) return;
      if (ref.read(accountProvider) != null) {
        Navigator.pop(context);
      } else {
        setState(() => _info = l.checkEmail);
      }
    } on AuthException catch (e) {
      setState(() => _error = e.message);
    } catch (_) {
      setState(() => _error = l.errGeneric);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final t = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(_newAccount ? l.createAccount : l.signIn)),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 440),
          child: AutofillGroup(
            child: ListView(padding: const EdgeInsets.all(16), children: [
              Text(l.signInWhy, style: t.textTheme.bodyMedium),
              const SizedBox(height: 16),
              if (_newAccount) ...[
                TextField(
                  controller: _username,
                  autofillHints: const [AutofillHints.newUsername],
                  decoration: InputDecoration(
                      labelText: l.username, helperText: l.usernameRule,
                      border: const OutlineInputBorder()),
                ),
                const SizedBox(height: 12),
              ],
              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                decoration: InputDecoration(labelText: l.email, border: const OutlineInputBorder()),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _password,
                obscureText: true,
                autofillHints: [_newAccount ? AutofillHints.newPassword : AutofillHints.password],
                decoration: InputDecoration(labelText: l.password, border: const OutlineInputBorder()),
                onSubmitted: (_) => _go(),
              ),
              if (_error != null)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: Text(_error!, style: TextStyle(color: t.colorScheme.error)),
                ),
              if (_info != null)
                Padding(padding: const EdgeInsets.only(top: 8), child: Text(_info!)),
              const SizedBox(height: 16),
              FilledButton(
                onPressed: _busy ? null : _go,
                child: Text(_newAccount ? l.createAccount : l.signIn),
              ),
              if (OnlineConfig.googleSignIn) ...[
                const SizedBox(height: 8),
                OutlinedButton.icon(
                  onPressed: () => ref.read(accountProvider.notifier).signInWithGoogle(),
                  icon: const Icon(Icons.g_mobiledata),
                  label: Text(l.signInGoogle),
                ),
              ],
              const SizedBox(height: 8),
              TextButton(
                onPressed: () => setState(() => _newAccount = !_newAccount),
                child: Text(_newAccount ? l.haveAccount : l.noAccount),
              ),
              if (!_newAccount)
                TextButton(
                  onPressed: () async {
                    if (!_email.text.contains('@')) {
                      setState(() => _error = l.email);
                      return;
                    }
                    await ref.read(accountProvider.notifier).resetPassword(_email.text);
                    if (mounted) setState(() => _info = l.resetSent);
                  },
                  child: Text(l.forgotPassword),
                ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Your name, ratings, wallet and sign out.
class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final t = Theme.of(context);
    final a = ref.watch(accountProvider);
    if (a == null) return const SignInScreen();
    final ratings = ref.watch(myRatingsProvider);
    final bal = ref.watch(balanceProvider);
    return Scaffold(
      appBar: AppBar(title: Text(a.username)),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(padding: const EdgeInsets.all(16), children: [
            Card(
              child: ListTile(
                leading: const Icon(Icons.account_balance_wallet_outlined),
                title: Text(l.wallet),
                subtitle: Text(bal.maybeWhen(data: ugx, orElse: () => '…')),
                trailing: const Icon(Icons.chevron_right),
                onTap: () => Navigator.of(context)
                    .push(MaterialPageRoute<void>(builder: (_) => const WalletScreen())),
              ),
            ),
            Card(
              child: ListTile(
                leading: const Icon(Icons.edit_outlined),
                title: Text(l.changeUsername),
                onTap: () => _rename(context, ref, a.username),
              ),
            ),
            const SizedBox(height: 12),
            Text(l.ratings, style: t.textTheme.titleMedium),
            const SizedBox(height: 6),
            ratings.when(
              loading: () => const LinearProgressIndicator(),
              error: (_, _) => Text(l.errGeneric),
              data: (r) => r.isEmpty
                  ? Text(l.noRatingsYet, style: t.textTheme.bodySmall)
                  : Column(children: [
                      for (final e in r.entries)
                        ListTile(
                          dense: true,
                          title: Text(_perfName(l, e.key)),
                          trailing: Text(e.value.$2 ? '${e.value.$1}?' : '${e.value.$1}',
                              style: const TextStyle(fontWeight: FontWeight.w700)),
                        ),
                    ]),
            ),
            const SizedBox(height: 24),
            OutlinedButton.icon(
              onPressed: () async {
                await ref.read(accountProvider.notifier).signOut();
                if (context.mounted) Navigator.pop(context);
              },
              icon: const Icon(Icons.logout),
              label: Text(l.signOut),
            ),
          ]),
        ),
      ),
    );
  }

  static String _perfName(L l, String perf) {
    final p = perf.split('/');
    if (p.length != 2) return perf;
    final speed = switch (p[1]) {
      'bullet' => l.clock_bullet,
      'blitz' => l.clock_blitz,
      'rapid' => l.clock_rapid,
      _ => l.clock_classic,
    };
    return '${variantName(l, p[0])} · $speed';
  }

  Future<void> _rename(BuildContext context, WidgetRef ref, String now) async {
    final l = context.l;
    final ctl = TextEditingController(text: now);
    final v = await showDialog<String>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(l.changeUsername),
        content: TextField(
          controller: ctl,
          decoration: InputDecoration(helperText: l.usernameRule),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(d, ctl.text), child: Text(l.save)),
        ],
      ),
    );
    if (v == null || !context.mounted) return;
    if (!validUsername(v)) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.usernameRule)));
      return;
    }
    try {
      await ref.read(accountProvider.notifier).rename(v);
    } catch (_) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(l.usernameTaken)));
      }
    }
  }
}
