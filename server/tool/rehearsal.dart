// A full rehearsal of a rated game and of tournaments on THIS computer: robot
// players, the real game server in Cloudflare's own runtime, and the real
// database rules. Things go wrong on purpose: a slow database that fails, a
// release in the middle, lost connections, a player who never moves, one who
// did not enter, one who took the money back.
//
// Started by tools/rehearsal/run.sh.
import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'dart:math';

import 'package:checkers_core/checkers_core.dart';
import 'package:http/http.dart' as http;
import 'package:licheckers_shared/licheckers_shared.dart';
import 'package:web_socket_channel/io.dart';

const rest = 'http://127.0.0.1:8791', ws = 'ws://127.0.0.1:8792/ws';
final rng = Random(7);
final problems = <String>[];
final watch = Stopwatch()..start();
void say(String s) => print('${(watch.elapsedMilliseconds / 1000).toStringAsFixed(1).padLeft(6)} s  $s');
void check(bool ok, String what) {
  say('${ok ? 'ok    ' : 'FAILED'} $what');
  if (!ok) problems.add(what);
}

Future<dynamic> post(String path, Object body, [String token = '']) async {
  final r = await http.post(Uri.parse('$rest$path'),
      headers: {'authorization': 'Bearer $token', 'content-type': 'application/json'}, body: jsonEncode(body));
  if (r.statusCode != 200) throw StateError('$path: ${r.body}');
  return r.body.isEmpty ? null : jsonDecode(r.body);
}

Future<List<dynamic>> sql(String q) async => (await post('/sql', {'sql': q}) as List?) ?? const [];
Future<void> trouble(double delay, double fail) => post('/trouble', {'delay': delay, 'fail': fail});
Future<bool> until(Future<bool> Function() f, int seconds) async {
  for (var i = 0; i < seconds * 2; i++) {
    if (await f()) return true;
    await Future<void>.delayed(const Duration(milliseconds: 500));
  }
  return false;
}

/// The game server, as Cloudflare runs it. [stop] and [start] are a release.
class Server {
  Process? _p;
  Future<void> start() async {
    _p = await Process.start('setsid', [
      Platform.environment['WRANGLER']!, 'dev', '--config', '../tools/rehearsal/wrangler.toml',
      '--port', '8792', '--ip', '127.0.0.1', '--persist-to', Platform.environment['KEPT']!,
    ]);
    final log = File('${Platform.environment['KEPT']}/server.log').openWrite(mode: FileMode.append);
    _p!.stdout.listen(log.add);
    _p!.stderr.listen(log.add);
    final up = await until(() async {
      try {
        return (await http.get(Uri.parse('http://127.0.0.1:8792/health'))).statusCode == 200;
      } catch (_) {
        return false;
      }
    }, 60);
    if (!up) throw StateError('the game server did not start');
  }

  Future<void> stop() async {
    Process.killPid(-_p!.pid, ProcessSignal.sigkill);
    await _p!.exitCode;
  }
}

typedef Ended = ({String white, String black, String result, String? tour, bool rated, int plies});
final ended = <String, Ended>{};

/// One phone with the app: reconnects by itself and says again what it waits for.
class Robot {
  final int n;
  final String id;
  Robot(this.n) : id = uuid(n);
  static String uuid(int n) => '00000000-0000-0000-0000-${'$n'.padLeft(12, '0')}';
  String get token => 'user:$id';

  bool moves = true; // false: looks at the board and does nothing
  final errors = <String>[];
  final wait = <Map<String, Object?>>[];
  Map<String, dynamic>? tour;
  GameSnapshot? snap;
  Game? game;
  bool over = true;
  int played = 0;
  IOWebSocketChannel? _ch;
  bool _on = false;

  void open() {
    _on = true;
    _connect();
  }

  void _connect() {
    if (!_on) return;
    final ch = _ch = IOWebSocketChannel.connect(Uri.parse(ws));
    ch.ready.ignore();
    void again() {
      if (_ch == ch && _on) Timer(Duration(milliseconds: 1000 + rng.nextInt(1500)), _connect);
      if (_ch == ch) _ch = null;
    }

    ch.stream.listen(_data, onDone: again, onError: (_) => again(), cancelOnError: true);
    ch.sink.add(jsonEncode({'t': Msg.hello, 'token': token}));
  }

  Future<void> lose(Duration time) async {
    _on = false;
    await _ch?.sink.close();
    await Future<void>.delayed(time);
    open();
  }

