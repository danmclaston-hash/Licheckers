import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../i18n.dart';
import '../tournament/tournament_rules.dart' show ugx;
import 'account.dart';
import 'config.dart';

/// One line of the wallet history.
class LedgerLine {
  final int amount;
  final String kind, ref;
  final DateTime at;
  const LedgerLine(this.amount, this.kind, this.ref, this.at);
}

/// A mobile money network as the payment function reports it.
class Network {
  final String id;
  final bool connected;
  const Network(this.id, this.connected);
}

/// Talks to the wallet tables and the payments function. Every amount is
/// whole Uganda shillings. The app never changes a balance itself: it
/// only asks the server, which checks everything.
class WalletApi {
  SupabaseClient get _sb => Supabase.instance.client;

  Future<int> balance() async => ((await _sb.rpc('my_balance')) as num).toInt();

  Future<List<LedgerLine>> history() async {
    final rows = await _sb
        .from('wallet_ledger')
        .select('amount,kind,ref,created_at')
        .order('created_at', ascending: false)
        .limit(50);
    return [
      for (final r in rows)
        LedgerLine((r['amount'] as num).toInt(), r['kind'] as String, r['ref'] as String,
            DateTime.parse(r['created_at'] as String).toLocal())
    ];
  }

  Future<List<Network>> networks() async {
    final res = await _sb.functions.invoke('payments/providers', method: HttpMethod.get);
    return [
      for (final p in res.data as List)
        Network((p as Map)['id'] as String, p['connected'] == true)
    ];
  }

  static String _key() {
    final r = Random.secure();
    return List.generate(24, (_) => r.nextInt(36).toRadixString(36)).join();
  }

  /// Starts a deposit: the player approves it on their phone. Returns the
  /// payment id to follow with [status].
  Future<String> deposit(String network, String phone, int amount) async {
    final res = await _sb.functions.invoke('payments/deposit',
        body: {'provider': network, 'msisdn': phone, 'amount': amount, 'key': _key()});
    return (res.data as Map)['id'] as String;
  }

  Future<String> withdraw(int amount) async {
    final res = await _sb.functions
        .invoke('payments/withdraw', body: {'amount': amount, 'key': _key()});
    return (res.data as Map)['status'] as String;
  }

  Future<String> status(String paymentId) async {
    final res = await _sb.functions.invoke('payments/status',
        method: HttpMethod.get, queryParameters: {'id': paymentId});
    return (res.data as Map)['status'] as String;
  }

  Future<Map<String, dynamic>?> payoutDetails() async =>
      await _sb.from('payout_details').select().maybeSingle();

  Future<void> savePayoutDetails(String name, String network, String msisdn) =>
      _sb.from('payout_details').upsert({
        'user_id': _sb.auth.currentUser!.id,
        'legal_name': name.trim(),
        'provider': network,
        'msisdn': msisdn,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      });
}

final walletApiProvider = Provider<WalletApi>((_) => WalletApi());

final balanceProvider = FutureProvider.autoDispose<int>((ref) {
  if (ref.watch(accountProvider) == null || !OnlineConfig.accounts) return 0;
  return ref.read(walletApiProvider).balance();
});

final historyProvider = FutureProvider.autoDispose<List<LedgerLine>>((ref) {
  if (ref.watch(accountProvider) == null || !OnlineConfig.accounts) return const [];
  return ref.read(walletApiProvider).history();
});

String networkName(L l, String id) => switch (id) {
      'mtn' => 'MTN MoMo',
      'airtel' => 'Airtel Money',
      'orange' => 'Orange Money',
      'mpesa' => 'M-Pesa',
      'sandbox' => l.testMoney,
      _ => id,
    };

String ledgerKind(L l, String kind) => switch (kind) {
      'deposit' => l.ledgerDeposit,
      'withdrawal' => l.ledgerWithdrawal,
      'withdrawal_reversal' => l.ledgerWithdrawalBack,
      'entry_fee' => l.ledgerEntry,
      'entry_refund' => l.ledgerRefund,
      'prize' => l.ledgerPrize,
      'prize_pool' => l.ledgerPool,
      'pool_return' => l.ledgerPoolBack,
      'host_payout' => l.ledgerHost,
      'creation_fee' => l.ledgerCreation,
      'sponsor_fee' => l.ledgerSponsor,
      _ => kind,
    };

