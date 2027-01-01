// A tournament when things go wrong: slow or failing database, lost
// connections, a restart at a bad moment, people without a place.
import 'dart:async';
import 'dart:convert';

import 'package:checkers_core/checkers_core.dart';
import 'package:licheckers_server/core.dart';
import 'package:licheckers_shared/licheckers_shared.dart';
import 'package:test/test.dart';

/// A database that can be slow or silent.
class TiredStore extends MemoryStore {
  Duration slow = Duration.zero;
  bool down = false;
  int starts = 0, lists = 0;

  Future<T> _try<T>(Future<T> Function() f) async {
    if (slow > Duration.zero) await Future<void>.delayed(slow);
    if (down) throw StateError('no answer');
    return f();
  }

  @override
  Future<Rating> rating(String userId, String key) => _try(() => super.rating(userId, key));
  @override
  Future<void> saveGame(GameRecord g) => _try(() => super.saveGame(g));
  @override
  Future<bool> isEntered(String id, String user) => _try(() => super.isEntered(id, user));
  @override
  Future<bool> startTournament(String id) {
    starts++;
    return _try(() => super.startTournament(id));
  }

  @override
  Future<List<TournamentSpec>> upcomingTournaments() {
    lists++;
    return _try(super.upcomingTournaments);
  }
}

class Phone {
  final Hub hub;
  final String name;
  final got = <Map<String, dynamic>>[];
  late final Conn conn = Conn((t) => got.add(jsonDecode(t) as Map<String, dynamic>), () {});
  Phone(this.hub, this.name) {
    hub.connected(conn);
  }
  Future<void> send(String type, [Map<String, Object?> m = const {}]) =>
      hub.receive(conn, jsonEncode({'t': type, ...m}));
  Future<void> enter() async {
    await send(Msg.hello, {'token': '$name:$name'});
    await send(Msg.tourJoin, {'id': 't'});
  }

  void close() => hub.disconnected(conn);
  Map<String, dynamic>? last(String type) => got.where((m) => m['t'] == type).lastOrNull;
  Map<String, dynamic>? get tour => last(Msg.tourState)?['tour'] as Map<String, dynamic>?;
  Object? get error => last(Msg.error)?['code'];
}

Future<void> breath([int ms = 5]) => Future<void>.delayed(Duration(milliseconds: ms));

