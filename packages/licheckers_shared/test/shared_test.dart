import 'package:checkers_core/checkers_core.dart';
import 'package:licheckers_shared/licheckers_shared.dart';
import 'package:test/test.dart';

Entrant e(String id, int rating, [List<PlayedGame>? g]) =>
    Entrant(id, id, rating, games: g);

void main() {
  test('the number others see of a guest', () {
    // The database makes the same: supabase/tests/guest_numbers_test.sql.
    expect(guestPublicId('g_zzzzzzzzzzzzzzzzzzzz'), 'g_0ec8716f6d87ba316637');
  });

  group('Glicko-2', () {
    test('matches the worked example in Glickman\'s paper', () {
      // Player 1500 (RD 200) vs 1400/30 (win), 1550/100 (loss), 1700/300 (loss).
      final r = updateRating(
        const Rating(rating: 1500, deviation: 200),
        const [
          RatedResult(Rating(rating: 1400, deviation: 30), 1),
          RatedResult(Rating(rating: 1550, deviation: 100), 0),
          RatedResult(Rating(rating: 1700, deviation: 300), 0),
        ],
      );
      expect(r.rating, closeTo(1464.06, 0.1));
      expect(r.deviation, closeTo(151.52, 0.1));
      expect(r.volatility, closeTo(0.05999, 0.0001));
    });

    test('a win against an equal player gains what the loser loses', () {
      final (w, b) = rateGame(const Rating(), const Rating(), 1);
      expect(w.rating, greaterThan(1500));
      expect(b.rating, lessThan(1500));
      expect(w.rating - 1500, closeTo(1500 - b.rating, 0.01));
      expect(w.games, 1);
    });

    test('new players are provisional, settled players are not', () {
      expect(const Rating().provisional, isTrue);
      expect(const Rating(deviation: 60).provisional, isFalse);
    });
  });

  group('Standings', () {
    test('3/1/0 points and no shared first place', () {
      final a = e('a', 1500, [
        const PlayedGame('b', Outcome.win, endedAt: 10),
        const PlayedGame('c', Outcome.loss, endedAt: 20),
      ]);
      final b = e('b', 1500, [
        const PlayedGame('a', Outcome.loss, endedAt: 10),
        const PlayedGame('c', Outcome.win, endedAt: 30),
      ]);
      final c = e('c', 1500, [
        const PlayedGame('a', Outcome.win, endedAt: 20),
        const PlayedGame('b', Outcome.loss, endedAt: 30),
      ]);
      final t = standings([a, b, c]);
      expect(t.map((s) => s.points), [3, 3, 3]);
      expect(t.map((s) => s.rank), [1, 2, 3]);
      // Everyone is equal until "reached the score first": a (at 10).
      expect(t.first.entrant.id, 'a');
    });

    test('Buchholz breaks a tie on points', () {
      final strong = e('s', 1500, [const PlayedGame('x', Outcome.win)]);
      final weak = e('w', 1500, [const PlayedGame('y', Outcome.win)]);
      final x = e('x', 1500, [
        const PlayedGame('s', Outcome.loss),
        const PlayedGame('z', Outcome.win),
      ]);
      final y = e('y', 1500, [const PlayedGame('w', Outcome.loss)]);
      final t = standings([weak, strong, x, y]);
      expect(t.indexWhere((r) => r.entrant.id == 's'),
          lessThan(t.indexWhere((r) => r.entrant.id == 'w')));
    });
  });

  group('Swiss pairing', () {
    test('odd number: lowest gets a bye, nobody plays twice', () {
      final players = [for (var i = 0; i < 7; i++) e('p$i', 2000 - i * 50)];
      final played = <String>{};
      for (var round = 0; round < 5; round++) {
        final ps = swissPairings(players);
        expect(ps.where((p) => p.isBye), hasLength(1));
        final seen = <String>{};
        for (final p in ps) {
          expect(seen.add(p.white), isTrue);
          if (p.black != null) {
            expect(seen.add(p.black!), isTrue);
            final key = ([p.white, p.black!]..sort()).join();
            expect(played.add(key), isTrue, reason: 'repeat $key in $round');
            final w = players.firstWhere((x) => x.id == p.white);
            final b = players.firstWhere((x) => x.id == p.black);
            w.games.add(PlayedGame(b.id, Outcome.win, asWhite: true));
            b.games.add(PlayedGame(w.id, Outcome.loss, asWhite: false));
          } else {
            players
                .firstWhere((x) => x.id == p.white)
                .games
                .add(const PlayedGame(null, Outcome.win));
          }
        }
        expect(seen, hasLength(7));
      }
      // Five rounds, seven players: everyone got at most one bye.
      for (final p in players) {
        expect(p.games.where((g) => g.opponent == null).length,
            lessThanOrEqualTo(1));
      }
    });

    test('round 1 is top half against bottom half', () {
      final players = [for (var i = 0; i < 8; i++) e('p$i', 2000 - i * 10)];
      final ps = swissPairings(players);
      final firstBoard = {ps.first.white, ps.first.black};
      expect(firstBoard, {'p0', 'p4'});
    });
  });

  test('arena pairs free players and avoids the last opponent', () {
    final a = e('a', 1600, [const PlayedGame('b', Outcome.win)]);
    final b = e('b', 1590, [const PlayedGame('a', Outcome.loss)]);
    final c = e('c', 1500);
    final d = e('d', 1400);
    final ps = arenaPairings([a, b, c, d]);
    expect(ps, hasLength(2));
    final aGame = ps.firstWhere((p) => p.white == 'a' || p.black == 'a');
    expect({aGame.white, aGame.black}.contains('b'), isFalse);
  });

  group('Chat', () {
    test('insults, links and phone numbers are removed', () {
      expect(cleanChat('you are a bitch'), 'you are a *****');
      expect(cleanChat('pay me at www.scam.com'), 'pay me at [link]');
      expect(cleanChat('call 0772 123 456 now'), 'call [number] now');
      expect(cleanChat('   '), isNull);
      expect(cleanChat('a' * 500)!.length, maxChatLength);
    });

    test('ordinary words are kept', () {
      expect(cleanChat('Well played, Kato! Nkwagala.'), 'Well played, Kato! Nkwagala.');
    });

    test('limiter allows 5 messages per 10 seconds', () {
      final l = ChatLimiter();
      final t = DateTime(2026);
      for (var i = 0; i < 5; i++) {
        expect(l.allow(t), isTrue);
      }
      expect(l.allow(t), isFalse);
      expect(l.allow(t.add(const Duration(seconds: 11))), isTrue);
    });
  });

  group('Protocol', () {
    test('a snapshot rebuilds the same game', () {
      final g = Game(Variants.international);
      for (var i = 0; i < 30 && g.legal.isNotEmpty; i++) {
        g.play(g.legal[(i * 5) % g.legal.length]);
      }
      final snap = GameSnapshot(
        id: 'g1',
        variant: 'international',
        white: const PlayerInfo('u1', 'Amina', rating: 1620),
        black: const PlayerInfo('u2', 'Kato', guest: true),
        baseMin: 3,
        incSec: 2,
        rated: true,
        moves: [for (final m in g.moves) encodeMove(m)],
        clock: [170000, 165000],
        sentAt: 1,
        clockRunning: true,
      );
      final back = GameSnapshot.fromJson(snap.toJson());
      expect(back.toGame().position.key, g.position.key);
      expect(back.black.guest, isTrue);
    });

    test('speeds follow base + 40 increments', () {
      expect(speedOf(1, 0), 'bullet');
      expect(speedOf(3, 2), 'blitz');
      expect(speedOf(10, 5), 'rapid');
      expect(speedOf(30, 0), 'classic');
    });
  });
}