/// The wallet: balance, add money, take money out, history.
class WalletScreen extends ConsumerWidget {
  const WalletScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final t = Theme.of(context);
    final bal = ref.watch(balanceProvider);
    final hist = ref.watch(historyProvider);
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
                    onPressed: () => _deposit(context, ref),
                    icon: const Icon(Icons.add),
                    label: Text(l.addMoney, overflow: TextOverflow.ellipsis),
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: FilledButton.tonalIcon(
                    onPressed: () => _withdraw(context, ref),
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

  Future<void> _deposit(BuildContext context, WidgetRef ref) async {
    final ok = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const _DepositSheet(),
    );
    if (ok == true) {
      ref.invalidate(balanceProvider);
      ref.invalidate(historyProvider);
    }
  }

  Future<void> _withdraw(BuildContext context, WidgetRef ref) async {
    final l = context.l;
    final api = ref.read(walletApiProvider);
    final details = await api.payoutDetails();
    if (!context.mounted) return;
    if (details == null) {
      await Navigator.of(context)
          .push(MaterialPageRoute<void>(builder: (_) => const PayoutDetailsScreen()));
      return;
    }
    final ctl = TextEditingController();
    final amount = await showDialog<int>(
      context: context,
      builder: (d) => AlertDialog(
        title: Text(l.takeOut),
        content: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
          Text(l.sendsTo(networkName(l, details['provider'] as String), details['msisdn'] as String)),
          const SizedBox(height: 12),
          TextField(
            controller: ctl,
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: l.amountUgx, border: const OutlineInputBorder()),
          ),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(d), child: Text(l.cancel)),
          FilledButton(
              onPressed: () => Navigator.pop(d, int.tryParse(ctl.text.replaceAll(RegExp(r'\D'), ''))),
              child: Text(l.takeOut)),
        ],
      ),
    );
    if (amount == null || !context.mounted) return;
    String msg;
    try {
      final s = await api.withdraw(amount);
      msg = s == 'failed' ? l.paymentFailed : l.withdrawSent;
    } on FunctionException catch (e) {
      msg = _paymentError(l, e);
    } catch (_) {
      msg = l.errGeneric;
    }
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
    ref.invalidate(balanceProvider);
    ref.invalidate(historyProvider);
  }
}

String _paymentError(L l, FunctionException e) {
  final code = (e.details is Map) ? (e.details as Map)['error'] : null;
  return switch (code) {
    'provider_not_connected' => l.networkNotConnected,
    'bad_amount' => l.badAmount,
    'bad_number' => l.badNumber,
    'not_enough_money' => l.notEnoughMoney,
    'no_payout_details' => l.addPayoutFirst,
    'payout_hold' => l.payoutHold,
    'test_money' => l.testMoneyNoWithdraw,
    _ => l.errGeneric,
  };
}

/// Add money: pick the network, type the number and amount, then approve
/// on the phone. We check every few seconds until the network answers.
class _DepositSheet extends ConsumerStatefulWidget {
  const _DepositSheet();

  @override
  ConsumerState<_DepositSheet> createState() => _DepositSheetState();
}

class _DepositSheetState extends ConsumerState<_DepositSheet> {
  final _phone = TextEditingController();
  final _amount = TextEditingController(text: '5000');
  String? _network;
  String? _waitingFor;
  String? _error;
  Timer? _poll;
  late final Future<List<Network>> _networks = ref.read(walletApiProvider).networks();