  void close() {
    _on = false;
    _ch?.sink.close();
  }

  void send(Map<String, Object?> m) => _ch?.sink.add(jsonEncode(m));
  void want(Map<String, Object?> m) {
    wait.add(m);
    send(m);
  }

  void _data(dynamic data) {
    final m = jsonDecode(data as String) as Map<String, dynamic>;
    switch (m['t']) {
      case Msg.lagPing:
        send({'t': Msg.lagPong, 'at': m['at']});
      case Msg.welcome:
        wait.forEach(send);
      case Msg.tourState:
        tour = m['tour'] as Map<String, dynamic>;
      case Msg.error:
        errors.add('${m['code']}');
        // Like the app: the database did not answer, so ask again.
        if (m['code'] == ErrorCode.busy) {
          Timer(const Duration(seconds: 3), () => wait.where((w) => w['t'] == m['for']).forEach(send));
        }
      case Msg.gameState:
        final s = GameSnapshot.fromJson(m['game'] as Map<String, dynamic>);
        if (s.id != snap?.id) {
          if (!over) problems.add('robot $n: a second game before the first was over');
          played++;
          wait.removeWhere((w) => w['t'] == Msg.seek || w['t'] == Msg.matchReady);
        }
        snap = s;
        game = s.toGame();
        over = s.result != GameResult.ongoing;
        if (over) _end(s.result.name);
        _think();
      case Msg.gameMove:
        if (m['game'] != snap?.id) return;
        final mv = [for (final x in m['move'] as List) (x as num).toInt()];
        final move = findMove(game!.legal, mv.first, mv.sublist(1));
        if (move != null && game!.moves.length == m['ply']) game!.play(move);
        _think();
      case Msg.gameEnd:
        if (m['game'] != snap?.id) return;
        over = true;
        _end('${m['result']}');
    }
  }

  void _end(String result) {
    final s = snap!;
    ended[s.id] = (white: s.white.id, black: s.black.id, result: result,
        tour: s.tournament, rated: s.rated, plies: game!.moves.length);
  }

  void _think() {
    final g = game!, of = snap!.id, ply = g.moves.length;
    final side = snap!.white.id == id ? white : black;
    if (!moves || over || g.legal.isEmpty || g.position.turn != side) return;
    Timer(Duration(milliseconds: 60 + rng.nextInt(120)), () {
      if (snap!.id != of || over || g.moves.length != ply || !identical(g, game)) return;
      if (ply > 30 && rng.nextInt(6) == 0) return send({'t': Msg.resign, 'game': of});
      send({'t': Msg.move, 'game': of, 'ply': ply, 'move': encodeMove(g.legal[rng.nextInt(g.legal.length)])});
    });
  }
}

/// The points of the saved table against what the robots saw happen.
Future<void> checkTable(String t, String name, {Map<String, int> byes = const {}}) async {
  final rows = await sql("select user_id, rank, points from public.tournament_results where tournament_id = '$t' order by rank");
  final points = <String, int>{...byes.map((k, v) => MapEntry(k, v * 3))};
  for (final g in ended.values.where((g) => g.tour == t)) {
    final w = switch (g.result) { 'whiteWins' => 3, 'draw' => 1, _ => 0 };
    final b = switch (g.result) { 'blackWins' => 3, 'draw' => 1, _ => 0 };
    points[g.white] = (points[g.white] ?? 0) + w;
    points[g.black] = (points[g.black] ?? 0) + b;
  }
  final saved = {for (final r in rows) r[0] as String: r[2] as int};
  check(saved.length == points.length && saved.entries.every((e) => points[e.key] == e.value),
      '$name: the saved points are the points of the games');
  if (saved.toString() != points.toString()) say('       saved $saved\n       games $points');
  check([for (final r in rows) r[1]].join(',') == [for (var i = 1; i <= rows.length; i++) i].join(','),
      '$name: places 1 to ${rows.length}');
  final real = ended.entries.where((e) => e.value.tour == t && e.value.plies >= 2).map((e) => e.key).toSet();
  await until(() async => (await sql("select id from public.games where tournament_id = '$t'")).length >= real.length, 90);
  final kept = {for (final r in await sql("select id from public.games where tournament_id = '$t'")) r[0] as String};
  check(kept.containsAll(real), '$name: all ${real.length} games are saved (${kept.length})');
}

