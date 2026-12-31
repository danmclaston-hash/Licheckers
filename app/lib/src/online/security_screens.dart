import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart' show AuthException;

import '../i18n.dart';
import '../settings_pages/parts.dart';
import 'account.dart';

/// One small form: some fields, a note about what went wrong, one button.
class _Form extends StatelessWidget {
  final String title;
  final String? intro, error, done;
  final List<Widget> fields;
  final String action;
  final VoidCallback? onAction;
  final Widget? below;
  final bool back;
  const _Form({
    required this.title,
    this.intro,
    this.error,
    this.done,
    required this.fields,
    required this.action,
    required this.onAction,
    this.below,
    this.back = true,
  });

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: Text(title), automaticallyImplyLeading: back),
        body: SafeArea(
          child: Align(
            alignment: Alignment.topCenter,
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: AutofillGroup(
                child: ListView(padding: const EdgeInsets.fromLTRB(20, 12, 20, 32), children: [
                  if (intro != null) ...[Text(intro!), const SizedBox(height: 16)],
                  for (final f in fields) ...[f, const SizedBox(height: 12)],
                  if (error != null)
                    SettingsNote(icon: Icons.error_outline, text: error!, danger: true),
                  if (done != null)
                    SettingsNote(icon: Icons.mark_email_read_outlined, text: done!),
                  FilledButton(onPressed: onAction, child: Text(action)),
                  ?below,
                ]),
              ),
            ),
          ),
        ),
      );
}

/// A password field with an eye to look at it.
class PasswordField extends StatefulWidget {
  final TextEditingController controller;
  final String label;
  final String? helper;
  final bool isNew;
  final VoidCallback? onSubmitted;
  const PasswordField(
      {super.key,
      required this.controller,
      required this.label,
      this.helper,
      this.isNew = false,
      this.onSubmitted});

  @override
  State<PasswordField> createState() => _PasswordFieldState();
}

class _PasswordFieldState extends State<PasswordField> {
  bool _show = false;

  @override
  Widget build(BuildContext context) => TextField(
        controller: widget.controller,
        obscureText: !_show,
        autofillHints: [widget.isNew ? AutofillHints.newPassword : AutofillHints.password],
        onSubmitted: (_) => widget.onSubmitted?.call(),
        decoration: InputDecoration(
          labelText: widget.label,
          helperText: widget.helper,
          prefixIcon: const Icon(Icons.lock_outline),
          suffixIcon: IconButton(
            tooltip: context.l.showPassword,
            icon: Icon(_show ? Icons.visibility_off_outlined : Icons.visibility_outlined),
            onPressed: () => setState(() => _show = !_show),
          ),
        ),
      );
}

/// Change my password, or choose the first one. With [fromEmail] the player
/// came by the link in the "forgot password" email and does not know the old
/// one.
class ChangePasswordScreen extends ConsumerStatefulWidget {
  final bool fromEmail;
  const ChangePasswordScreen({super.key, this.fromEmail = false});

  @override
  ConsumerState<ChangePasswordScreen> createState() => _ChangePasswordScreenState();
}

class _ChangePasswordScreenState extends ConsumerState<ChangePasswordScreen> {
  final _current = TextEditingController(), _next = TextEditingController();
  bool _busy = false;
  String? _error;

  bool get _asksCurrent =>
      !widget.fromEmail && (ref.read(accountProvider)?.hasPassword ?? true);

  @override
  void dispose() {
    _current.dispose();
    _next.dispose();
    super.dispose();
  }

  void _close() => widget.fromEmail
      ? ref.read(newPasswordProvider.notifier).state = false
      : Navigator.of(context).pop();

  Future<void> _save() async {
    final l = context.l;
    final say = ScaffoldMessenger.of(context);
    if (_next.text.length < 8) return setState(() => _error = l.passwordRule);
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref
          .read(accountProvider.notifier)
          .changePassword(_asksCurrent ? _current.text : null, _next.text);
      say.showSnackBar(SnackBar(content: Text(l.passwordChanged)));
      if (mounted) _close();
    } on WrongPassword {
      _error = l.wrongPassword;
    } on AuthException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = l.errGeneric;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return _Form(
      title: _asksCurrent ? l.changePassword : l.setPassword,
      intro: widget.fromEmail ? l.newPasswordWhy : null,
      back: !widget.fromEmail,
      error: _error,
      fields: [
        if (_asksCurrent) PasswordField(controller: _current, label: l.currentPassword),
        PasswordField(
            controller: _next,
            label: l.newPassword,
            helper: l.passwordRule,
            isNew: true,
            onSubmitted: _busy ? null : _save),
      ],
      action: l.save,
      onAction: _busy ? null : _save,
      below: widget.fromEmail ? TextButton(onPressed: _close, child: Text(l.notNow)) : null,
    );
  }
}

/// A new email address. It counts only after the link in an email.
class ChangeEmailScreen extends ConsumerStatefulWidget {
  const ChangeEmailScreen({super.key});

  @override
  ConsumerState<ChangeEmailScreen> createState() => _ChangeEmailScreenState();
}

class _ChangeEmailScreenState extends ConsumerState<ChangeEmailScreen> {
  final _email = TextEditingController(), _password = TextEditingController();
  bool _busy = false;
  String? _error, _done;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final l = context.l;
    final email = _email.text.trim();
    if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(email)) {
      return setState(() => _error = l.typeEmailFirst);
    }
    setState(() {
      _busy = true;
      _error = _done = null;
    });
    try {
      final now = await ref.read(accountProvider.notifier).changeEmail(_password.text, email);
      _done = now ? l.emailChanged(email) : l.emailSent(email);
    } on WrongPassword {
      _error = l.wrongPassword;
    } on AuthException catch (e) {
      _error = e.message;
    } catch (_) {
      _error = l.errGeneric;
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return _Form(
      title: l.changeEmail,
      error: _error,
      done: _done,
      fields: [
        TextField(
          controller: _email,
          keyboardType: TextInputType.emailAddress,
          autofillHints: const [AutofillHints.email],
          decoration: InputDecoration(
              labelText: l.newEmail, prefixIcon: const Icon(Icons.mail_outline)),
        ),
        PasswordField(
            controller: _password,
            label: l.currentPassword,
            onSubmitted: _busy ? null : _save),
      ],
      action: l.save,
      onAction: _busy || _done != null ? null : _save,
    );
  }
}
