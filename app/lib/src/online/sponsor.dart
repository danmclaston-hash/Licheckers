import 'dart:async';
import 'dart:math';
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../i18n.dart';
import '../piece_brand.dart';
import '../theme.dart';
import '../tournament/advert.dart';
import '../tournament/balance.dart';
import '../tournament/sponsor_logo.dart';
import '../tournament/widgets.dart';
import 'config.dart';

/// One brand of a sponsored tournament.
class Brand {
  final String name;
  final Color colour;
  final ImageProvider? logo;
  final Uri? link;
  const Brand(this.name, this.colour, {this.logo, this.link});

  static Brand? fromJson(Map<String, dynamic>? j) => j == null
      ? null
      : Brand(j['name'] as String? ?? '', _colour(j['colour']) ?? sponsorBlue,
          logo: _picture(j['logo']));
}

const sponsorBlue = Color(0xFF1976D2);

Color? _colour(Object? hex) => hex is String && RegExp(r'^#[0-9a-f]{6}$').hasMatch(hex)
    ? Color(0xFF000000 | int.parse(hex.substring(1), radix: 16))
    : null;

String _hex(Color c) => '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

/// A picture in the "sponsors" store.
ImageProvider? _picture(Object? path) => path is String
    ? NetworkImage('${OnlineConfig.supabaseUrl}/storage/v1/object/public/sponsors/$path')
    : null;

/// What a sponsor puts on the pieces of one side.
class SideLook {
  final String words;
  final ImageProvider? stamp;

  /// The wish of the host. The app moves it when the sides would look alike.
  final Color? colour;
  const SideLook({this.words = '', this.stamp, this.colour});
}

enum SponsorState { waiting, approved, refused }

/// The sponsor of an online tournament (one brand, or two that share it).
/// Players see it only after the owner of Licheckers approved it.
class Sponsor {
  final Brand a;
  final Brand? b;
  final SponsorState state;

  /// Why it was refused.
  final String? note;

  /// The pieces of the light and of the dark side; null = the classic ones.
  final SideLook? light, dark;

  /// A small soft picture for behind the pages.
  final ImageProvider? wall;

  /// The board of everybody in this tournament.
  final String board;
  const Sponsor(this.a, this.b, this.state,
      {this.note, this.light, this.dark, this.wall, this.board = 'timber'});

  bool get approved => state == SponsorState.approved;
  List<Brand> get brands => [a, ?b];

  static Sponsor? fromRow(Map<String, dynamic> row) {
    final s = row['sponsor'] as Map<String, dynamic>?;
    if (s == null) return null;
    Brand brand(String x) {
      final link = s['link$x'] as String?;
      return Brand(s['name$x'] as String? ?? '', _colour(s['colour$x']) ?? sponsorBlue,
          logo: _picture(s['logo$x']), link: link == null ? null : Uri.tryParse(link));
    }

    // One brand pays for both sides; two brands have a side each.
    final half = s['mode'] == 'half';
    final paidA = s['piecesA'] == true, paidB = half ? s['piecesB'] == true : paidA;
    String words(String x) =>
        s['words$x'] as String? ?? (s['stamp$x'] == null ? s['name$x'] as String? ?? '' : '');
    return Sponsor(
      brand('A'),
      half ? brand('B') : null,
      switch (row['sponsor_state']) {
        'approved' => SponsorState.approved,
        'refused' => SponsorState.refused,
        _ => SponsorState.waiting,
      },
      note: row['sponsor_note'] as String?,
      light: paidA
          ? SideLook(words: words('A'), stamp: _picture(s['stampA']), colour: _colour(s['pieceA']))
          : null,
      dark: paidB
          ? SideLook(
              words: half ? words('B') : s['wordsB'] as String? ?? words('A'),
              stamp: _picture(s[half ? 'stampB' : 'stampA']),
              colour: _colour(s['pieceB']))
          : null,
      wall: _picture(s['wall']),
      board: s['board'] as String? ?? 'timber',
    );
  }

