import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../i18n.dart';
import '../online/account.dart';
import '../online/account_screen.dart';
import '../online/config.dart';
import '../online/online_tournaments.dart';
import '../screens/home.dart';
import 'create_tournament_screen.dart';

/// All tournaments: pick one to join, or create your own.
class TournamentsScreen extends ConsumerWidget {
  const TournamentsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l = context.l;
    final signedIn = ref.watch(accountProvider) != null;
    return PageBody(title: l.navTournaments, children: [
      if (OnlineConfig.accounts) ...[
        FilledButton.icon(
          icon: const Icon(Icons.add),
          label: Text(l.createTournament),
          // A tournament belongs to an account: sign in first.
          onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(
              builder: (_) => signedIn ? const CreateTournamentScreen() : const SignInScreen())),
        ),
        const SizedBox(height: 12),
      ],
      const OnlineTournamentList(),
    ]);
  }
}
