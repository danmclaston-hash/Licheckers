import 'dart:convert';

import 'package:licheckers_server/core.dart';
import 'package:licheckers_shared/licheckers_shared.dart';
import 'package:test/test.dart';

/// One device with the app on it, without a network.
class Phone {
  final Hub hub;
  final got = <Map<String, dynamic>>[];
  late final Conn conn = Conn((t) => got.add(jsonDecode(t) as Map<String, dynamic>), () {});
  Phone(this.hub);

  Future<void> send(String type, [Map<String, Object?> m = const {}]) =>
      hub.receive(conn, jsonEncode({'t': type, ...m}));
  void close() => hub.disconnected(conn);
  Iterable<Map<String, dynamic>> all(String type) => got.where((m) => m['t'] == type);
  Map<String, dynamic>? last(String type) => all(type).lastOrNull;
  Map<String, dynamic>? get game => last(Msg.gameState)?['game'] as Map<String, dynamic>?;
  Map<String, dynamic>? get invite =>
      got.where((m) => m['t'] == Msg.inviteState).lastOrNull ??
      ((last(Msg.welcome)?['invites'] as List?)?.lastOrNull as Map<String, dynamic>?);
  Object? get error => last(Msg.error)?['code'];
}

late MemoryStore store;
late Map<String, String> kept;
late Hub hub;

Hub newHub([Map<String, dynamic> saved = const {}]) => Hub(
      auth: DevAuthenticator(),
      store: store,
      times: const RoomTimes(paidWatch: Duration(milliseconds: 150)),
      keeper: Keeper({...saved}, (k, json) => json == null ? kept.remove(k) : kept[k] = json),
    )..start();

/// The server restarts, as it does with every release.
void restart() {
  hub.stop();
  hub = newHub({for (final e in kept.entries) e.key: jsonDecode(e.value)});
}

Future<Phone> phone(String user) async {
  final p = Phone(hub);
  hub.connected(p.conn);
  await p.send(Msg.hello, user.startsWith('g_') ? {'guestId': user} : {'token': '$user:$user'});
  return p;
}

Future<String> link(Phone p, [String colour = 'white']) async {
  await p.send(Msg.challengeCreate, {'variant': 'russian', 'base': 5, 'inc': 3, 'colour': colour});
  return p.last(Msg.challengeMade)!['code'] as String;
}

/// The pause the server needs for things it does not wait for.
Future<void> breath([int ms = 5]) => Future<void>.delayed(Duration(milliseconds: ms));

String nameOf(Map<String, dynamic> game, String side) => (game[side] as Map)['name'] as String;

/// Both make one move, then [loser] resigns.
Future<void> playOut(Map<String, Phone> phones, String loser) async {
  final id = phones[loser]!.game!['id'] as String;
  final r = hub.rooms[id]!;
  for (var ply = 0; ply < 2; ply++) {
    await phones[r.idOf(r.game.position.turn)]!.send(
        Msg.move, {'game': id, 'ply': ply, 'move': encodeMove(r.game.legal.first)});
  }
  await phones[loser]!.send(Msg.resign, {'game': id});
}

