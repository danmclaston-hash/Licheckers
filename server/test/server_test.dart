import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:async/async.dart';
import 'package:checkers_core/checkers_core.dart';
import 'package:licheckers_server/licheckers_server.dart';
import 'package:licheckers_shared/licheckers_shared.dart';
import 'package:test/test.dart';
import 'package:web_socket_channel/io.dart';

/// A pretend app: connects, says hello, and reads messages in order.
class Client {
  final IOWebSocketChannel ch;
  final StreamQueue<Map<String, dynamic>> q;
  Client._(this.ch)
      : q = StreamQueue(ch.stream.map((e) => jsonDecode(e as String) as Map<String, dynamic>));

  static Future<Client> connect(int port, {String? token, String? guestId}) async {
    final c = Client._(IOWebSocketChannel.connect('ws://127.0.0.1:$port/ws'));
    c.send({'t': Msg.hello, 'token': ?token, 'guestId': ?guestId});
    await c.next(Msg.welcome);
    return c;
  }

  void send(Map<String, Object?> m) => ch.sink.add(jsonEncode(m));

  /// The next message of [type] (others are skipped).
  Future<Map<String, dynamic>> next(String type,
      {Duration timeout = const Duration(seconds: 5),
      bool Function(Map<String, dynamic>)? where}) async {
    while (true) {
      final m = await q.next.timeout(timeout);
      if (m['t'] == type && (where == null || where(m))) return m;
    }
  }

  Future<void> close() => ch.sink.close();
}

late HttpServer server;
late Hub hub;
late MemoryStore store;
int get port => server.port;

Future<(Client, Client, String)> pairUp({bool rated = true, String variant = 'english',
    int base = 3, int inc = 2}) async {
  final a = await Client.connect(port, token: 'u1:Amina');
  final b = await Client.connect(port, token: 'u2:Kato');
  for (final c in [a, b]) {
    c.send({'t': Msg.seek, 'variant': variant, 'base': base, 'inc': inc, 'rated': rated});
  }
  final ga = await a.next(Msg.gameState);
  await b.next(Msg.gameState);
  return (a, b, (ga['game'] as Map)['id'] as String);
}

/// The client playing white, and the game replayed from its snapshot.
Future<(Client white, Client black)> colours(Client a, Client b, String id) async {
  final snap = hub.rooms[id]!;
  return snap.whiteId.id == 'u1' ? (a, b) : (b, a);
}

Future<void> play(Client c, String id, Move m) async {
  final r = hub.rooms[id]!;
  c.send({'t': Msg.move, 'game': id, 'ply': r.game.moves.length, 'move': encodeMove(m)});
}