  @override
  void dispose() {
    _poll?.cancel();
    _phone.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _start() async {
    final l = context.l;
    final amount = int.tryParse(_amount.text.replaceAll(RegExp(r'\D'), ''));
    if (_network == null || amount == null) return;
    setState(() => _error = null);
    try {
      final id = await ref.read(walletApiProvider).deposit(_network!, _phone.text, amount);
      setState(() => _waitingFor = id);
      var tries = 0;
      _poll = Timer.periodic(const Duration(seconds: 4), (t) async {
        tries++;
        final s = await ref.read(walletApiProvider).status(id).catchError((_) => 'pending');
        if (!mounted) return;
        if (s == 'success') {
          t.cancel();
          Navigator.pop(context, true);
        } else if (s == 'failed' || tries > 45) {
          t.cancel();
          setState(() {
            _waitingFor = null;
            _error = s == 'failed' ? l.paymentFailed : l.paymentSlow;
          });
        }
      });
    } on FunctionException catch (e) {
      setState(() => _error = _paymentError(l, e));
    } catch (_) {
      setState(() => _error = l.errGeneric);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final t = Theme.of(context);
    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.viewInsetsOf(context).bottom),
      child: FutureBuilder<List<Network>>(
        future: _networks,
        builder: (context, snap) {
          if (_waitingFor != null) {
            return Column(mainAxisSize: MainAxisSize.min, children: [
              const CircularProgressIndicator(),
              const SizedBox(height: 16),
              Text(l.approveOnPhone, textAlign: TextAlign.center, style: t.textTheme.titleMedium),
              const SizedBox(height: 8),
              Text(l.approveOnPhoneSub, textAlign: TextAlign.center),
            ]);
          }
          final nets = snap.data ?? const <Network>[];
          return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            Text(l.addMoney, style: t.textTheme.titleLarge),
            const SizedBox(height: 12),
            if (snap.connectionState != ConnectionState.done)
              const LinearProgressIndicator()
            else if (nets.isEmpty)
              Text(l.errGeneric)
            else
              Wrap(spacing: 8, runSpacing: 8, children: [
                for (final n in nets)
                  ChoiceChip(
                    label: Text(n.connected ? networkName(l, n.id) : '${networkName(l, n.id)} · ${l.soon}'),
                    selected: _network == n.id,
                    onSelected: n.connected ? (_) => setState(() => _network = n.id) : null,
                  ),
              ]),
            const SizedBox(height: 12),
            TextField(
              controller: _phone,
              keyboardType: TextInputType.phone,
              decoration: InputDecoration(labelText: l.phoneNumber, hintText: '07XX XXX XXX',
                  border: const OutlineInputBorder()),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _amount,
              keyboardType: TextInputType.number,
              decoration: InputDecoration(labelText: l.amountUgx, border: const OutlineInputBorder()),
            ),
            if (_error != null)
              Padding(
                padding: const EdgeInsets.only(top: 8),
                child: Text(_error!, style: TextStyle(color: t.colorScheme.error)),
              ),
            const SizedBox(height: 16),
            FilledButton(onPressed: _network == null ? null : _start, child: Text(l.continueText)),
          ]);
        },
      ),
    );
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
  final _phone = TextEditingController();
  String _network = 'mtn';
  bool _loading = true;
  String? _error;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final d = await ref.read(walletApiProvider).payoutDetails();
      if (d != null) {
        _name.text = d['legal_name'] as String;
        _phone.text = d['msisdn'] as String;
        _network = d['provider'] as String;
      }
    } catch (_) {}
    if (mounted) setState(() => _loading = false);
  }

  /// Ugandan numbers become 256XXXXXXXXX, the way networks want them.
  static String? _normalize(String raw) {
    var d = raw.replaceAll(RegExp(r'[^\d]'), '');
    if (d.startsWith('0')) d = '256${d.substring(1)}';
    if (d.length == 9) d = '256$d';
    return RegExp(r'^\d{12}$').hasMatch(d) ? d : null;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    final t = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(l.payoutDetails)),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 560),
                child: ListView(padding: const EdgeInsets.all(16), children: [
                  Text(l.payoutWhy, style: t.textTheme.bodyMedium),
                  const SizedBox(height: 8),
                  Text(l.payoutHoldNote, style: t.textTheme.bodySmall),
                  const SizedBox(height: 16),
                  TextField(
                    controller: _name,
                    decoration: InputDecoration(labelText: l.legalName, border: const OutlineInputBorder()),
                  ),
                  const SizedBox(height: 12),
                  Wrap(spacing: 8, children: [
                    for (final n in const ['mtn', 'airtel', 'orange', 'mpesa'])
                      ChoiceChip(
                        label: Text(networkName(l, n)),
                        selected: _network == n,
                        onSelected: (_) => setState(() => _network = n),
                      ),
                  ]),
                  const SizedBox(height: 12),
                  TextField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    decoration: InputDecoration(labelText: l.phoneNumber, border: const OutlineInputBorder()),
                  ),
                  if (_error != null)
                    Padding(
                      padding: const EdgeInsets.only(top: 8),
                      child: Text(_error!, style: TextStyle(color: t.colorScheme.error)),
                    ),
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: () async {
                      final phone = _normalize(_phone.text);
                      if (_name.text.trim().length < 3 || phone == null) {
                        setState(() => _error = phone == null ? l.badNumber : l.nameTooShort);
                        return;
                      }
                      try {
                        await ref.read(walletApiProvider).savePayoutDetails(_name.text, _network, phone);
                        if (context.mounted) Navigator.pop(context);
                      } catch (_) {
                        setState(() => _error = l.errGeneric);
                      }
                    },
                    child: Text(l.save),
                  ),
                ]),
              ),
            ),
    );
  }
}