  /// What the host sees while designing: the same look, nothing in the store.
  static Sponsor? preview(Advert d, {required String placeholder}) {
    if (d.mode == SponsorMode.none) return null;
    ImageProvider? memory(Uint8List? file) => file == null ? null : MemoryImage(file);
    Brand brand(BrandDraft x) => Brand(x.name.trim().isEmpty ? placeholder : x.name.trim(), x.colour,
        logo: memory(x.picture?.file));
    SideLook? side(bool light) => d.paysPieces(light)
        ? SideLook(
            words: d.wordsOf(light), stamp: memory(d.stampOf(light)), colour: d.pieceColourOf(light))
        : null;
    return Sponsor(brand(d.a), d.half ? brand(d.b) : null, SponsorState.approved,
        light: side(true), dark: side(false), wall: memory(d.wallPicture?.wall), board: d.boardId);
  }
}

class SponsorApi {
  SupabaseClient get _sb => Supabase.instance.client;

  /// Puts the pictures into the store and gives what the database keeps.
  Future<Map<String, Object?>?> prepare(Advert d) async {
    if (d.mode == SponsorMode.none) return null;
    Future<Map<String, Object?>> brand(BrandDraft x, String s, bool light) async => {
          'name$s': x.name.trim(),
          'colour$s': _hex(x.colour),
          'pieces$s': d.paysPieces(light),
          if (x.link.trim().isNotEmpty) 'link$s': x.link.trim(),
          if (x.picture case final p?) 'logo$s': await _upload(p.file),
          if (d.paysPieces(light))
            if (d.stampOf(light) case final stamp?) 'stamp$s': await _upload(stamp),
        };
    return {
      'mode': d.mode.name,
      ...await brand(d.a, 'A', true),
      if (d.half) ...await brand(d.b, 'B', false),
      for (final (s, light) in const [('A', true), ('B', false)])
        if (d.paysPieces(light)) ...{
          'words$s': d.wordsOf(light),
          if (d.pieceColourOf(light) case final c?) 'piece$s': _hex(c),
        },
      if (d.wallPicture case final p?) 'wall': await _upload(p.wall),
      'board': d.boardId,
    };
  }

  Future<String> _upload(Uint8List bytes) async {
    final type = pictureType(bytes);
    if (type == null) throw const LogoError(LogoIssue.type);
    final r = Random.secure();
    final name = List.generate(20, (_) => r.nextInt(16).toRadixString(16)).join();
    final path = '${_sb.auth.currentUser!.id}/$name.$type';
    await _sb.storage.from('sponsors').uploadBinary(path, bytes,
        fileOptions: FileOptions(
            contentType: 'image/${type == 'jpg' ? 'jpeg' : type}', cacheControl: '31536000'));
    return path;
  }

  Future<Sponsor?> of(String tournament) async {
    final row = await _sb
        .from('tournaments')
        .select('sponsor, sponsor_state, sponsor_note')
        .eq('id', tournament)
        .maybeSingle();
    return row == null ? null : Sponsor.fromRow(row);
  }

  Future<void> seen(String tournament, {bool tapped = false}) =>
      _sb.rpc('sponsor_seen', params: {'p_tournament': tournament, 'p_tapped': tapped});

  /// For the host: how many players saw it and opened the link.
  Future<({int seen, int tapped})?> report(String tournament) async {
    final m = await _sb.rpc('sponsor_report', params: {'p_tournament': tournament});
    if (m is! Map) return null;
    return (seen: (m['seen'] as num).toInt(), tapped: (m['tapped'] as num).toInt());
  }
}

final sponsorApiProvider = Provider<SponsorApi>((_) => SponsorApi());

final sponsorProvider = FutureProvider.family<Sponsor?, String>((ref, tournament) async =>
    OnlineConfig.accounts ? ref.read(sponsorApiProvider).of(tournament) : null);

final sponsorReportProvider = FutureProvider.autoDispose
    .family<({int seen, int tapped})?, String>((ref, t) => ref.read(sponsorApiProvider).report(t));