void main() {
  setUp(() async {
    store = MemoryStore();
    hub = Hub(
      auth: DevAuthenticator(),
      store: store,
      times: const RoomTimes(
          reconnectGrace: Duration(milliseconds: 300),
          firstMove: Duration(seconds: 3)),
    );
    server = await serve(hub, port: 0, address: InternetAddress.loopbackIPv4);
  });
  tearDown(() async {
    hub.stop();
    await server.close(force: true);
  });

  test('two seekers in the same pool are paired', () async {
    final (a, b, id) = await pairUp();
    expect(hub.rooms[id]!.rated, isTrue);
    await a.close();
    await b.close();
  });

  test('moves are checked; an illegal move is refused', () async {
    final (a, b, id) = await pairUp();
    final (w, bl) = await colours(a, b, id);
    final room = hub.rooms[id]!;
    // English: black moves first.
    final first = room.game.position.turn == 0 ? w : bl;
    final other = first == w ? bl : w;
    other.send({'t': Msg.move, 'game': id, 'ply': 0, 'move': [0, 9]});
    expect((await other.next(Msg.error))['code'], ErrorCode.notYourTurn);
    first.send({'t': Msg.move, 'game': id, 'ply': 0, 'move': [0, 63]});
    expect((await first.next(Msg.error))['code'], ErrorCode.illegalMove);
    await play(first, id, room.game.legal.first);
    final mv = await other.next(Msg.gameMove);
    expect(mv['ply'], 0);
    await a.close();
    await b.close();
  });

  test('resigning ends a rated game and changes both ratings', () async {
    final (a, b, id) = await pairUp();
    final (w, bl) = await colours(a, b, id);
    for (var i = 0; i < 2; i++) {
      final room = hub.rooms[id]!;
      final m = room.game.legal.first;
      await play(room.game.position.turn == 0 ? w : bl, id, m);
      await b.next(Msg.gameMove);
    }
    a.send({'t': Msg.resign, 'game': id});
    final end = await b.next(Msg.gameEnd);
    expect(end['reason'], EndReason.resign);
    final ratings = end['ratings'] as Map;
    final amina = hub.rooms[id]!.whiteId.id == 'u1' ? ratings['white'] : ratings['black'];
    expect((amina as List)[1], lessThan(amina[0] as int));
    await Future<void>.delayed(const Duration(milliseconds: 50));
    expect(store.games, hasLength(1));
    expect(store.games.single.pdn, contains('[White'));
    expect([store.games.single.whiteTimes, store.games.single.blackTimes],
        everyElement(hasLength(1)), reason: 'thinking time of each move is kept');
    await a.close();
    await b.close();
  });

  test('guests can only play casual games', () async {
    final a = await Client.connect(port, guestId: 'g_aaaaaaaaaaaaaaaaaaaa');
    final b = await Client.connect(port, guestId: 'g_bbbbbbbbbbbbbbbbbbbb');
    for (final c in [a, b]) {
      c.send({'t': Msg.seek, 'variant': 'russian', 'base': 5, 'inc': 3, 'rated': true});
    }
    final g = await a.next(Msg.gameState);
    expect((g['game'] as Map)['rated'], isFalse);
    await a.close();
    await b.close();
  });

  test('friend challenge by code', () async {
    final a = await Client.connect(port, token: 'u1:Amina');
    final b = await Client.connect(port, token: 'u2:Kato');
    a.send({'t': Msg.challengeCreate, 'variant': 'international', 'base': 10, 'inc': 5, 'colour': 'white'});
    final code = (await a.next(Msg.challengeMade))['code'] as String;
    a.send({'t': Msg.challengeAccept, 'code': code}); // the own link: just the waiting room
    b.send({'t': Msg.challengeAccept, 'code': code});
    final g = (await a.next(Msg.gameState))['game'] as Map;
    expect((g['white'] as Map)['name'], 'Amina');
    expect(g['variant'], 'international');
    await a.close();
    await b.close();
  });

  test('draw offer accepted ends the game as a draw', () async {
    final (a, b, id) = await pairUp(rated: false);
    a.send({'t': Msg.drawOffer, 'game': id});
    final offer = await b.next(Msg.offer);
    expect(offer['kind'], 'draw');
    b.send({'t': Msg.drawAnswer, 'game': id, 'yes': true});
    final end = await a.next(Msg.gameEnd);
    expect(end['result'], 'draw');
    expect(end['reason'], EndReason.agreed);
    await a.close();
    await b.close();
  });

  test('chat is cleaned; quick messages arrive', () async {
    final (a, b, id) = await pairUp(rated: false);
    a.send({'t': Msg.chat, 'game': id, 'text': 'call me 0772 123 456'});
    expect((await b.next(Msg.chatLine))['text'], 'call me [number]');
    b.send({'t': Msg.chat, 'game': id, 'preset': 'goodLuck'});
    expect((await a.next(Msg.chatLine, where: (m) => m['preset'] != null))['preset'],
        'goodLuck');
    await a.close();
    await b.close();
  });

  test('reconnect: the game comes back; after the grace time a win can be claimed',
      () async {
    final (a, b, id) = await pairUp(rated: false);
    await a.close();
    final gone = await b.next(Msg.opponentGone);
    expect(gone['claimInMs'], 300);
    b.send({'t': Msg.claimWin, 'game': id});
    expect((await b.next(Msg.error))['code'], ErrorCode.badMessage); // too early
    final back = await Client.connect(port, token: 'u1:Amina');
    final again = await back.next(Msg.gameState);
    expect((again['game'] as Map)['id'], id);
    await b.next(Msg.opponentBack);
    await back.close();
    await b.next(Msg.opponentGone);
    await Future<void>.delayed(const Duration(milliseconds: 400));
    b.send({'t': Msg.claimWin, 'game': id});
    final end = await b.next(Msg.gameEnd);
    expect(end['reason'], EndReason.abandoned);
    await b.close();
  });

  test('takeback with consent, then a rematch swaps colours', () async {
    final (a, b, id) = await pairUp(rated: false);
    final (w, bl) = await colours(a, b, id);
    final room = hub.rooms[id]!;
    final first = room.game.position.turn == 0 ? w : bl;
    final second = first == w ? bl : w;
    await play(first, id, room.game.legal.first);
    await second.next(Msg.gameMove);
    first.send({'t': Msg.takebackOffer, 'game': id});
    await second.next(Msg.offer);
    second.send({'t': Msg.takebackAnswer, 'game': id, 'yes': true});
    final st = await first.next(Msg.gameState);
    expect((st['game'] as Map)['moves'], isEmpty);
    first.send({'t': Msg.resign, 'game': id});
    await second.next(Msg.gameEnd);
    first.send({'t': Msg.rematchOffer, 'game': id});
    await second.next(Msg.offer);
    second.send({'t': Msg.rematchAnswer, 'game': id, 'yes': true});
    final g = (await first.next(Msg.gameState))['game'] as Map;
    expect(g['id'], isNot(id));
    expect((g['white'] as Map)['id'], room.blackId.id);
    await a.close();
    await b.close();
  });

  test('time runs out: the side to move loses on time', () async {
    final (a, b, id) = await pairUp(rated: false, base: 0, inc: 1);
    final (w, bl) = await colours(a, b, id);
    final room = hub.rooms[id]!;
    Client mover() => room.game.position.turn == 0 ? w : bl;
    for (var i = 0; i < 2; i++) {
      final c = mover();
      await play(c, id, room.game.legal.first);
      await c.next(Msg.gameMove);
    }
    final end = await a.next(Msg.gameEnd, timeout: const Duration(seconds: 4));
    expect(end['reason'], EndReason.time);
    await a.close();
    await b.close();
  });

  test('network delay is given back on the clock, but at most 500 ms', () {
    Room room0(int base) => Room(
          id: 'r', rules: Variants.english,
          whiteId: const Identity('w', 'W'), blackId: const Identity('b', 'B'),
          white: const PlayerInfo('w', 'W'), black: const PlayerInfo('b', 'B'),
          baseMin: base, incSec: 0, rated: false,
          onEnd: (_) {}, toUser: (_, _) {}, isOnline: (_) => true,
        );
    final r = room0(1);
    void play(int lag) {
      final side = r.game.position.turn;
      final m = r.game.legal.first;
      r.move(side == 0 ? 'w' : 'b', r.game.moves.length, m.from, m.path, lagMs: lag);
    }
    play(0);
    play(0); // both first moves are free; the clock now runs
    final mover = r.game.position.turn;
    play(5000); // claims a huge delay right away
    // It spent ~0 ms: the credit can never exceed half the time spent.
    expect(r.left[mover], lessThanOrEqualTo(60000));
    r.dispose();
  });

  test('conn smooths round-trip times and halves them for the delay', () {
    final c = Conn((_) {}, () {});
    final t0 = DateTime(2026);
    c.measured(t0.millisecondsSinceEpoch, t0.add(const Duration(milliseconds: 200)));
    expect(c.lagMs, 100);
    c.measured(t0.millisecondsSinceEpoch, t0.add(const Duration(milliseconds: 400)));
    expect(c.lagMs, 130); // 200*.7 + 400*.3 = 260 -> 130
    c.measured(t0.millisecondsSinceEpoch, t0.subtract(const Duration(seconds: 1)));
    expect(c.lagMs, 130, reason: 'nonsense answers are ignored');
  });

  test('TV shows the strongest game', () async {
    final (a, b, id) = await pairUp(rated: false);
    final tv = await Client.connect(port, guestId: 'g_cccccccccccccccccccc');
    tv.send({'t': Msg.tv});
    final g = await tv.next(Msg.tvGame);
    expect((g['game'] as Map)['id'], id);
    for (final c in [a, b, tv]) {
      await c.close();
    }
  });

  test('arena: joined players are paired as soon as the event starts', () async {
    store.tournaments.add(TournamentSpec(
      id: 't1', name: 'Test Arena', variant: 'english', format: 'arena',
      baseMin: 3, incSec: 0,
      startsAt: DateTime.now().subtract(const Duration(seconds: 1)),
      durationMin: 30,
    ));
    await hub.refreshTournaments();
    final players = [
      for (var i = 0; i < 4; i++) await Client.connect(port, token: 'p$i:Player $i')
    ];
    for (final p in players) {
      p.send({'t': Msg.tourJoin, 'id': 't1'});
    }
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await hub.tick();
    for (final p in players) {
      final g = await p.next(Msg.gameState);
      expect((g['game'] as Map)['tour'], 't1');
    }
    final t = hub.tours['t1']!;
    expect(t.playing, hasLength(4));
    // One game ends: points go to the winner and the table updates.
    final roomId = t.playing.values.first;
    final r = hub.rooms[roomId]!;
    final loser = players.firstWhere((p) => p == players[int.parse(r.whiteId.id.substring(1))]);
    loser.send({'t': Msg.resign, 'game': roomId});
    final st = await players[int.parse(r.blackId.id.substring(1))].next(
        Msg.tourState,
        where: (m) => (((m['tour'] as Map)['standings'] as List).first as Map)['points'] == 3);
    final top = ((st['tour'] as Map)['standings'] as List).first as Map;
    expect(top['points'], 3);
    for (final p in players) {
      await p.close();
    }
  });

  test('a paid tournament refuses players who have not paid', () async {
    store.tournaments.add(TournamentSpec(
      id: 'paid', name: 'Cup', variant: 'english', format: 'swiss',
      baseMin: 5, incSec: 3, startsAt: DateTime.now().add(const Duration(hours: 1)),
      durationMin: 120, feeUgx: 5000,
    ));
    store.entries['paid'] = {'u9'};
    await hub.refreshTournaments();
    final a = await Client.connect(port, token: 'u1:Amina');
    a.send({'t': Msg.tourJoin, 'id': 'paid'});
    expect((await a.next(Msg.error))['code'], ErrorCode.needsEntryFee);
    final g = await Client.connect(port, guestId: 'g_dddddddddddddddddddd');
    g.send({'t': Msg.tourJoin, 'id': 'paid'});
    expect((await g.next(Msg.error))['code'], ErrorCode.needsAccount);
    await a.close();
    await g.close();
  });

  test('a new release in the middle of a tournament loses nothing', () async {
    TournamentSpec spec(DateTime start) => TournamentSpec(
        id: 't2', name: 'Long Cup', variant: 'english', format: 'swiss',
        baseMin: 3, incSec: 0, startsAt: start, durationMin: 30, rounds: 3);
    final kept = <String, String>{};
    Hub start(Map<String, dynamic> saved) => Hub(
        auth: DevAuthenticator(), store: store,
        keeper: Keeper(saved, (id, json) => json == null ? kept.remove(id) : kept[id] = json));
    store.tournaments.add(spec(DateTime.now().subtract(const Duration(seconds: 1))));

    final one = start({});
    await one.refreshTournaments();
    Conn join(Hub h, String who) {
      final c = Conn((_) {}, () {});
      h.connected(c);
      unawaited(() async {
        await h.receive(c, jsonEncode({'t': Msg.hello, 'token': who}));
        await h.receive(c, jsonEncode({'t': Msg.tourJoin, 'id': 't2'}));
      }());
      return c;
    }
    for (final p in ['a:A', 'b:B', 'c:C']) {
      join(one, p);
      await Future<void>.delayed(const Duration(milliseconds: 5));
    }
    await one.tick(); // round 1: one game and one bye
    final room = one.rooms.values.single;
    room.resign(room.whiteId.id);
    final before = one.tours['t2']!;
    expect(before.round, 1);
    one.stop();

    // The server starts again with only what was kept.
    final two = start({for (final e in kept.entries) e.key: jsonDecode(e.value)});
    two.start();
    final after = two.tours['t2']!;
    expect(after.status, TourStatus.running);
    expect(after.round, 1);
    expect({for (final s in after.finalPlaces()) s.entrant.name: s.points},
        {for (final s in before.finalPlaces()) s.entrant.name: s.points});
    expect(after.finalPlaces().first.points, 3);

    // The end: the table reaches the database once, then it is forgotten.
    after.round = 3;
    await two.tick();
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(store.finished['t2']!.map((p) => p.rank), [1, 2, 3]);
    expect(kept, isEmpty);
    two.stop();
  });

  test('a new release in the middle of a game: it goes on, rated as before', () async {
    final kept = <String, String>{};
    Hub start(Map<String, dynamic> saved) => Hub(
        auth: DevAuthenticator(), store: store,
        keeper: Keeper(saved, (id, json) => json == null ? kept.remove(id) : kept[id] = json))
      ..start();
    final got = <String, List<Map<String, dynamic>>>{};
    Future<Conn> join(Hub h, String token) async {
      final list = got[token] = [];
      final c = Conn((t) => list.add(jsonDecode(t) as Map<String, dynamic>), () {});
      h.connected(c);
      await h.receive(c, jsonEncode({'t': Msg.hello, 'token': token}));
      return c;
    }

    final one = start({});
    final a = await join(one, 'u1:Amina'), b = await join(one, 'u2:Kato');
    for (final c in [a, b]) {
      await one.receive(c, jsonEncode({'t': Msg.seek, 'variant': 'russian', 'base': 5, 'inc': 0, 'rated': true}));
    }
    final before = one.rooms.values.single;
    for (var i = 0; i < 5; i++) {
      final mover = before.idOf(before.game.position.turn) == 'u1' ? a : b;
      await one.receive(mover, jsonEncode({'t': Msg.move, 'game': before.id, 'ply': i,
          'move': encodeMove(before.game.legal.first)}));
    }
    before.left[0] = 123456; // some time was used
    await one.receive(a, jsonEncode({'t': Msg.voiceAllow, 'game': before.id, 'on': true}));
    expect(got['u1:Amina']!.last['code'], ErrorCode.voiceOff, reason: 'not with a stranger');
    final mover = before.idOf(before.game.position.turn) == 'u1' ? a : b;
    await one.receive(mover, jsonEncode({'t': Msg.move, 'game': before.id, 'ply': 5,
        'move': encodeMove(before.game.legal.first)}));
    one.stop();

    final two = start({for (final e in kept.entries) e.key: jsonDecode(e.value)});
    final after = two.rooms[before.id]!;
    expect(after.game.moves.map(encodeMove).toList(), before.game.moves.map(encodeMove).toList());
    expect(after.left, before.left);
    expect(after.rated, isTrue);
    // The players come back by themselves and find the game.
    await join(two, 'u1:Amina');
    await join(two, 'u2:Kato');
    final snap = GameSnapshot.fromJson(got['u2:Kato']!
        .firstWhere((m) => m['t'] == Msg.gameState)['game'] as Map<String, dynamic>);
    expect(snap.moves.length, 6);
    expect(snap.clockRunning, isTrue);
    after.resign('u1');
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(store.games.single.whiteTimes.length + store.games.single.blackTimes.length, 6);
    expect(store.ratings.length, 2);
    expect(kept.keys.where((k) => k.startsWith('room:')), isEmpty, reason: 'a finished game is forgotten');

    // Rubbish or very old saves never stop the server from starting.
    final three = start({'room:x': {'id': 'x'}, 'room:y': {'at': 0}});
    expect(three.rooms, isEmpty);
    two.stop();
    three.stop();
  });

  test('voice: only with a friend, only when both allow it, only to the opponent', () async {
    final a = await Client.connect(port, token: 'u1:Amina');
    final b = await Client.connect(port, token: 'u2:Kato');
    final w = await Client.connect(port, token: 'u3:Watcher');
    a.send({'t': Msg.challengeCreate, 'variant': 'english', 'base': 5, 'inc': 3});
    b.send({'t': Msg.challengeAccept, 'code': (await a.next(Msg.challengeMade))['code']});
    final game = (await a.next(Msg.gameState))['game'] as Map<String, dynamic>;
    final id = game['id'];
    expect(game['voice'], [false, false]);
    for (final c in [a, b]) {
      c.send({'t': Msg.watchAllow, 'game': id, 'on': true});
    }
    await a.next(Msg.watchState, where: (m) => !(m['on'] as List).contains(false));
    w.send({'t': Msg.watch, 'game': id});
    await w.next(Msg.gameState);
    final clip = {'t': Msg.voiceClip, 'game': id, 'ms': 2000, 'data': 'A' * 60000};
    a.send(clip);
    expect((await a.next(Msg.error))['code'], ErrorCode.voiceOff);
    a.send({'t': Msg.voiceAllow, 'game': id, 'on': true});
    await b.next(Msg.voiceState);
    a.send(clip);
    expect((await a.next(Msg.error))['code'], ErrorCode.voiceOff, reason: 'the other did not say yes');
    b.send({'t': Msg.voiceAllow, 'game': id, 'on': true});
    expect((await b.next(Msg.voiceState))['on'], [true, true]);
    a.send(clip);
    expect((await b.next(Msg.voiceClip))['data'], hasLength(60000));
    a.send({...clip, 'ms': 60000});
    expect((await a.next(Msg.error))['code'], ErrorCode.badMessage, reason: 'too long');
    a.send({...clip, 'data': 'A' * 200000}); // dropped without a word
    // Live sound: only to an app that can play it.
    final live = {'t': Msg.voiceLive, 'game': id, 'data': 'A' * 1604};
    a.send(live);
    expect((await a.next(Msg.error))['code'], ErrorCode.voiceOff, reason: 'the app of Kato is old');
    b.send({'t': Msg.voiceAllow, 'game': id, 'on': true, 'live': true});
    await a.next(Msg.voiceState, where: (m) => (m['live'] as List).contains(true));
    a.send(live);
    expect((await b.next(Msg.voiceLive))['data'], hasLength(1604));
    a.send({...live, 'data': 'A' * 5000});
    expect((await a.next(Msg.error))['code'], ErrorCode.badMessage, reason: 'not 0.2 seconds');
    // Stopping works at once.
    b.send({'t': Msg.voiceAllow, 'game': id, 'on': false});
    await a.next(Msg.voiceState, where: (m) => (m['on'] as List).contains(false));
    a.send(clip);
    expect((await a.next(Msg.error))['code'], ErrorCode.voiceOff);
    // The watcher saw the states but never heard anything.
    w.send({'t': Msg.ping});
    while (true) {
      final m = await w.q.next.timeout(const Duration(seconds: 5));
      expect(m['t'], isNot(anyOf(Msg.voiceClip, Msg.voiceLive)));
      if (m['t'] == Msg.pong) break;
    }
    for (final c in [a, b, w]) {
      await c.close();
    }
  });

  test('a planned game starts when both friends are there, once', () async {
    PlannedMatch at(String id, Duration from) => PlannedMatch(id, 'u1', 'u2', 'russian', 5, 3, true,
        DateTime.now().add(from));
    store.matches.addAll({
      'm1': at('m1', const Duration(minutes: 5)),
      'early': at('early', const Duration(hours: 2)),
      'late': at('late', const Duration(hours: -2)),
    });
    final a = await Client.connect(port, token: 'u1:Amina');
    final b = await Client.connect(port, token: 'u2:Kato');
    final x = await Client.connect(port, token: 'u3:Stranger');
    x.send({'t': Msg.matchReady, 'id': 'm1'});
    expect((await x.next(Msg.error))['code'], ErrorCode.noSuchMatch);
    a.send({'t': Msg.matchReady, 'id': 'early'});
    expect((await a.next(Msg.error))['code'], ErrorCode.matchTooEarly);
    a.send({'t': Msg.matchReady, 'id': 'late'});
    expect((await a.next(Msg.error))['code'], ErrorCode.noSuchMatch);

    a.send({'t': Msg.matchReady, 'id': 'm1'});
    expect((await a.next(Msg.matchWaiting))['id'], 'm1');
    a.send({'t': Msg.matchLeave, 'id': 'm1'}); // went away again
    b.send({'t': Msg.matchReady, 'id': 'm1'});
    await b.next(Msg.matchWaiting);
    a.send({'t': Msg.matchReady, 'id': 'm1'});
    final g = GameSnapshot.fromJson((await a.next(Msg.gameState))['game'] as Map<String, dynamic>);
    await b.next(Msg.gameState);
    expect((g.variant, g.baseMin, g.rated), ('russian', 5, true));
    expect(g.voice, [false, false]);
    await Future<void>.delayed(const Duration(milliseconds: 20));
    expect(store.played['m1'], g.id);
    b.send({'t': Msg.matchReady, 'id': 'm1'});
    expect((await b.next(Msg.error))['code'], ErrorCode.noSuchMatch, reason: 'played once');
    for (final c in [a, b, x]) {
      await c.close();
    }
  });

  test('tournament: not showing up loses; nobody can dodge an opponent', () async {
    store.tournaments.add(TournamentSpec(
      id: 't3', name: 'No Show', variant: 'english', format: 'arena',
      baseMin: 3, incSec: 0,
      startsAt: DateTime.now().subtract(const Duration(seconds: 1)), durationMin: 30));
    await hub.refreshTournaments();
    final a = await Client.connect(port, token: 'u1:Amina');
    final b = await Client.connect(port, token: 'u2:Kato');
    for (final c in [a, b]) {
      c.send({'t': Msg.tourJoin, 'id': 't3'});
    }
    await Future<void>.delayed(const Duration(milliseconds: 100));
    await hub.tick();
    final room = hub.rooms.values.single;
    a.send({'t': Msg.abort, 'game': room.id});
    expect((await a.next(Msg.error))['code'], ErrorCode.badMessage);
    // Black moves first in English checkers, and does nothing.
    final late = room.blackId.id, other = room.whiteId.id;
    expect((await b.next(Msg.gameEnd))['reason'], EndReason.abandoned);
    final t = hub.tours['t3']!;
    expect(t.entrants[other]!.points, 3);
    expect(t.present, isNot(contains(late)));
    expect(store.games, isEmpty, reason: 'no moves: not a game, no rating change');
    await a.close();
    await b.close();
  });

  test('bad clocks and floods are refused', () async {
    final a = await Client.connect(port, token: 'u1:Amina');
    a.send({'t': Msg.challengeCreate, 'variant': 'english', 'base': -5, 'inc': 0});
    expect((await a.next(Msg.error))['code'], ErrorCode.badMessage);
    final codes = <String>[];
    for (var i = 0; i <= Invite.perPlayer; i++) {
      a.send({'t': Msg.challengeCreate, 'variant': 'english', 'base': 3, 'inc': 0});
      codes.add((await a.next(Msg.challengeMade))['code'] as String);
    }
    final b = await Client.connect(port, token: 'u2:Kato');
    b.send({'t': Msg.challengeAccept, 'code': codes.first});
    expect((await b.next(Msg.error))['code'], ErrorCode.noSuchChallenge, reason: 'the oldest link made room');
    for (var i = 0; i < 170; i++) {
      a.send({'t': Msg.sync, 'game': 'x'});
    }
    await a.next(Msg.error, where: (m) => m['code'] == ErrorCode.tooFast);
    await a.close();
    await b.close();
  });
}
