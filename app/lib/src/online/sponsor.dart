import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:url_launcher/url_launcher.dart';

import '../i18n.dart';
import '../tournament/sponsor_logo.dart';
import '../tournament/tournament_rules.dart';
import '../tournament/widgets.dart';
import 'config.dart';

/// One brand of a sponsored tournament.
class Brand {
  final String name;
  final Color colour;

  /// Path in the "sponsors" picture store, or null.
  final String? logo;
  final Uri? link;

  /// The name is written on this brand's pieces.
  final bool onPieces;
  const Brand(this.name, this.colour, {this.logo, this.link, this.onPieces = false});

  String? get logoUrl =>
      logo == null ? null : '${OnlineConfig.supabaseUrl}/storage/v1/object/public/sponsors/$logo';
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
  const Sponsor(this.a, this.b, this.state, {this.note});

  bool get approved => state == SponsorState.approved;

  /// The names on the white and the black pieces.
  String? get whiteLabel => a.onPieces ? a.name : null;
  String? get blackLabel => (b ?? a).onPieces ? (b ?? a).name : null;

  static Sponsor? fromRow(Map<String, dynamic> row) {
    final s = row['sponsor'] as Map<String, dynamic>?;
    if (s == null) return null;
    Brand brand(String x) {
      final hex = s['colour$x'] as String?;
      final link = s['link$x'] as String?;
      return Brand(
        s['name$x'] as String? ?? '',
        hex == null || !hex.startsWith('#')
            ? const Color(0xFF1976D2)
            : Color(0xFF000000 | int.parse(hex.substring(1), radix: 16)),
        logo: s['logo$x'] as String?,
        link: link == null ? null : Uri.tryParse(link),
        onPieces: s['pieces$x'] == true,
      );
    }

    return Sponsor(
      brand('A'),
      s['mode'] == 'half' ? brand('B') : null,
      switch (row['sponsor_state']) {
        'approved' => SponsorState.approved,
        'refused' => SponsorState.refused,
        _ => SponsorState.waiting,
      },
      note: row['sponsor_note'] as String?,
    );
  }
}

String _hex(Color c) => '#${(c.toARGB32() & 0xFFFFFF).toRadixString(16).padLeft(6, '0')}';

class SponsorApi {
  SupabaseClient get _sb => Supabase.instance.client;

  /// Puts the pictures into the store and gives what the database keeps.
  Future<Map<String, Object?>?> prepare(TournamentDraft d) async {
    if (d.sponsor == SponsorMode.none) return null;
    final half = d.sponsor == SponsorMode.half;
    String? link(String s) => s.trim().isEmpty ? null : s.trim();
    return {
      'mode': d.sponsor.name,
      'nameA': d.sponsorA.trim(),
      'colourA': _hex(d.sponsorColourA),
      'piecesA': d.piecesA,
      'linkA': ?link(d.linkA),
      if (d.logoA case final x?) 'logoA': await _upload(x),
      if (half) ...{
        'nameB': d.sponsorB.trim(),
        'colourB': _hex(d.sponsorColourB),
        'piecesB': d.piecesB,
        'linkB': ?link(d.linkB),
        if (d.logoB case final x?) 'logoB': await _upload(x),
      },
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

/// The names on the pieces inside a sponsored tournament (read by the board
/// of the game screen).
class SponsorPieces extends InheritedWidget {
  final String? white, black;

  /// A sponsor pays for the look of this page.
  final bool on;
  const SponsorPieces(
      {super.key, this.on = false, this.white, this.black, required super.child});

  static SponsorPieces? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<SponsorPieces>();

  @override
  bool updateShouldNotify(SponsorPieces old) => 
      old.on != on || old.white != white || old.black != black;
}

/// Everything inside a sponsored tournament (its page and its games) wears
/// the sponsor's colours, with one quiet strip above the page. Outside, the
/// app is normal. It never covers the board and never moves.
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
    final base = Theme.of(context);
    // The same shape with and without a sponsor, so the page keeps its state.
    return Theme(
      data: on ? skinTheme(base, s.a.colour) : base,
      child: SponsorPieces(
        on: on,
        white: on ? s.whiteLabel : null,
        black: on ? s.blackLabel : null,
        child: Column(children: [
          if (on)
            Material(
              color: base.colorScheme.surface,
              child: SafeArea(
                bottom: false,
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(8, 4, 8, 2),
                  child: SponsorStrips(s, onOpen: (link) {
                    _tell(id!, tapped: true);
                    unawaited(launchUrl(link, mode: LaunchMode.externalApplication));
                  }),
                ),
              ),
            )
          else
            const SizedBox.shrink(),
          Expanded(
            child: MediaQuery.removePadding(context: context, removeTop: on, child: widget.child),
          ),
        ]),
      ),
    );
  }
}

/// One strip, or two side by side.
class SponsorStrips extends StatelessWidget {
  final Sponsor s;
  final void Function(Uri link)? onOpen;
  const SponsorStrips(this.s, {super.key, this.onOpen});

  @override
  Widget build(BuildContext context) {
    Widget strip(Brand b) => InkWell(
          borderRadius: BorderRadius.circular(8),
          onTap: b.link == null || onOpen == null ? null : () => onOpen!(b.link!),
          child: SponsorStrip(context.l.presentedBy(b.name), b.colour, logoUrl: b.logoUrl),
        );
    return Row(children: [
      Expanded(child: strip(s.a)),
      if (s.b case final b?) ...[const SizedBox(width: 6), Expanded(child: strip(b))],
    ]);
  }
}