/// The board and the pieces inside a sponsored tournament (read by the game
/// screen).
class SponsorPieces extends InheritedWidget {
  /// A sponsor pays for the look of this page.
  final bool on;
  final BoardTheme? board;
  final PieceStyle? style;
  final PieceBrand? brand;
  const SponsorPieces(
      {super.key, this.on = false, this.board, this.style, this.brand, required super.child});

  static SponsorPieces? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SponsorPieces>();

  @override
  bool updateShouldNotify(SponsorPieces old) =>
      old.on != on || old.board != board || old.style != style || old.brand != brand;
}

/// Everything inside a sponsored tournament (its page and its games) wears
/// the sponsor's look, with one quiet strip above the page. Outside, the app
/// is normal. It never covers the board and never moves.
class SponsorLook extends ConsumerStatefulWidget {
  final String? tournament;
  final Widget child;
  const SponsorLook({super.key, required this.tournament, required this.child});

  @override
  ConsumerState<SponsorLook> createState() => _SponsorLookState();
}

class _SponsorLookState extends ConsumerState<SponsorLook> {
  /// Told the database already in this run (it counts a player only once).
  static final _told = <String>{};

  void _tell(String id, {bool tapped = false}) {
    if (!_told.add('$id $tapped')) return;
    unawaited(ref
        .read(sponsorApiProvider)
        .seen(id, tapped: tapped)
        .catchError((Object e) => debugPrint('sponsor: $e')));
  }

  @override
  Widget build(BuildContext context) {
    final id = widget.tournament;
    final s = id == null ? null : ref.watch(sponsorProvider(id)).valueOrNull;
    final on = s != null && s.approved;
    if (on) _tell(id!);
    return SponsorFrame(
      on ? s : null,
      onOpen: (link) {
        _tell(id!, tapped: true);
        unawaited(launchUrl(link, mode: LaunchMode.externalApplication));
      },
      child: widget.child,
    );
  }
}

/// The look itself: for the players, and for the host who designs it.
class SponsorFrame extends StatefulWidget {
  final Sponsor? sponsor;
  final void Function(Uri link)? onOpen;
  final Widget child;
  const SponsorFrame(this.sponsor, {super.key, this.onOpen, required this.child});

  @override
  State<SponsorFrame> createState() => _SponsorFrameState();
}

class _SponsorFrameState extends State<SponsorFrame> {
  final _pictures = <ImageProvider, ui.Image?>{};

  /// The points of the wall picture (RGBA), to work out its cover.
  Uint8List? _wall;
  ImageProvider? _wallOf;

  /// Loads a picture once, and draws the page again when it is there.
  ui.Image? _image(ImageProvider? p) {
    if (p == null) return null;
    if (_pictures.containsKey(p)) return _pictures[p];
    _pictures[p] = null;
    final stream = p.resolve(ImageConfiguration.empty);
    late final ImageStreamListener listener;
    listener = ImageStreamListener((info, now) {
      stream.removeListener(listener);
      if (!mounted) return info.dispose();
      _pictures[p] = info.image;
      if (!now) setState(() {}); // now: we are still building the page
    }, onError: (Object e, _) {
      stream.removeListener(listener);
      debugPrint('sponsor picture: $e'); // the page works without it
    });
    stream.addListener(listener);
    return _pictures[p];
  }

  Uint8List? _wallPoints(ImageProvider? p) {
    final image = _image(p);
    if (image == null) return null;
    if (_wallOf != p) {
      _wallOf = p;
      _wall = null;
      unawaited(image.toByteData(format: ui.ImageByteFormat.rawStraightRgba).then((d) {
        if (mounted && _wallOf == p && d != null) setState(() => _wall = d.buffer.asUint8List());
      }));
    }
    return _wall;
  }

  ({Color cover, Backdrop result})? _calm;
  Object? _calmOf;

  /// Worked out once for each picture, colour and mode.
  ({Color cover, Backdrop result})? _cover(Sponsor s, ThemeData base, BoardTheme board) {
    final points = _wallPoints(s.wall);
    if (points == null) return null;
    final key = (points, s.a.colour, base.brightness, base.colorScheme.onSurface, board.id);
    if (_calmOf != key) {
      _calmOf = key;
      _calm = calm(points,
          brand: s.a.colour,
          ink: base.colorScheme.onSurface,
          dark: base.brightness == Brightness.dark,
          boardLight: mixed(board.lightA, board.lightB, .5).computeLuminance());
    }
    return _calm;
  }