void main() {
  late TiredStore store;
  late Map<String, String> kept;
  late Hub hub;
  Hub server({Duration patience = Duration.zero}) => Hub(
      auth: DevAuthenticator(),
      store: store,
      times: RoomTimes(tourPause: Duration.zero, tourPatience: patience),
      keeper: Keeper({for (final e in kept.entries) e.key: jsonDecode(e.value)},
          (k, json) => json == null ? kept.remove(k) : kept[k] = json));
  void event({String format = 'swiss', int inMs = -1000, int rounds = 3}) => store.tournaments.add(TournamentSpec(
      id: 't', name: 'Cup', variant: 'russian', format: format, baseMin: 3, incSec: 2, rounds: rounds,
      startsAt: DateTime.now().add(Duration(milliseconds: inMs)), durationMin: 30));
  Future<List<Phone>> enter(Iterable<String> names) async {
    final all = [for (final n in names) Phone(hub, n)];
    await Future.wait([for (final p in all) p.enter()]);
    return all;
  }

  setUp(() {
    store = TiredStore();
    kept = {};
    hub = server();
  });
  tearDown(() => hub.stop());

  test('everybody opens the link in the same second: one question, all are in', () async {
    event();
    store.slow = const Duration(milliseconds: 20);
    await enter(['a', 'b', 'c', 'd', 'e']);
    expect(hub.tours['t']!.present, hasLength(5));
    expect(store.lists, 1);
  });

  test('a slow database never makes two rounds or two games at once', () async {
    event();
    await enter(['a', 'b', 'c', 'd']);
    store.slow = const Duration(milliseconds: 30);
    final ticks = [for (var i = 0; i < 6; i++) hub.tick()];
    await Future.wait(ticks);
    expect(hub.tours['t']!.round, 1);
    expect(hub.rooms, hasLength(2));
    expect(store.starts, 1);
  });

  test('arena: ratings cannot be read, so the game is played but does not count', () async {
    event(format: 'arena');
    await enter(['a', 'b']);
    hub.tours['t']!.begin(null);
    store.down = true;
    await hub.tick();
    expect(hub.rooms.values.single.rated, isFalse);
    expect(hub.tours['t']!.playing, hasLength(2));
  });

  test('called off at the start: the players see it, and no game begins', () async {
    event();
    store.calledOff.add('t');
    final [a, _] = await enter(['a', 'b']);
    await hub.tick();
    expect(a.tour, allOf(containsPair('status', 'finished'), containsPair('cancelled', true)));
    expect(hub.rooms, isEmpty);
    expect(kept.keys.where((k) => k.startsWith('tour:')), isEmpty);
  });

  test('the host cancels before the start: the players see it', () async {
    event(inMs: 600000);
    final [a] = await enter(['a']);
    store.tournaments.clear();
    await hub.refreshTournaments();
    expect(a.tour!['cancelled'], isTrue);
  });

  test('no place, no game: a stranger, a guest, and one who took the money back', () async {
    event();
    store.entries['t'] = {'a', 'b', 'c'};
    final [stranger, ..._] = await enter(['x', 'a', 'b', 'c']);
    expect(stranger.error, ErrorCode.notEntered);
    final guest = Phone(hub, '');
    await guest.send(Msg.hello, {'guestId': 'g_dddddddddddddddddddd'});
    await guest.send(Msg.tourJoin, {'id': 't'});
    expect(guest.error, ErrorCode.needsAccount);
    store.entries['t']!.remove('c');
    await hub.tick();
    expect(hub.tours['t']!.entrants.keys, unorderedEquals(['a', 'b']));
  });

  test('the database did not answer: the app is told to ask again', () async {
    event();
    final a = Phone(hub, 'a');
    await hub.refreshTournaments();
    store.down = true;
    await a.enter();
    expect(a.last(Msg.error), allOf(containsPair('code', ErrorCode.busy), containsPair('id', 't')));
  });

  test('swiss: a round waits a moment for a phone that lost the network', () async {
    hub = server(patience: const Duration(milliseconds: 150));
    event();
    final all = await enter(['a', 'b', 'c', 'd']);
    await hub.tick();
    expect(hub.rooms, hasLength(2));
    all.last.close();
    for (final r in hub.rooms.values.toList()) {
      r.resign(r.whiteId.id);
    }
    await hub.tick();
    expect(hub.tours['t']!.round, 1, reason: 'd may come back');
    await Phone(hub, 'd').enter();
    await hub.tick();
    expect(hub.tours['t']!.round, 2);
    expect(hub.rooms, hasLength(4));
  });

  test('swiss: who takes a break is not waited for', () async {
    hub = server(patience: const Duration(minutes: 1));
    event();
    final all = await enter(['a', 'b', 'c', 'd', 'e']);
    await hub.tick();
    for (final r in hub.rooms.values.toList()) {
      r.resign(r.whiteId.id);
    }
    await all.last.send(Msg.tourLeave, {'id': 't'});
    await hub.tick();
    expect(hub.tours['t']!.round, 2);
  });

  test('a restart between the draw and the games: the same pairs play', () async {
    event();
    await enter(['a', 'b', 'c', 'd']);
    store.slow = const Duration(milliseconds: 200);
    unawaited(hub.tick());
    await breath(300); // drawn and kept, the ratings are still being read
    expect(hub.tours['t']!.drawn, hasLength(2));
    final pairs = {for (final p in hub.tours['t']!.drawn) '$p'};
    hub.stop();
    kept.removeWhere((k, _) => k.startsWith('room:'));
    store.slow = Duration.zero;
    hub = server()..start();
    await enter(['a', 'b', 'c', 'd']);
    await hub.tick();
    expect(hub.tours['t']!.round, 1);
    expect({for (final r in hub.rooms.values) '${r.whiteId.id} - ${r.blackId.id}'}, pairs);
  });

  test('a game that ends right after a restart counts, even if the database is silent', () async {
    event();
    await enter(['a', 'b', 'c', 'd']);
    await hub.tick();
    hub.stop();
    store.down = true;
    hub = server()..start();
    final r = hub.rooms.values.first;
    final winner = r.blackId.id;
    r.resign(r.whiteId.id);
    expect(hub.tours['t']!.entrants[winner]!.points, 3);
  });

  test('a result that did not reach the database is sent again after a restart', () async {
    event();
    await enter(['a', 'b']);
    await hub.tick();
    store.down = true;
    final r = hub.rooms.values.single;
    for (var ply = 0; ply < 2; ply++) {
      final side = r.idOf(r.game.position.turn);
      await hub.receive(Phone(hub, side).conn..who = Identity(side, side),
          jsonEncode({'t': Msg.move, 'game': r.id, 'ply': ply, 'move': encodeMove(r.game.legal.first)}));
    }
    r.resign(r.whiteId.id);
    await breath();
    expect(store.games, isEmpty);
    hub.stop();
    store.down = false;
    hub = server()..start();
    await breath();
    expect(store.games.single.id, r.id);
    expect(kept.keys.where((k) => k.startsWith('save:')), isEmpty);
  });

  test('who was in comes back after a restart without a question to the database', () async {
    event();
    await enter(['a', 'b']);
    hub.stop();
    store.down = true;
    hub = server()..start();
    await enter(['a', 'b']);
    expect(hub.tours['t']!.present, hasLength(2));
  });

  test('live sound has a limit of games, so it never slows the moves of the others', () async {
    Room room(int i) => Room(
        id: 'r$i', rules: Variants.byId('russian'), whiteId: Identity('w$i', 'w'), blackId: Identity('b$i', 'b'),
        white: PlayerInfo('w$i', 'w'), black: PlayerInfo('b$i', 'b'), baseMin: 5, incSec: 0,
        rated: false, canTalk: true, isOnline: (_) => true, toUser: (_, _) {}, onEnd: (_) {});
    for (var i = 0; i <= maxLiveGames; i++) {
      final r = hub.rooms['r$i'] = room(i);
      r
        ..allowVoice('w$i', true, live: true)
        ..allowVoice('b$i', true, live: true);
    }
    final phones = <Phone>[];
    for (var i = 0; i <= maxLiveGames; i++) {
      final p = Phone(hub, 'w$i');
      await p.send(Msg.hello, {'token': 'w$i:w'});
      await p.send(Msg.voiceLive, {'game': 'r$i', 'data': 'AAAA'});
      phones.add(p);
    }
    expect(phones.first.error, isNull);
    expect(phones.last.last(Msg.error), allOf(
        containsPair('code', ErrorCode.voiceFull), containsPair('game', 'r$maxLiveGames')));
    // Whoever has a place keeps it.
    await phones.first.send(Msg.voiceLive, {'game': 'r0', 'data': 'AAAA'});
    expect(phones.first.error, isNull);
  });
}
