import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../i18n.dart';
import '../settings_pages/parts.dart';
import '../tournament/tournament_rules.dart' show ugx;
import 'mobile_money_field.dart';
import 'prove.dart';
import 'wallet_api.dart';

export 'wallet_api.dart';

/// The wallet: balance, add money, take money out, history.
class WalletScreen extends ConsumerWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final t = Theme.of(context);
    final bal = ref.watch(balanceProvider);
    final hist = ref.watch(historyProvider);
    final test = ref.watch(walletOptionsProvider).valueOrNull?.test ?? false;
    return Scaffold(
      appBar: AppBar(title: Text(l.wallet)),
      body: RefreshIndicator(
        onRefresh: () async {
          ref.invalidate(balanceProvider);
          ref.invalidate(historyProvider);
        },
        child: Align(
          alignment: Alignment.topCenter,
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 560),
            child: ListView(padding: const EdgeInsets.all(16), children: [
              if (test) SettingsNote(icon: Icons.science_outlined, text: l.testModeNote),
              Card(
                color: t.colorScheme.primaryContainer,
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(children: [
                    Text(l.balance, style: t.textTheme.titleSmall),
                    const SizedBox(height: 6),
                    bal.when(
                      data: (b) => Text(ugx(b),
                          style: t.textTheme.headlineMedium?.copyWith(fontWeight: FontWeight.w800)),
                      loading: () => const CircularProgressIndicator(),
                      error: (_, _) => Text(l.errGeneric),
                    ),
                  ]),
                ),
              ),
              const SizedBox(height: 12),
              Row(children: [
                Expanded(
                  child: FilledButton.icon(
                    onPressed: () => _open(context, ref, const _DepositSheet()),
                    icon: const Icon(Icons.add),
                    label: Text(l.addMoney, overflow: TextOverflow.ellipsis),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: () => _open(context, ref, const _WithdrawSheet()),
                    icon: const Icon(Icons.arrow_outward),
                    label: Text(l.takeOut, overflow: TextOverflow.ellipsis),
                  ),
                ),
              ]),
              const SizedBox(height: 8),
              TextButton.icon(
                onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(builder: (_) => const PayoutDetailsScreen())),
                icon: const Icon(Icons.badge_outlined),
                label: Text(l.payoutDetails),
              ),
              const SizedBox(height: 12),
              Text(l.history, style: t.textTheme.titleMedium),
              const SizedBox(height: 6),
              hist.when(
                loading: () => const Center(child: CircularProgressIndicator()),
                error: (_, _) => Text(l.errGeneric),
                data: (lines) => lines.isEmpty
                    ? Text(l.noHistory, style: t.textTheme.bodySmall)
                    : Column(children: [
                        for (final h in lines)
                          ListTile(
                            dense: true,
                            contentPadding: EdgeInsets.zero,
                            title: Text(ledgerKind(l, h.kind)),
                            subtitle: Text(MaterialLocalizations.of(context).formatShortDate(h.at)),
                            trailing: Text(
                              '${h.amount > 0 ? '+' : '−'}${ugx(h.amount.abs())}',
                              style: TextStyle(
                                  fontWeight: FontWeight.w700,
                                  color: h.amount > 0 ? const Color(0xFF2E9E52) : t.colorScheme.error),
                            ),
                          ),
                      ]),
              ),
              const SizedBox(height: 16),
              Text(l.walletSafety, style: t.textTheme.bodySmall),
            ]),
          ),
        ),
      ),
    );
  }

  Future<void> _open(BuildContext context, WidgetRef ref, Widget sheet) async {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      constraints: const BoxConstraints(maxWidth: 560),
      builder: (_) => sheet,
    );
    ref.invalidate(balanceProvider);
    ref.invalidate(historyProvider);
  }
}

/// What both sheets share: a form, then waiting for the network's answer.
abstract class _MoneySheetState<T extends ConsumerStatefulWidget> extends ConsumerState<T> {
  final amount = TextEditingController();
  String? _waitingFor, _error;
  bool _busy = false;
  String _key = WalletApi.newKey();
  Timer? _poll;

  @override
  void dispose() {
    _poll?.cancel();
    amount.dispose();
    super.dispose();
  }

  int? get typedAmount => int.tryParse(amount.text.replaceAll(RegExp(r'\D'), ''));