  @override
  void dispose() {
    for (final i in _pictures.values) {
      i?.dispose();
    }
    super.dispose();
  }

  // The same pieces as long as the colours are the same: the board draws
  // every piece only once for each style.
  PieceStyle? _style;
  (Color?, Color?, String)? _styleOf;

  PieceStyle _pieces(Sponsor s, BoardTheme board) {
    final key = (s.light?.colour, s.dark?.colour, board.id);
    if (key != _styleOf || _style == null) {
      _styleOf = key;
      _style = sponsorPieces(s.light?.colour, s.dark?.colour, board);
    }
    return _style!;
  }

  @override
  Widget build(BuildContext context) {
    final s = widget.sponsor, on = s != null;
    final base = Theme.of(context);
    final board = on ? boardThemeById(s.board) : null;
    final calmed = on ? _cover(s, base, board!) : null;
    PieceMark? mark(SideLook? side) => side == null || (side.words.isEmpty && side.stamp == null)
        ? null
        : PieceMark(words: side.words, stamp: _image(side.stamp));
    final skin = on ? skinTheme(base, s.a.colour, wall: calmed?.result) : base;
    // The same shape with and without a sponsor, so the page keeps its state.
    return Theme(
      data: skin,
      child: SponsorPieces(
        on: on,
        board: board,
        style: on ? _pieces(s, board!) : null,
        brand: on ? PieceBrand(light: mark(s.light), dark: mark(s.dark)) : null,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: on ? skin.colorScheme.surface : null,
            image: calmed == null
                ? null
                : DecorationImage(
                    image: s!.wall!,
                    fit: BoxFit.cover,
                    filterQuality: FilterQuality.high,
                    colorFilter: ColorFilter.mode(calmed.cover, BlendMode.srcOver)),
          ),
          child: Column(children: [
            if (on)
              SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 8, 2),
                  child: Material(
                      type: MaterialType.transparency, child: BrandStrips(s.brands, onOpen: widget.onOpen)),
                ),
              )
            else
              const SizedBox.shrink(),
            Expanded(
              child: MediaQuery.removePadding(context: context, removeTop: on, child: widget.child),
            ),
          ]),
        ),
      ),
    );
  }
}

/// The pieces in the wished colours, moved as little as needed so that nobody
/// mixes up the two sides. Without a wish: the classic ones.
PieceStyle sponsorPieces(Color? light, Color? dark, BoardTheme board) {
  const classic = edgedPieces;
  if (light == null && dark == null) return classic;
  // The lighter of the two dark squares is the hardest for a light piece.
  final square = board.darkA.computeLuminance() > board.darkB.computeLuminance()
      ? board.darkA
      : board.darkB;
  final c = pieceColours(light ?? mixed(classic.whiteA, classic.whiteB, .5),
      dark ?? mixed(classic.blackA, classic.blackB, .5), square);
  return tintedPieces(c.light, c.dark);
}

/// One strip, or two side by side. Without [onOpen] they are only shown.
class BrandStrips extends StatelessWidget {
  final List<Brand> brands;
  final void Function(Uri link)? onOpen;
  const BrandStrips(this.brands, {super.key, this.onOpen});

  @override
  Widget build(BuildContext context) => Row(children: [
        for (final (i, b) in brands.indexed) ...[
          if (i > 0) const SizedBox(width: 6),
          Expanded(
            child: InkWell(
              borderRadius: BorderRadius.circular(8),
              onTap: b.link == null || onOpen == null ? null : () => onOpen!(b.link!),
              // Two brands have half the room each: the name matters most.
              child: SponsorStrip(brands.length > 1 ? b.name : context.l.presentedBy(b.name), b.colour,
                  logo: b.logo),
            ),
          ),
        ],
      ]);
}
