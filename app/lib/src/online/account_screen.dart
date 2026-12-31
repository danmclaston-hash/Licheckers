import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../i18n.dart';
import '../settings_pages/parts.dart';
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
        clipBehavior: Clip.antiAlias,
        child: SettingsRow(
            icon: Icons.cloud_off_outlined, title: l.account, sub: l.accountsOff),
      );
    }
    final a = ref.watch(accountProvider);
    void open() => Navigator.of(context).push(MaterialPageRoute<void>(
        builder: (_) => a == null ? const SignInScreen() : const ProfileScreen()));
    return Card(
      clipBehavior: Clip.antiAlias,
      child: a == null
          ? SettingsRow(icon: Icons.person_outline, title: l.signIn, sub: l.signInWhy, onTap: open)
          : ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 6),
              leading: _Initial(a.username),
              title: Text(a.username, style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text(a.email, maxLines: 1, overflow: TextOverflow.ellipsis),
              trailing: const Icon(Icons.chevron_right),
              onTap: open,
            ),
    );
  }
}

/// The player's first letter in a circle.
class _Initial extends StatelessWidget {
  final String name;
  final double radius;
  const _Initial(this.name, {this.radius = 21});

  @override
  Widget build(BuildContext context) {
    final s = Theme.of(context).colorScheme;
    return CircleAvatar(
      radius: radius,
      backgroundColor: s.primary,
      foregroundColor: s.onPrimary,
      child: Text(name.isEmpty ? '?' : name[0].toUpperCase(),
          style: TextStyle(fontWeight: FontWeight.w800, fontSize: radius * .9)),
    );
  }
}

/// "Continue with Google", drawn by Google's rules for this button: its own
/// logo at 18 px and fixed colours, one set for light and one for dark. The
/// app's colour themes must not change it.
/// https://developers.google.com/identity/branding-guidelines
class GoogleButton extends StatelessWidget {
  final VoidCallback? onPressed;
  const GoogleButton({super.key, required this.onPressed});

  @override
  Widget build(BuildContext context) {
    final (fill, line, text) = Theme.of(context).brightness == Brightness.light
        ? (const Color(0xFFFFFFFF), const Color(0xFF747775), const Color(0xFF1F1F1F))
        : (const Color(0xFF131314), const Color(0xFF8E918F), const Color(0xFFE3E3E3));
    return OutlinedButton.icon(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        backgroundColor: fill,
        foregroundColor: text,
        side: BorderSide(color: line),
      ),
      icon: const Image(image: AssetImage('assets/google/g.png'), width: 18, height: 18),
      label: Text(context.l.continueGoogle),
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
  bool _busy = false, _show = false;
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
    // Google sign-in finishes outside this page: close it when it is done.
    ref.listen(accountProvider, (before, now) {
      if (before == null && now != null && !_busy) Navigator.maybePop(context);
    });
    final google = ref.watch(googleReadyProvider).valueOrNull ?? false;
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: AutofillGroup(
              child: ListView(padding: const EdgeInsets.fromLTRB(20, 0, 20, 32), children: [
                const Center(
                  child: Image(
                      image: AssetImage('assets/logo/logo.webp'), width: 132, height: 132),
                ),
                Text(_newAccount ? l.createAccount : l.welcomeBack,
                    textAlign: TextAlign.center, style: t.textTheme.headlineSmall),
                const SizedBox(height: 6),
                Text(l.signInWhy,
                    textAlign: TextAlign.center,
                    style: t.textTheme.bodyMedium
                        ?.copyWith(color: t.colorScheme.onSurfaceVariant)),
                const SizedBox(height: 20),
                if (google) ...[
                  GoogleButton(onPressed: _busy ? null : _google),
                  const SizedBox(height: 16),
                  Row(children: [
                    const Expanded(child: Divider()),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 12),
                      child: Text(l.orWithEmail, style: t.textTheme.bodySmall),
                    ),
                    const Expanded(child: Divider()),
                  ]),
                  const SizedBox(height: 16),
                ],
                if (_newAccount) ...[
                  TextField(
                    controller: _username,
                    autofillHints: const [AutofillHints.newUsername],
                    textInputAction: TextInputAction.next,
                    decoration: InputDecoration(
                        labelText: l.username,
                        helperText: l.usernameRule,
                        helperMaxLines: 2,
                        prefixIcon: const Icon(Icons.person_outline)),
                  ),
                  const SizedBox(height: 12),
                ],
                TextField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  textInputAction: TextInputAction.next,
                  decoration: InputDecoration(
                      labelText: l.email, prefixIcon: const Icon(Icons.mail_outline)),
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: _password,
                  obscureText: !_show,
                  autofillHints: [
                    _newAccount ? AutofillHints.newPassword : AutofillHints.password
                  ],
                  decoration: InputDecoration(
                    labelText: l.password,
                    prefixIcon: const Icon(Icons.lock_outline),
                    suffixIcon: IconButton(
                      tooltip: l.showPassword,
                      icon: Icon(_show ? Icons.visibility_off_outlined : Icons.visibility_outlined),
                      onPressed: () => setState(() => _show = !_show),
                    ),
                  ),
                  onSubmitted: (_) => _go(),
                ),
                if (!_newAccount)
                  Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: TextButton(onPressed: _busy ? null : _forgot, child: Text(l.forgotPassword)),
                  )
                else
                  const SizedBox(height: 16),
                if (_error != null)
                  SettingsNote(icon: Icons.error_outline, text: _error!, danger: true),
                if (_info != null) SettingsNote(icon: Icons.mark_email_read_outlined, text: _info!),
                FilledButton(
                  onPressed: _busy ? null : _go,
                  child: _busy
                      ? const SizedBox(
                          width: 20, height: 20, child: CircularProgressIndicator(strokeWidth: 2))
                      : Text(_newAccount ? l.createAccount : l.signIn),
                ),
                const SizedBox(height: 8),
                TextButton(
                  onPressed: () => setState(() {
                    _newAccount = !_newAccount;
                    _error = _info = null;
                  }),
                  child: Text(_newAccount ? l.haveAccount : l.noAccount),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }

  Future<void> _google() async {
    try {
      await ref.read(accountProvider.notifier).signInWithGoogle();
    } catch (_) {
      if (mounted) setState(() => _error = context.l.errGeneric);
    }
  }

  Future<void> _forgot() async {
    final l = context.l;
    if (!_email.text.contains('@')) {
      setState(() => _error = l.typeEmailFirst);
      return;
    }
    try {
      await ref.read(accountProvider.notifier).resetPassword(_email.text);
      if (mounted) setState(() => _info = l.resetSent);
    } catch (_) {
      if (mounted) setState(() => _error = l.errGeneric);
    }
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
      appBar: AppBar(title: Text(l.account)),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: ListView(padding: const EdgeInsets.all(16), children: [
            if (a.deleteAfter != null) const KeepAccountNote(),
            Center(child: _Initial(a.username, radius: 38)),
            const SizedBox(height: 10),
            Text(a.username, textAlign: TextAlign.center, style: t.textTheme.headlineSmall),
            Text(a.email,
                textAlign: TextAlign.center,
                style: t.textTheme.bodySmall?.copyWith(color: t.colorScheme.onSurfaceVariant)),
            const SizedBox(height: 10),
            Text.rich(
              TextSpan(children: [
                WidgetSpan(
                    alignment: PlaceholderAlignment.middle,
                    child: Icon(Icons.cloud_done_outlined, size: 16, color: t.colorScheme.primary)),
                TextSpan(text: '  ${l.savedInAccount}'),
              ]),
              textAlign: TextAlign.center,
              style: t.textTheme.bodySmall,
            ),
            const SizedBox(height: 20),
            SettingsGroup(children: [
              SettingsRow(
                icon: Icons.account_balance_wallet_outlined,
                title: l.wallet,
                sub: bal.maybeWhen(data: ugx, orElse: () => '…'),
                onTap: () => Navigator.of(context)
                    .push(MaterialPageRoute<void>(builder: (_) => const WalletScreen())),
              ),
              SettingsRow(
                icon: Icons.edit_outlined,
                title: l.changeUsername,
                onTap: () => _rename(context, ref, a.username),
              ),
              SettingsRow(
                icon: Icons.logout,
                title: l.signOut,
                sub: l.signOutKeeps,
                onTap: () => _signOut(context, ref, a.username),
              ),
            ]),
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
          ]),
        ),
      ),
    );
  }

  /// Ask first, in the app's own style, then go back to the main page.
  Future<void> _signOut(BuildContext context, WidgetRef ref, String name) async {
    final l = context.l;
    final yes = await showModalBottomSheet<bool>(
      context: context,
      constraints: const BoxConstraints(maxWidth: 480),
      builder: (c) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(20, 4, 20, 20),
          child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.signOutAsk(name),
                    textAlign: TextAlign.center, style: Theme.of(c).textTheme.titleLarge),
                const SizedBox(height: 8),
                Text(l.signOutKeeps, textAlign: TextAlign.center),
                const SizedBox(height: 20),
                FilledButton.icon(
                  onPressed: () => Navigator.pop(c, true),
                  icon: const Icon(Icons.logout),
                  label: Text(l.signOut),
                ),
                const SizedBox(height: 8),
                TextButton(onPressed: () => Navigator.pop(c, false), child: Text(l.cancel)),
              ]),
        ),
      ),
    );
    if (yes != true) return;
    await ref.read(accountProvider.notifier).signOut();
    if (context.mounted) Navigator.of(context).popUntil((r) => r.isFirst);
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