  /// Send the request, then ask every few seconds until it is settled.
  Future<void> go(Future<String> Function(String key) send) async {
    final l = context.l;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      final id = await send(_key);
      _key = WalletApi.newKey(); // the next try is a new payment
      if (!mounted) return;
      setState(() => _waitingFor = id);
      var tries = 0;
      _poll = Timer.periodic(const Duration(seconds: 3), (t) async {
        tries++;
        final s = await ref.read(walletApiProvider).status(id).catchError((_) => 'pending');
        if (!mounted || !t.isActive) return;
        if (s == 'success') {
          t.cancel();
          Navigator.pop(context);
        } else if (s == 'failed' || tries > 60) {
          t.cancel();
          setState(() {
            _waitingFor = null;
            _error = s == 'failed' ? l.paymentFailed : l.paymentSlow;
          });
        }
      });
    } catch (e) {
      if (mounted) setState(() => _error = paymentError(l, e));
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  /// The sheet: [title], then the form or the waiting picture.
  Widget sheet(String title, (String, String) waiting, List<Widget> Function(WalletOptions) form) {
    final l = context.l;
    final t = Theme.of(context);
    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
        child: _waitingFor != null
            ? Column(mainAxisSize: MainAxisSize.min, children: [
                const SizedBox(height: 12),
                const CircularProgressIndicator(),
                const SizedBox(height: 16),
                Text(waiting.$1, textAlign: TextAlign.center, style: t.textTheme.titleMedium),
                const SizedBox(height: 8),
                Text(waiting.$2, textAlign: TextAlign.center),
                const SizedBox(height: 12),
              ])
            : Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                    Text(title, style: t.textTheme.titleLarge),
                    const SizedBox(height: 14),
                    ...ref.watch(walletOptionsProvider).when(
                          loading: () => const [LinearProgressIndicator()],
                          error: (_, _) => [Text(l.errGeneric)],
                          data: (o) => [
                            if (o.test)
                              SettingsNote(
                                  icon: Icons.science_outlined,
                                  text: '${l.testModeNote}\n${l.testNumbers}'),
                            ...form(o),
                            if (_error != null)
                              Padding(
                                padding: const EdgeInsets.only(top: 8),
                                child: Text(_error!, style: TextStyle(color: t.colorScheme.error)),
                              ),
                          ],
                        ),
                  ]),
      ),
    );
  }

  Widget amountField(String helper) => TextField(
        controller: amount,
        keyboardType: TextInputType.number,
        onChanged: (_) => setState(() {}),
        decoration: InputDecoration(
            labelText: context.l.amountUgx, helperText: helper, border: const OutlineInputBorder()),
      );
}

/// Add money: the number and network, the amount, then approve on the phone.
class _DepositSheet extends ConsumerStatefulWidget {
  const _DepositSheet();

  @override
  ConsumerState<_DepositSheet> createState() => _DepositSheetState();
}

class _DepositSheetState extends _MoneySheetState<_DepositSheet> {
  MobileMoney? _from;

  @override
  void initState() {
    super.initState();
    amount.text = '5000';
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return sheet(l.addMoney, (l.approveOnPhone, l.approveOnPhoneSub), (o) => [
          MobileMoneyField(
              countries: o.countries, onChanged: (m) => setState(() => _from = m)),
          const SizedBox(height: 14),
          amountField(l.minAmount(ugx(500))),
          const SizedBox(height: 16),
          FilledButton(
            onPressed: _busy || _from == null || (typedAmount ?? 0) < 500
                ? null
                : () => go((key) => ref.read(walletApiProvider).deposit(
                    country: _from!.country.code,
                    network: _from!.network.id,
                    number: _from!.number,
                    amount: typedAmount!,
                    key: key)),
            child: Text(l.continueText),
          ),
        ]);
  }
}

/// Take money out, always to the number in the payout details.
class _WithdrawSheet extends ConsumerStatefulWidget {
  const _WithdrawSheet();

  @override
  ConsumerState<_WithdrawSheet> createState() => _WithdrawSheetState();
}

class _WithdrawSheetState extends _MoneySheetState<_WithdrawSheet> {
  late Future<(Map<String, dynamic>?, int)> _about = _load();

  Future<(Map<String, dynamic>?, int)> _load() async {
    final api = ref.read(walletApiProvider);
    return (await api.payoutDetails(), await api.withdrawable());
  }

