import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../i18n.dart';
import 'account.dart';
import 'config.dart';

/// One line of the wallet history.
class LedgerLine {
  final int amount;
  final String kind, ref;
  final DateTime at;
  const LedgerLine(this.amount, this.kind, this.ref, this.at);
}

/// A mobile money network of one country.
class Network {
  final String id;
  final bool connected;

  /// First digits of its numbers, when numbers cannot change network.
  final List<String> prefixes;
  const Network(this.id, {this.connected = true, this.prefixes = const []});
}

/// A country of the wallet. The list comes from the server
/// (supabase/functions/_shared/networks.ts), so it is never out of date.
class WalletCountry {
  final String code, dial, currency;
  final int digits;
  final bool open;
  final List<Network> networks;
  const WalletCountry({
    required this.code,
    required this.dial,
    required this.currency,
    required this.digits,
    required this.open,
    required this.networks,
  });

  factory WalletCountry.fromJson(Map<String, dynamic> j) => WalletCountry(
        code: j['code'] as String,
        dial: j['dial'] as String,
        currency: j['currency'] as String,
        digits: j['digits'] as int,
        open: j['open'] as bool,
        networks: [
          for (final n in (j['networks'] as List).cast<Map<String, dynamic>>())
            Network(n['id'] as String,
                connected: n['connected'] as bool,
                prefixes: (n['prefixes'] as List).cast<String>())
        ],
      );

  /// What the player typed, without the calling code and the first 0.
  String local(String raw) {
    var d = raw.replaceAll(RegExp(r'\D'), '');
    if (d.startsWith('00')) d = d.substring(2);
    if (d.startsWith(dial) && d.length > digits) d = d.substring(dial.length);
    return d.startsWith('0') ? d.substring(1) : d;
  }

  /// "0772 123 456" -> "256772123456", or null when it is not complete.
  String? number(String raw) {
    final d = local(raw);
    return d.length == digits ? '$dial$d' : null;
  }

  /// The network these first digits belong to, when that is known.
  Network? networkOf(String raw) {
    final d = local(raw);
    return networks
        .where((n) => n.prefixes.any(d.startsWith))
        .firstOrNull;
  }
}

class WalletOptions {
  /// Pretend money: nothing real moves.
  final bool test;
  final List<WalletCountry> countries;
  const WalletOptions({required this.test, required this.countries});
}

/// Talks to the wallet tables and the payments function. Every amount is
/// whole Uganda shillings. The app never changes a balance itself: it
/// only asks the server, which checks everything.
class WalletApi {
  SupabaseClient get _sb => Supabase.instance.client;

  Future<int> balance() async => ((await _sb.rpc('my_balance')) as num).toInt();

  Future<int> withdrawable() async => ((await _sb.rpc('my_withdrawable')) as num).toInt();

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

  Future<WalletOptions> options() async {
    final res = await _sb.functions.invoke('payments/options', method: HttpMethod.get);
    final j = res.data as Map<String, dynamic>;
    return WalletOptions(test: j['money'] == 'test', countries: [
      for (final c in (j['countries'] as List).cast<Map<String, dynamic>>())
        WalletCountry.fromJson(c)
    ]);
  }

  /// One key per attempt: sending the same attempt again (a double tap, a
  /// lost answer) can never pay twice.
  static String newKey() {
    final r = Random.secure();
    return List.generate(24, (_) => r.nextInt(36).toRadixString(36)).join();
  }

  /// Starts a deposit: the player approves it on their phone. Returns the
  /// payment id to follow with [status].
  Future<String> deposit(
          {required String country,
          required String network,
          required String number,
          required int amount,
          required String key}) async =>
      _id(await _sb.functions.invoke('payments/deposit', body: {
        'country': country,
        'provider': network,
        'msisdn': number,
        'amount': amount,
        'key': key,
      }));

  /// Sends money to the number in the payout details.
  Future<String> withdraw(int amount, String key) async =>
      _id(await _sb.functions.invoke('payments/withdraw', body: {'amount': amount, 'key': key}));

  static String _id(FunctionResponse r) => (r.data as Map)['id'] as String;

  /// 'pending', 'success' or 'failed'.
  Future<String> status(String paymentId) async {
    final res = await _sb.functions.invoke('payments/status',
        method: HttpMethod.get, queryParameters: {'id': paymentId});
    return (res.data as Map)['status'] as String;
  }

  Future<Map<String, dynamic>?> payoutDetails() async =>
      await _sb.from('payout_details').select().maybeSingle();

  Future<void> savePayoutDetails(
          String name, String country, String network, String number) =>
      _sb.from('payout_details').upsert({
        'user_id': _sb.auth.currentUser!.id,
        'legal_name': name.trim(),
        'country': country,
        'provider': network,
        'msisdn': number,
        'updated_at': DateTime.now().toUtc().toIso8601String(),
      });
}

final walletApiProvider = Provider<WalletApi>((_) => WalletApi());

final walletOptionsProvider = FutureProvider.autoDispose<WalletOptions>(
    (ref) => ref.read(walletApiProvider).options());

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
      _ => id,
    };

String countryName(L l, String code) => switch (code) {
      'UG' => l.countryUG,
      'KE' => l.countryKE,
      'TZ' => l.countryTZ,
      'RW' => l.countryRW,
      _ => code,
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

/// Why the server said no, in the player's language.
String paymentError(L l, Object e) {
  final code = e is FunctionException && e.details is Map ? (e.details as Map)['error'] : null;
  return switch (code) {
    'provider_not_connected' || 'country_not_open' || 'unknown_provider' => l.networkNotConnected,
    'bad_amount' => l.badAmount,
    'bad_number' || 'wrong_network' => l.badNumber,
    'not_enough_money' => l.notEnoughMoney,
    'no_payout_details' => l.addPayoutFirst,
    'payout_hold' => l.payoutHold,
    'prize_hold' => l.prizeHold,
    'account_paused' => l.accountPaused,
    'too_many' => l.tooManyTries,
    'network_down' => l.networkDown,
    _ => l.errGeneric,
  };
}