Future<void> create(Robot owner, String id, String format, {int min = 2, int rounds = 3}) => post('/rest/v1/rpc/create_tournament', {
      'p_id': id, 'p_name': 'Rehearsal $id', 'p_variant': 'russian', 'p_format': format,
      'p_base': 3, 'p_inc': 2, 'p_starts': DateTime.now().toUtc().add(const Duration(minutes: 40)).toIso8601String(),
      'p_duration': 30, 'p_rounds': rounds, 'p_max': 20, 'p_fee': 0, 'p_pool': 0, 'p_prizes': [100],
      'p_sponsor': null, 'p_min': min,
    }, owner.token);
Future<void> rpc(Robot r, String f, String t) => post('/rest/v1/rpc/$f', {'p_tournament': t}, r.token);
Future<String> status(String t) async => (await sql("select status from public.tournaments where id = '$t'")).first[0] as String;

Future<void> main() async {
  final server = Server();
  final all = [for (var i = 1; i <= 12; i++) Robot(i)];
  for (final r in all) {
    await sql("insert into auth.users (id, email, raw_user_meta_data) values ('${r.id}', 'r${r.n}@x.ug', '{\"username\": \"robot_${r.n}\"}')");
  }
  final owner = all[0];
  await sql("insert into public.owner (user_id) values ('${owner.id}')");
  await sql('alter table public.tournaments drop constraint tournaments_duration_min_check');
  await server.start();
  say('the game server runs');
  for (final r in all) {
    r.open();
  }

  say('--- rated game: two players look for the same game');
  for (final r in all.sublist(0, 2)) {
    r.want({'t': Msg.seek, 'variant': 'russian', 'base': 3, 'inc': 2, 'rated': true, 'watch': true});
  }
  check(await until(() async => ended.isNotEmpty, 120), 'the rated game is played to the end');
  check(ended.values.every((g) => g.rated), 'it counts');
  await until(() async => (await sql('select 1 from public.ratings')).length == 2, 10);
  final ratings = await sql('select user_id, rating, games from public.ratings');
  check(ratings.length == 2 && ratings.every((r) => r[2] == 1), 'both have a rating after 1 game: ${[for (final r in ratings) (r[1] as num).round()]}');
  check((await sql('select white_rating_after from public.games where rated')).length == 1, 'the game is saved once');

  say('--- rated game between friends: a planned game, with a slow and failing database');
  final a = all[2], b = all[3];
  await sql("insert into public.matches (id, from_user, to_user, variant, base_min, inc_sec, rated, at_once, starts_at, status) "
      "values ('00000000-0000-0000-0000-0000000000aa', '${a.id}', '${b.id}', 'russian', 3, 2, true, true, now(), 'accepted')");
  await trouble(1, .25);
  for (final r in [a, b]) {
    r.want({'t': Msg.matchReady, 'id': '00000000-0000-0000-0000-0000000000aa'});
  }
  check(await until(() async => ended.length == 2, 150), 'the planned game is played to the end');
  final last = ended.values.last;
  check(last.rated ? await until(() async => (await sql('select 1 from public.ratings')).length == 4, 90) : true,
      last.rated ? 'it counts, and the rating arrived in spite of the failures' : 'the ratings could not be read twice: it was played, but does not count');
  await trouble(0, 0);

  say('--- arena: 7 enter, 1 takes it back, 1 never moves, 1 comes late, 1 did not enter');
  await create(owner, 'ARENA', 'arena', min: 4);
  for (final r in all.sublist(0, 7)) {
    await rpc(r, 'join_tournament', 'ARENA');
  }
  await sql("update public.tournaments set starts_at = now() + interval '12 seconds', duration_min = 2 where id = 'ARENA'");
  final cheat = all[5], sleeper = all[6], late = all[7], stranger = all[8];
  sleeper.moves = false;
  for (final r in [...all.sublist(0, 7), stranger]) {
    r.want({'t': Msg.tourJoin, 'id': 'ARENA'});
  }
  await until(() async => cheat.tour != null, 8);
  await rpc(cheat, 'leave_tournament', 'ARENA');
  check(await until(() async => owner.tour?['status'] == 'running', 30), 'it starts by itself');
  check(stranger.errors.contains(ErrorCode.notEntered), 'who did not enter is refused: ${stranger.errors}');
  await trouble(.8, .2);
  say('       (the database is slow and fails from now on)');
  await rpc(late, 'join_tournament', 'ARENA');
  late.want({'t': Msg.tourJoin, 'id': 'ARENA'});
  await Future<void>.delayed(const Duration(seconds: 25));
  unawaited(all[1].lose(const Duration(seconds: 6)));
  say('       (robot 2 loses the network for 6 seconds)');
  await Future<void>.delayed(const Duration(seconds: 12));
  await server.stop();
  say('       (a release: the game server stops)');
  await server.start();
  say('       (and is back)');
  check(await until(() async => await status('ARENA') == 'finished', 240), 'it ends by itself');
  await trouble(0, 0);
  await Future<void>.delayed(const Duration(seconds: 3));
  final names = {for (final r in await sql("select user_id from public.tournament_results where tournament_id = 'ARENA'")) r[0]};
  check(!names.contains(cheat.id) && !names.contains(stranger.id), 'only people with a place are in the table');
  check(names.contains(late.id), 'the late player is in the table');
  await checkTable('ARENA', 'arena');
  for (final r in all) {
    r.wait.clear();
    r.moves = true;
    r.tour = null;
  }

  say('--- swiss: 5 players, 3 rounds, slow and failing database, a release in round 2');
  await create(owner, 'SWISS', 'swiss');
  final five = all.sublist(0, 5);
  for (final r in five) {
    await rpc(r, 'join_tournament', 'SWISS');
  }
  await sql("update public.tournaments set starts_at = now() + interval '8 seconds' where id = 'SWISS'");
  await Future<void>.delayed(const Duration(seconds: 4));
  for (final r in five.sublist(0, 4)) {
    r.want({'t': Msg.tourJoin, 'id': 'SWISS'});
  }
  check(await until(() async => owner.tour?['status'] == 'running', 30), 'it starts by itself');
  await Future<void>.delayed(const Duration(seconds: 15));
  check(owner.tour?['round'] == 0, 'round 1 waits for player 5, who is still opening the app');
  five[4].want({'t': Msg.tourJoin, 'id': 'SWISS'});
  check(await until(() async => owner.tour?['round'] == 1, 15), 'round 1 starts when everybody is here');
  await trouble(.8, .2);
  check(await until(() async => owner.tour?['round'] == 2, 200), 'round 2');
  await Future<void>.delayed(const Duration(seconds: 2));
  await server.stop();
  await server.start();
  say('       (a release in the middle of round 2)');
  check(await until(() async => owner.tour?['round'] == 3, 300), 'round 3');
  check(await until(() async => await status('SWISS') == 'finished', 300), 'it ends by itself');
  await trouble(0, 0);
  await Future<void>.delayed(const Duration(seconds: 3));
  final swiss = ended.values.where((g) => g.tour == 'SWISS').toList();
  check(swiss.length == 6, 'two games in each of 3 rounds (${swiss.length})');
  check({for (final g in swiss) ([g.white, g.black]..sort()).join()}.length == swiss.length, 'nobody met twice');
  final count = {for (final r in five) r.id: swiss.where((g) => g.white == r.id || g.black == r.id).length};
  check(count.values.every((n) => n >= 2), 'everybody plays or rests once: ${count.values}');
  await checkTable('SWISS', 'swiss', byes: {for (final e in count.entries) if (e.value < 3) e.key: 3 - e.value});
  for (final r in all) {
    r.wait.clear();
    r.tour = null;
  }

  say('--- too few players');
  await create(owner, 'SMALL', 'arena', min: 4);
  for (final r in five.sublist(0, 3)) {
    await rpc(r, 'join_tournament', 'SMALL');
  }
  await sql("update public.tournaments set starts_at = now() + interval '6 seconds' where id = 'SMALL'");
  for (final r in five.sublist(0, 3)) {
    r.want({'t': Msg.tourJoin, 'id': 'SMALL'});
  }
  check(await until(() async => owner.tour?['cancelled'] == true, 30), 'the players see that it was called off');
  check(await status('SMALL') == 'cancelled', 'and the database gave everything back');
  check((await sql("select 1 from public.notices where kind = 'tour_cancelled'")).length == 3, 'all three get a message');

  for (final r in all) {
    r.close();
  }
  await server.stop();
  say(problems.isEmpty ? 'THE REHEARSAL PASSED' : 'PROBLEMS:\n  ${problems.join('\n  ')}');
  exit(problems.isEmpty ? 0 : 1);
}
