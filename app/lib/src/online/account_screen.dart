import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../avatar.dart';
import '../i18n.dart';
import '../settings_pages/parts.dart';
import 'account.dart';
import 'config.dart';
import 'profile_screen.dart';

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
              leading: Avatar(a.username, path: a.avatar, radius: 21),
              title: Text(a.username, style: const TextStyle(fontWeight: FontWeight.w800)),
              subtitle: Text(a.email, maxLines: 1, overflow: TextOverflow.ellipsis),
              trailing: const Icon(Icons.chevron_right),
              onTap: open,
            ),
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

  /// Show the fields for an email and a password.
  bool _fields = false;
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
      setState(() => _error = e.code == 'invalid_credentials' ? l.wrongSignIn : e.message);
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
    final emails = ref.watch(emailsReadyProvider);
    final fields = emails || _fields || !google;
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
                  if (!emails) ...[
                    Text(l.newWithGoogle, textAlign: TextAlign.center, style: t.textTheme.bodySmall),
                    const SizedBox(height: 8),
                  ],
                  if (!fields)
                    TextButton(
                        onPressed: () => setState(() => _fields = true),
                        child: Text(l.signInPassword)),
                  if (fields)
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
                if (fields) ...[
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
                  if (!_newAccount && emails)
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
                  if (emails)
                    TextButton(
                    onPressed: () => setState(() {
                      _newAccount = !_newAccount;
                      _error = _info = null;
                    }),
                    child: Text(_newAccount ? l.haveAccount : l.noAccount),
                  ),
                ],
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