/// "Your account will be deleted on ...": with a button to keep it.
class KeepAccountNote extends ConsumerWidget {
  const KeepAccountNote({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final at = ref.watch(accountProvider)?.deleteAfter;
    if (at == null) return const SizedBox.shrink();
    final l = context.l;
    return SettingsNote(
      icon: Icons.schedule,
      danger: true,
      text: l.deleteOn(MaterialLocalizations.of(context).formatMediumDate(at)),
      action: FilledButton(
        onPressed: () async {
          final say = ScaffoldMessenger.of(context);
          try {
            await ref.read(accountProvider.notifier).keepAccount();
            say.showSnackBar(SnackBar(content: Text(l.accountKept)));
          } catch (_) {
            say.showSnackBar(SnackBar(content: Text(l.errGeneric)));
          }
        },
        child: Text(l.keepAccount),
      ),
    );
  }
}

/// Delete my account: what goes, what stays, and typing your own name so it
/// never happens by accident.
class DeleteAccountScreen extends ConsumerStatefulWidget {
  const DeleteAccountScreen({super.key});

  @override
  ConsumerState<DeleteAccountScreen> createState() => _DeleteAccountScreenState();
}

class _DeleteAccountScreenState extends ConsumerState<DeleteAccountScreen> {
  final _name = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _delete() async {
    final l = context.l;
    final say = ScaffoldMessenger.of(context);
    final nav = Navigator.of(context);
    final dates = MaterialLocalizations.of(context);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final at = await ref.read(accountProvider.notifier).requestDeletion();
      nav.popUntil((r) => r.isFirst);
      say.showSnackBar(SnackBar(
          duration: const Duration(seconds: 8),
          content: Text(l.deleteScheduled(dates.formatMediumDate(at)))));
    } on PostgrestException catch (e) {
      _error = deletionProblem(l, e);
    } catch (_) {
      _error = l.errGeneric;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final a = ref.watch(accountProvider);
    if (a == null) return const Scaffold();
    final s = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(l.deleteAccount)),
      body: SafeArea(
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(padding: const EdgeInsets.fromLTRB(16, 8, 16, 32), children: [
              if (a.deleteAfter != null)
                const KeepAccountNote()
              else ...[
                SettingsGroup(children: [
                  SettingsRow(
                      icon: Icons.schedule, title: l.deleteStep1, sub: l.deleteStep1Sub),
                  SettingsRow(
                      icon: Icons.person_off_outlined, title: l.deleteStep2, sub: l.deleteStep2Sub),
                  SettingsRow(
                      icon: Icons.receipt_long_outlined,
                      title: l.deleteStep3,
                      sub: l.deleteStep3Sub),
                ]),
                Text(l.deleteTypeName(a.username)),
                const SizedBox(height: 10),
                TextField(
                  controller: _name,
                  autocorrect: false,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(labelText: l.username),
                ),
                const SizedBox(height: 16),
                if (_error != null)
                  SettingsNote(icon: Icons.error_outline, text: _error!, danger: true),
                FilledButton.icon(
                  style: FilledButton.styleFrom(
                      backgroundColor: s.error, foregroundColor: s.onError),
                  onPressed: _busy || _name.text.trim().toLowerCase() != a.username.toLowerCase()
                      ? null
                      : _delete,
                  icon: const Icon(Icons.delete_outline),
                  label: Text(l.deleteConfirm),
                ),
              ],
            ]),
          ),
        ),
      ),
    );
  }
}

/// Why the database said no, in the player's language.
String deletionProblem(L l, PostgrestException e) => switch (e.message) {
      final m when m.contains('withdraw your money') => l.deleteHasMoney,
      final m when m.contains('payment is still') => l.deletePending,
      final m when m.contains('cancel your tournaments') => l.deleteHosting,
      final m when m.contains('leave your tournaments') => l.deleteEntered,
      _ => e.code == 'PGRST202' ? l.deleteNotReady : l.errGeneric,
    };