void main() {
  setUp(() {
    store = MemoryStore();
    kept = {};
    hub = newHub();
  });
  tearDown(() => hub.stop());

  group('invite links', () {
    test('the maker leaves the app; the friend waits; the game starts when both are back', () async {
      var amina = await phone('amina');
      final code = await link(amina);
      amina.close(); // she opens another app to send the link

      final kato = await phone('kato');
      await kato.send(Msg.challengeAccept, {'code': code});
      expect(hub.rooms, isEmpty, reason: 'no game without her');
      expect(kato.last(Msg.inviteState), containsPair('other', 'amina'));
      expect(kato.last(Msg.inviteState), containsPair('otherHere', false));
      await breath();
      expect(store.told, [('amina', 'kato', code)], reason: 'she gets a notification');

      amina = await phone('amina'); // she opens the app: anywhere, not in the room yet
      expect(amina.invite, allOf(
          containsPair('other', 'kato'), containsPair('otherHere', true), containsPair('mine', true)));
      expect(hub.rooms, isEmpty);
      await amina.send(Msg.challengeAccept, {'code': code}); // she taps
      expect(nameOf(amina.game!, 'white'), 'amina');
      expect(kato.game!['id'], amina.game!['id']);
      expect(amina.last(Msg.inviteGone)!['code'], code);
      expect(kept.keys.where((k) => k.startsWith('invite:')), isEmpty);

      // Tapping the used link again only leads back to the game, for these two.
      await kato.send(Msg.challengeAccept, {'code': code});
      expect(hub.rooms, hasLength(1));
      final other = await phone('musa');
      await other.send(Msg.challengeAccept, {'code': code});
      expect(other.error, ErrorCode.noSuchChallenge);
    });

    test('leaving the page keeps the link; both must be there at the same moment', () async {
      final amina = await phone('amina'), kato = await phone('kato');
      final code = await link(amina);
      await amina.send(Msg.inviteAway, {'code': code});
      await kato.send(Msg.challengeAccept, {'code': code});
      await kato.send(Msg.inviteAway, {'code': code});
      expect(amina.last(Msg.inviteState), containsPair('otherHere', false));
      await amina.send(Msg.challengeAccept, {'code': code});
      expect(hub.rooms, isEmpty);
      await breath();
      expect(store.told.map((t) => t.$1), ['amina', 'kato'], reason: 'now he is called');
      await amina.send(Msg.inviteAway, {'code': code});
      await amina.send(Msg.challengeAccept, {'code': code});
      await breath();
      expect(store.told, hasLength(2), reason: 'at most one call a minute');
      await kato.send(Msg.challengeAccept, {'code': code});
      expect(hub.rooms, hasLength(1));
    });

    test('a new release does not lose the link', () async {
      final code = await link(await phone('amina'), 'black');
      await (await phone('kato')).send(Msg.challengeAccept, {'code': 'wrong'});
      restart();
      final kato = await phone('kato'), amina = await phone('amina');
      await kato.send(Msg.challengeAccept, {'code': code});
      restart();
      final kato2 = await phone('kato'), amina2 = await phone('amina');
      expect(kato2.invite, containsPair('other', 'amina'));
      await kato2.send(Msg.challengeAccept, {'code': code});
      await amina2.send(Msg.challengeAccept, {'code': code});
      expect(nameOf(amina2.game!, 'black'), 'amina');
      expect(amina.got, isNotEmpty);

      kept['invite:old'] = jsonEncode({...Invite('old', const Identity('x', 'x'), 'russian', 5, 3,
          false, 'white', DateTime.now().subtract(const Duration(hours: 25))).save()});
      kept['invite:bad'] = '{}';
      restart();
      expect(kept.keys.where((k) => k.startsWith('invite:')), isEmpty, reason: 'too old, or broken');
    });

    test('one friend at a time; the place is free again when they go', () async {
      final amina = await phone('amina'), kato = await phone('kato'), musa = await phone('musa');
      final code = await link(amina);
      await amina.send(Msg.inviteAway, {'code': code});
      await kato.send(Msg.challengeAccept, {'code': code});
      await musa.send(Msg.challengeAccept, {'code': code});
      expect(musa.error, ErrorCode.inviteTaken);
      await kato.send(Msg.challengeCancel, {'code': code}); // he gives up; the link stays
      expect(kato.last(Msg.inviteGone), isNotNull);
      expect(amina.last(Msg.inviteState)!.containsKey('other'), isFalse);
      await musa.send(Msg.challengeAccept, {'code': code});
      await musa.send(Msg.challengeCancel, {'code': 'x'});
      await amina.send(Msg.challengeCancel, {'code': code}); // she ends it
      expect(musa.last(Msg.inviteGone)!['code'], code);
      await kato.send(Msg.challengeAccept, {'code': code});
      expect(kato.error, ErrorCode.noSuchChallenge);
    });

    test('guests can use links; only accounts are called', () async {
      const guest = 'g_aaaaaaaaaaaaaaaaaaaa';
      final maker = await phone(guest), kato = await phone('kato');
      final code = await link(maker);
      maker.close();
      await kato.send(Msg.challengeAccept, {'code': code});
      await breath();
      expect(store.told, isEmpty);
      await (await phone(guest)).send(Msg.challengeAccept, {'code': code});
      expect(kato.game, isNotNull);
    });

    test('what others see of a guest is not enough to become that guest', () async {
      const secret = 'g_aaaaaaaaaaaaaaaaaaaa';
      final maker = await phone(secret), kato = await phone('kato');
      await kato.send(Msg.challengeAccept, {'code': await link(maker, 'white')});
      final seen = GameSnapshot.fromJson(kato.game!).white.id;
      expect(seen, guestPublicId(secret));
      expect((await phone(seen)).game, isNull);
      expect((await phone(secret)).game, isNotNull, reason: 'the guest comes back');
    });
  });

  group('games in a row', () {
    test('colours swap every game and the points add up', () async {
      final phones = {'amina': await phone('amina'), 'kato': await phone('kato')};
      final amina = phones['amina']!, kato = phones['kato']!;
      final code = await link(amina, 'white');
      await kato.send(Msg.challengeAccept, {'code': code});
      for (var n = 1; n <= 4; n++) {
        final g = GameSnapshot.fromJson(amina.game!);
        expect(g.number, n);
        expect(g.white.name, n.isOdd ? 'amina' : 'kato', reason: 'game $n');
        await playOut(phones, 'kato');
        final end = amina.last(Msg.gameEnd)!;
        expect(end['score'], n.isOdd ? [n, 0] : [0, n]);
        await amina.send(Msg.rematchOffer, {'game': g.id});
        await kato.send(Msg.rematchAnswer, {'game': g.id, 'yes': true});
      }
      // Nobody played this one: the same colours again, and no point.
      final fifth = GameSnapshot.fromJson(amina.game!);
      await amina.send(Msg.abort, {'game': fifth.id});
      await amina.send(Msg.rematchOffer, {'game': fifth.id});
      await kato.send(Msg.rematchOffer, {'game': fifth.id});
      final again = GameSnapshot.fromJson(amina.game!);
      expect((again.number, again.white.name), (5, fifth.white.name));
      expect(again.score.reduce((a, b) => a + b), 4);
    });

    test('nobody waits for an opponent who closed the game', () async {
      final phones = {'amina': await phone('amina'), 'kato': await phone('kato')};
      final amina = phones['amina']!, kato = phones['kato']!;
      await kato.send(Msg.challengeAccept, {'code': await link(amina)});
      await playOut(phones, 'kato');
      final id = amina.game!['id'];
      kato.close(); // no internet for a moment
      expect(amina.last(Msg.rivalHere)!['on'], isFalse);
      final back = await phone('kato');
      expect(amina.last(Msg.rivalHere)!['on'], isTrue);
      await back.send(Msg.gameLeave, {'game': id});
      expect(amina.last(Msg.rivalHere)!['on'], isFalse);
      await amina.send(Msg.rematchOffer, {'game': id});
      expect(back.last(Msg.offer), isNull);
      expect(hub.rooms[id]!.rematchBy, isNull);
    });

    test('new opponents: whoever had White gets Black next', () async {
      final a = await phone('a'), b = await phone('b'), c = await phone('c');
      Future<Map<String, dynamic>> pair(Phone x, Phone y) async {
        for (final p in [x, y]) {
          await p.send(Msg.seek, {'variant': 'russian', 'base': 3, 'inc': 2});
        }
        final g = x.game!;
        await x.send(Msg.abort, {'game': g['id']});
        return g;
      }
      var white = nameOf(await pair(a, b), 'white');
      for (var i = 0; i < 6; i++) {
        final next = nameOf(await pair(a, b), 'white');
        expect(next, isNot(white));
        white = next;
      }
      // Also against somebody who has not played yet.
      expect(nameOf(await pair(a, c), 'white'), white == 'a' ? 'c' : 'a');
    });
  });

  group('watching', () {
    Future<(Phone, Phone, String)> stranger({bool a = true, bool b = true}) async {
      final x = await phone('amina'), y = await phone('kato');
      await x.send(Msg.seek, {'variant': 'russian', 'base': 3, 'inc': 2, 'watch': a});
      await y.send(Msg.seek, {'variant': 'russian', 'base': 3, 'inc': 2, 'watch': b});
      return (x, y, x.game!['id'] as String);
    }

    List<Object?> ids(Phone p) =>
        [for (final g in p.last(Msg.live)!['games'] as List) (g as Map)['id']];

    test('a game is open only when both players let people watch', () async {
      final eve = await phone('eve');
      final (amina, kato, id) = await stranger(b: false);
      await eve.send(Msg.live);
      expect(ids(eve), isEmpty);
      for (final type in [Msg.watch, Msg.sync, Msg.tv]) {
        await eve.send(type, {'game': id});
        expect(eve.game, isNull);
        expect(eve.last(Msg.tvGame), isNull);
      }
      await kato.send(Msg.watchAllow, {'game': id, 'on': true});
      expect(amina.last(Msg.watchState)!['on'], [true, true]);
      await eve.send(Msg.live, {'variant': 'russian'});
      expect(ids(eve), [id]);
      await amina.send(Msg.live);
      expect(ids(amina), isEmpty, reason: 'not your own game');
      await eve.send(Msg.watch, {'game': id});
      expect(eve.game!['id'], id);
      // One player is enough to close it, at any moment.
      await amina.send(Msg.watchAllow, {'game': id, 'on': false});
      expect(eve.last(Msg.watchClosed)!['game'], id);
      final before = eve.got.length;
      final r = hub.rooms[id]!;
      await (r.idOf(r.game.position.turn) == 'amina' ? amina : kato)
          .send(Msg.move, {'game': id, 'ply': 0, 'move': encodeMove(r.game.legal.first)});
      expect(eve.got.length, before, reason: 'she sees nothing any more');
      await eve.send(Msg.sync, {'game': id});
      expect(eve.error, ErrorCode.noSuchGame);
    });

    test('a game with a friend is private until both say yes, also in the next game', () async {
      final phones = {'amina': await phone('amina'), 'kato': await phone('kato')};
      final amina = phones['amina']!, kato = phones['kato']!, eve = await phone('eve');
      await kato.send(Msg.challengeAccept, {'code': await link(amina, 'white')});
      final id = amina.game!['id'] as String;
      expect(amina.game!['watch'], [false, false]);
      await amina.send(Msg.watchAllow, {'game': id, 'on': true});
      await eve.send(Msg.watch, {'game': id});
      expect(eve.error, ErrorCode.watchClosed);
      await playOut(phones, 'kato');
      await amina.send(Msg.rematchOffer, {'game': id});
      await kato.send(Msg.rematchOffer, {'game': id});
      expect(nameOf(amina.game!, 'black'), 'amina');
      expect(amina.game!['watch'], [false, true], reason: 'her yes moves with her');
    });

    test('watchers talk to each other; the players never see it', () async {
      final (amina, kato, id) = await stranger();
      final eve = await phone('eve'), guest = await phone('g_bbbbbbbbbbbbbbbbbbbb');
      for (final p in [eve, guest]) {
        await p.send(Msg.watch, {'game': id});
      }
      await eve.send(Msg.chat, {'game': id, 'text': 'white should take on c5'});
      expect(guest.last(Msg.chatLine), allOf(containsPair('name', 'eve'), containsPair('text', contains('c5'))));
      expect([...amina.all(Msg.chatLine), ...kato.all(Msg.chatLine)], isEmpty);
      await guest.send(Msg.chat, {'game': id, 'text': 'hi'});
      expect(guest.error, ErrorCode.needsAccount);
      await guest.send(Msg.chat, {'game': id, 'preset': 'hello'});
      expect(eve.last(Msg.chatLine), containsPair('preset', 'hello'));
      // And what the players say to each other stays between them.
      final heard = eve.all(Msg.chatLine).length;
      await amina.send(Msg.chat, {'game': id, 'text': 'my number is on the page'});
      expect(kato.last(Msg.chatLine)!['from'], isNotNull);
      expect(eve.all(Msg.chatLine), hasLength(heard));
      final late = await phone('late');
      await late.send(Msg.watch, {'game': id});
      expect((late.last(Msg.gameState)!['chat'] as List).every((l) => (l as Map)['name'] != null), isTrue);
      final stranger2 = await phone('nobody');
      await stranger2.send(Msg.chat, {'game': id, 'text': 'hi'});
      expect(stranger2.error, ErrorCode.badMessage, reason: 'not watching');
      for (var i = 0; i < 3; i++) {
        await hub.tick();
      }
      expect(amina.last(Msg.watchCount)!['n'], 3);
    });

    test('a tournament with an entry fee is watched later than it is played', () async {
      final now = DateTime.now();
      store.tournaments.add(TournamentSpec(
          id: 't1', name: 'Friday Cup', variant: 'russian', format: 'arena', baseMin: 3, incSec: 2,
          startsAt: now.subtract(const Duration(seconds: 1)), durationMin: 60, feeUgx: 5000));
      await hub.refreshTournaments();
      final phones = {'amina': await phone('amina'), 'kato': await phone('kato')};
      for (final p in phones.values) {
        await p.send(Msg.tourJoin, {'id': 't1'});
      }
      await hub.tick();
      final g = phones['amina']!.game!, id = g['id'] as String;
      expect(g.containsKey('watch'), isFalse);
      await phones['amina']!.send(Msg.watchAllow, {'game': id, 'on': false});
      expect(phones['amina']!.error, ErrorCode.badMessage, reason: 'events are always open');
      final eve = await phone('eve');
      await eve.send(Msg.live, {'tour': 't1'});
      expect((eve.last(Msg.live)!['games'] as List).single, containsPair('event', 'Friday Cup'));
      await eve.send(Msg.watch, {'game': id});
      final r = hub.rooms[id]!;
      await phones[r.idOf(r.game.position.turn)]!
          .send(Msg.move, {'game': id, 'ply': 0, 'move': encodeMove(r.game.legal.first)});
      expect(phones['kato']!.last(Msg.gameMove), isNotNull);
      expect(eve.last(Msg.gameMove), isNull);
      final late = await phone('late');
      await late.send(Msg.watch, {'game': id});
      expect(late.game!['moves'], isEmpty, reason: 'coming in later shows no more');
      await breath(200);
      expect(eve.last(Msg.gameMove), isNotNull);
      expect(late.last(Msg.gameMove), isNotNull);
      await eve.send(Msg.sync, {'game': id});
      expect(eve.game!['moves'], hasLength(1));
    });
  });
}
