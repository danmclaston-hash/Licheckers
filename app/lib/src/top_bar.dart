import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'i18n.dart';
import 'layout.dart';
import 'online/account.dart';
import 'online/account_screen.dart';
import 'online/config.dart';
import 'online/wallet.dart';
import 'tournament/tournament_rules.dart';

/// The row at the top of every main page: the page title (or the
/// Licheckers name on the Play page), then your wallet and your account,
/// so both are one tap away from anywhere.
class TopBar extends StatelessWidget {
  final String title;

  /// Show the logo and app name instead of a plain title.
  final bool brand;
  const TopBar({super.key, required this.title, this.brand = false});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    return SizedBox(
      height: 48,
      child: Row(children: [
        // Wide screens already show the logo at the top of the side rail.
        if (brand && MediaQuery.sizeOf(context).width < kWideBreakpoint) ...[
          ClipRRect(
            borderRadius: BorderRadius.circular(9),
            child: const Image(
                image: AssetImage('assets/icon-64.png'), width: 34, height: 34),
          ),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: Text(title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: t.textTheme.headlineSmall),
        ),
        const WalletChip(),
        const SizedBox(width: 8),
        const AccountButton(),
      ]),
    );
  }
}

/// Your balance in gold; opens the wallet. Hidden until you sign in.
class WalletChip extends ConsumerWidget {
  const WalletChip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!OnlineConfig.accounts || ref.watch(accountProvider) == null) {
      return const SizedBox.shrink();
    }
    final t = Theme.of(context);
    final gold = t.colorScheme.secondary;
    final balance = ref.watch(balanceProvider).valueOrNull;
    return Tooltip(
      message: context.l.wallet,
      child: Material(
        color: gold.withValues(alpha: .14),
        shape: StadiumBorder(side: BorderSide(color: gold.withValues(alpha: .45))),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: () => Navigator.of(context).push(
              MaterialPageRoute<void>(builder: (_) => const WalletScreen())),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              Icon(Icons.account_balance_wallet_outlined, size: 18, color: gold),
              const SizedBox(width: 6),
              Text(balance == null ? '…' : ugx(balance),
                  style: t.textTheme.labelLarge?.copyWith(
                      color: gold,
                      fontFeatures: const [FontFeature.tabularFigures()])),
            ]),
          ),
        ),
      ),
    );
  }
}

/// Your initial in a circle (or a person outline before you sign in).
/// Opens your profile, or the sign-in page.
class AccountButton extends ConsumerWidget {
  const AccountButton({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (!OnlineConfig.accounts) return const SizedBox.shrink();
    final l = context.l;
    final s = Theme.of(context).colorScheme;
    final a = ref.watch(accountProvider);
    return Tooltip(
      message: a?.username ?? l.signIn,
      child: InkWell(
        customBorder: const CircleBorder(),
        onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(
            builder: (_) => a == null ? const SignInScreen() : const ProfileScreen())),
        child: CircleAvatar(
          radius: 19,
          backgroundColor: a == null ? s.surfaceContainerHigh : s.primary,
          foregroundColor: a == null ? s.onSurfaceVariant : s.onPrimary,
          child: a == null
              ? const Icon(Icons.person_outline, size: 22)
              : Text(a.username.isEmpty ? '?' : a.username[0].toUpperCase(),
                  style: const TextStyle(fontWeight: FontWeight.w800, fontSize: 17)),
        ),
      ),
    );
  }
}