  Future<void> _details() async {
    await Navigator.of(context)
        .push(MaterialPageRoute<void>(builder: (_) => const PayoutDetailsScreen()));
    if (mounted) setState(() => _about = _load());
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return sheet(l.takeOut, (l.onItsWay, l.onItsWaySub), (_) => [
          FutureBuilder(
            future: _about,
            builder: (context, snap) {
              if (snap.hasError) return Text(l.errGeneric);
              final (details, can) = snap.data ?? (null, 0);
              if (!snap.hasData) return const LinearProgressIndicator();
              if (details == null) {
                return SettingsNote(
                    icon: Icons.badge_outlined,
                    text: l.addPayoutFirst,
                    action: FilledButton(onPressed: _details, child: Text(l.payoutDetails)));
              }
              return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                SettingsGroup(children: [
                  SettingsRow(
                    icon: Icons.phone_android,
                    title: l.sendsTo(networkName(l, details['provider'] as String),
                        '+${details['msisdn']}'),
                    onTap: _details,
                  ),
                ]),
                amountField(l.canTakeOut(ugx(can))),
                const SizedBox(height: 16),
                FilledButton(
                  onPressed: _busy || (typedAmount ?? 0) < 1000 || typedAmount! > can
                      ? null
                      : () => go((key) => ref.read(walletApiProvider).withdraw(typedAmount!, key)),
                  child: Text(l.takeOut),
                ),
              ]);
            },
          ),
        ]);
  }
}

/// Your real name and mobile money number for prizes and withdrawals.
/// Only you can see them. The name must match the name on the number.
class PayoutDetailsScreen extends ConsumerStatefulWidget {
  const PayoutDetailsScreen({super.key});

  @override
  ConsumerState<PayoutDetailsScreen> createState() => _PayoutDetailsScreenState();
}

class _PayoutDetailsScreenState extends ConsumerState<PayoutDetailsScreen> {
  final _name = TextEditingController();
  Map<String, dynamic>? _saved;
  MobileMoney? _to;
  bool _loading = true, _busy = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _load() async {
    try {
      _saved = await ref.read(walletApiProvider).payoutDetails();
      _name.text = _saved?['legal_name'] as String? ?? '';
    } catch (_) {
      // Offline: the form stays empty and saving says what is wrong.
    }
    if (mounted) setState(() => _loading = false);
  }

  Future<void> _save() async {
    final l = context.l;
    if (_name.text.trim().length < 3) return setState(() => _error = l.nameTooShort);
    setState(() => _busy = true);
    try {
      final saved = await withProof(context, ref, () async {
        await ref.read(walletApiProvider).savePayoutDetails(
            _name.text, _to!.country.code, _to!.network.id, _to!.number);
        return true;
      });
      if (saved == true && mounted) Navigator.pop(context);
    } catch (_) {
      if (mounted) setState(() => _error = l.errGeneric);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final t = Theme.of(context);
    final options = ref.watch(walletOptionsProvider);
    return Scaffold(
      appBar: AppBar(title: Text(l.payoutDetails)),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: options.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (_, _) => Padding(padding: const EdgeInsets.all(16), child: Text(l.errGeneric)),
            data: (o) => _loading
                ? const Center(child: CircularProgressIndicator())
                : ListView(padding: const EdgeInsets.all(16), children: [
                    Text(l.payoutWhy, style: t.textTheme.bodyMedium),
                    const SizedBox(height: 8),
                    Text(l.payoutHoldNote, style: t.textTheme.bodySmall),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _name,
                      textCapitalization: TextCapitalization.words,
                      decoration: InputDecoration(
                          labelText: l.legalName, border: const OutlineInputBorder()),
                    ),
                    const SizedBox(height: 12),
                    MobileMoneyField(
                      countries: o.countries,
                      country: _saved?['country'] as String?,
                      network: _saved?['provider'] as String?,
                      number: _saved?['msisdn'] as String?,
                      onChanged: (m) => setState(() => _to = m),
                    ),
                    if (_error != null)
                      Padding(
                        padding: const EdgeInsets.only(top: 8),
                        child: Text(_error!, style: TextStyle(color: t.colorScheme.error)),
                      ),
                    const SizedBox(height: 16),
                    FilledButton(
                        onPressed: _to == null || _busy ? null : _save, child: Text(l.save)),
                  ]),
          ),
        ),
      ),
    );
  }
}
