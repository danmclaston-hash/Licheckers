import 'dart:math';
import 'dart:typed_data';

import 'package:checkers_core/checkers_core.dart';
import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_colorpicker/flutter_colorpicker.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../board_view.dart';
import '../game_controller.dart';
import '../i18n.dart';
import '../layout.dart';
import '../online/sponsor.dart';
import '../piece_brand.dart';
import '../screens/game_screen.dart';
import '../screens/home.dart' show SectionCard;
import '../theme.dart';
import 'advert.dart';
import 'balance.dart';
import 'sponsor_logo.dart';
import 'tournament_rules.dart';
import 'widgets.dart';

/// Design the advertising of a tournament and see it at once on the real
/// pages. Gives back the finished [Advert], or null.
class AdvertScreen extends ConsumerStatefulWidget {
  final Advert start;
  final TournamentDraft tournament;

  /// The owner of Licheckers pays nothing.
  final bool free;
  const AdvertScreen(this.start, this.tournament, {super.key, this.free = false});

  @override
  ConsumerState<AdvertScreen> createState() => _AdvertScreenState();
}

class _AdvertScreenState extends ConsumerState<AdvertScreen> {
  late Advert d = widget.start.copy()
    ..mode = widget.start.mode == SponsorMode.none ? SponsorMode.single : widget.start.mode;

  /// Earlier states, the last one last.
  final _before = <Advert>[];
  String? _lastPart;
  DateTime _lastAt = DateTime(2000);

  /// The brand whose fields are open.
  bool _second = false;
  bool _busy = false;

  /// What the preview shows; null = what fits this screen best.
  AdvertView? _view;
  bool? _dark;

  final _name = TextEditingController(), _link = TextEditingController();
  final _words = TextEditingController(), _darkWords = TextEditingController();

  BrandDraft get _brand => _second && d.half ? d.b : d.a;

  @override
  void initState() {
    super.initState();
    _fill();
  }

  @override
  void dispose() {
    for (final c in [_name, _link, _words, _darkWords]) {
      c.dispose();
    }
    super.dispose();
  }

  void _fill() {
    void put(TextEditingController c, String s) {
      if (c.text != s) c.text = s;
    }

    put(_name, _brand.name);
    put(_link, _brand.link);
    put(_words, _brand.words);
    put(_darkWords, d.darkWords);
  }

  /// Every change goes through here, so Undo always works. Letters typed in
  /// one go are one change.
  void _set(String part, VoidCallback change) {
    final now = DateTime.now();
    if (part != _lastPart || now.difference(_lastAt) > const Duration(seconds: 1)) {
      _before.add(d.copy());
      if (_before.length > 40) _before.removeAt(0);
    }
    _lastPart = part;
    _lastAt = now;
    setState(change);
  }

  void _undo() => setState(() {
        d = _before.removeLast();
        _lastPart = null;
        _fill();
      });

  // ---- pictures

  Future<BrandPicture?> _read(Future<Uint8List?> Function() get) async {
    final l = context.l, say = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    String? wrong;
    try {
      final file = await get();
      if (file != null) return await BrandPicture.read(file);
    } on LogoError catch (e) {
      wrong = logoErrorText(l, e);
    } catch (e) {
      wrong = l.somethingWrong('$e');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
    if (wrong != null && mounted) {
      say
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(wrong)));
    }
    return null;
  }

  Future<Uint8List?> _pick() async {
    final f = await FilePicker.pickFile(type: FileType.image);
    if (f == null) return null;
    final bytes = await f.xFile.readAsBytes();
    final err = logoFileProblem(f.name, bytes.length);
    if (err != null) throw LogoError(err);
    return bytes;
  }

  Future<Uint8List?> _ask() async {
    final l = context.l;
    final c = TextEditingController();
    final link = await showDialog<String>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(l.linkTitle),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
            controller: c,
            autofocus: true,
            keyboardType: TextInputType.url,
            decoration: const InputDecoration(hintText: 'https://example.com/logo.png'),
          ),
          const SizedBox(height: 8),
          Text(l.linkHelp, style: const TextStyle(fontSize: 12)),
        ]),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, c.text), child: Text(l.add)),
        ],
      ),
    );
    return link == null || link.trim().isEmpty ? null : fetchLogo(link);
  }

  Future<void> _logo(Future<Uint8List?> Function() get) async {
    final p = await _read(get);
    if (p == null || !mounted) return;
    _set('picture', () {
      _brand
        ..picture = p
        ..pick = null;
    });
  }

  Future<void> _wallFile() async {
    final p = await _read(_pick);
    if (p == null || !mounted) return;
    _set('wall', () {
      d
        ..wallOwn = p
        ..wallOn = true;
    });
  }

  Future<void> _colour(String part, Color now, void Function(Color) put) async {
    final l = context.l;
    var c = now;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        contentPadding: const EdgeInsets.all(16),
        content: SingleChildScrollView(
          child: HueRingPicker(
              pickerColor: now, enableAlpha: false, portraitOnly: true, onColorChanged: (x) => c = x),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: Text(l.cancel)),
          FilledButton(onPressed: () => Navigator.pop(ctx, true), child: Text(l.adUse)),
        ],
      ),
    );
    if (ok == true && mounted) _set(part, () => put(c.withValues(alpha: 1)));
  }

  // ---- the form

  String? _price(int amount) => widget.free ? null : context.l.adAdds(ugx(amount));

  Widget _swatch(Color c, bool on, VoidCallback tap, {IconData? icon}) => Semantics(
        button: true,
        selected: on,
        child: InkWell(
          onTap: tap,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            width: 44,
            height: 44,
            decoration: BoxDecoration(
              color: c,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                  width: on ? 3 : 1,
                  color: on
                      ? Theme.of(context).colorScheme.onSurface
                      : Theme.of(context).colorScheme.outlineVariant),
            ),
            child: icon == null && !on ? null : Icon(icon ?? Icons.check, size: 20, color: inkOn(c)),
          ),
        ),
      );

  Widget _note(String text, {bool bad = false}) => Padding(
        padding: const EdgeInsets.only(top: 8),
        child: Text(text,
            style: TextStyle(
                fontSize: 13,
                color: bad
                    ? Theme.of(context).colorScheme.error
                    : Theme.of(context).colorScheme.onSurfaceVariant)),
      );

  Widget _choice<T>(T now, Map<T, String> all, void Function(T) put) => Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          for (final e in all.entries)
            ChoiceChip(
                label: Text(e.value), selected: e.key == now, onSelected: (_) => put(e.key)),
        ],
      );

  Widget _about() {
    final l = context.l, x = _brand;
    return SectionCard(
      title: d.half ? null : l.adBrand,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        if (d.half) ...[
          SegmentedButton<bool>(
            segments: [
              ButtonSegment(value: false, label: Text(l.adBrand1, textAlign: TextAlign.center)),
              ButtonSegment(value: true, label: Text(l.adBrand2, textAlign: TextAlign.center)),
            ],
            showSelectedIcon: false,
            selected: {_second},
            onSelectionChanged: (s) => setState(() {
              _second = s.first;
              _fill();
            }),
          ),
          const SizedBox(height: 14),
        ],
        TextField(
          controller: _name,
          maxLength: 24,
          decoration: InputDecoration(labelText: l.adName),
          onChanged: (s) => _set('name', () => x.name = s),
        ),
        TextField(
          controller: _link,
          keyboardType: TextInputType.url,
          autocorrect: false,
          decoration: InputDecoration(
              labelText: l.sponsorLink,
              hintText: 'https://',
              errorText: linkOk(x.link) ? null : l.sponsorLinkBad,
              errorMaxLines: 2),
          onChanged: (s) => _set('link', () => x.link = s),
        ),
        const SizedBox(height: 16),
        Text(l.adPicture, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 8),
        Row(children: [
          Container(
            width: 64,
            height: 64,
            padding: const EdgeInsets.all(4),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
            ),
            child: x.picture == null
                ? const Icon(Icons.image_outlined, color: Colors.black38)
                : Image.memory(x.picture!.file, fit: BoxFit.contain),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Wrap(spacing: 8, runSpacing: 8, children: [
              OutlinedButton.icon(
                  onPressed: _busy ? null : () => _logo(_pick),
                  icon: const Icon(Icons.upload, size: 18),
                  label: Text(l.upload)),
              OutlinedButton.icon(
                  onPressed: _busy ? null : () => _logo(_ask),
                  icon: const Icon(Icons.link, size: 18),
                  label: Text(l.fromLink)),
              if (x.picture != null)
                TextButton(
                    onPressed: () => _set('picture', () {
                          x
                            ..picture = null
                            ..pick = null;
                          if (d.wallPicture == null) d.wallOn = false;
                        }),
                    child: Text(l.remove)),
            ]),
          ),
        ]),
        if (_busy) const Padding(padding: EdgeInsets.only(top: 8), child: LinearProgressIndicator()),
        _note(l.adPictureSub),
        const SizedBox(height: 16),
        Text(d.half ? l.adBrandColours : l.adColour, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 8),
        Wrap(spacing: 8, runSpacing: 8, children: [
          for (final c in {...x.colours, x.colour})
            _swatch(c, c == x.colour, () => _set('colour', () => x.pick = c)),
          _swatch(Theme.of(context).colorScheme.surfaceContainerHigh, false,
              () => _colour('colour', x.colour, (c) => x.pick = c),
              icon: Icons.colorize),
        ]),
      ]),
    );
  }

  Widget _onPieces() {
    final l = context.l, x = _brand;
    final light = !(d.half && _second);
    (String, bool)? fit;
    if (x.print != PieceText.nothing && d.stampOf(light) == null) {
      final sizes = [
        letterSize(d.wordsOf(light)),
        if (!d.half && d.twoWords) letterSize(d.wordsOf(false)),
      ]..sort();
      fit = sizes.first == 0
          ? (l.adNeedWords, true)
          : sizes.first < minLetterSize
              ? (l.adTooSmall, true)
              : sizes.first < goodLetterSize
                  ? (l.adSmall, false)
                  : (l.adFits, false);
    }
    return SectionCard(
      title: l.adPieces,
      trailing: _tag(_price(piecesAddOnUgx), d.paysPieces(light)),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        _choice(x.print, {
          PieceText.nothing: l.adNothing,
          PieceText.words: l.adWords,
          PieceText.logo: l.adLogo,
        }, (p) => _set('print', () => x.print = p)),
        if (x.print == PieceText.logo)
          _note(x.picture == null
              ? l.adLogoNeeds
              : x.picture!.stamp != null
                  ? l.adLogoOk
                  : l.adLogoNo),
        if (x.print == PieceText.words || fit != null) ...[
          const SizedBox(height: 14),
          TextField(
            controller: _words,
            maxLength: maxPieceWords,
            decoration: InputDecoration(labelText: l.adWordsOn, hintText: x.name.trim()),
            onChanged: (s) => _set('words', () => x.words = s),
          ),
          if (!d.half) ...[
            SwitchListTile(
              contentPadding: EdgeInsets.zero,
              title: Text(l.adTwoWords),
              value: d.twoWords,
              onChanged: (v) => _set('two', () => d.twoWords = v),
            ),
            if (d.twoWords)
              TextField(
                controller: _darkWords,
                maxLength: maxPieceWords,
                decoration: InputDecoration(labelText: l.adDarkWords),
                onChanged: (s) => _set('dark words', () => d.darkWords = s),
              ),
          ],
          if (fit != null) _note(fit.$1, bad: fit.$2),
        ],
        const SizedBox(height: 18),
        Text(l.adPieceColours, style: Theme.of(context).textTheme.labelLarge),
        const SizedBox(height: 8),
        _choice(d.pieces, {
          PieceSet.classic: l.adClassic,
          PieceSet.brand: l.adBrandColours,
          if (!d.half) PieceSet.own: l.adOwn,
        }, (p) => _set('pieces', () => d.pieces = p)),
        if (d.pieces == PieceSet.own) ...[
          const SizedBox(height: 12),
          Wrap(spacing: 20, runSpacing: 10, children: [
            for (final (text, c, put) in [
              (l.adLight, d.ownLight, (Color c) => d.ownLight = c),
              (l.adDark, d.ownDark, (Color c) => d.ownDark = c),
            ])
              Row(mainAxisSize: MainAxisSize.min, children: [
                _swatch(c, false, () => _colour(text, c, put), icon: Icons.colorize),
                const SizedBox(width: 8),
                Flexible(child: Text(text)),
              ]),
          ]),
        ],
        if (d.pieces != PieceSet.classic) _note(l.adMoved),
      ]),
    );
  }

  Widget? _tag(String? text, bool on) => text == null
      ? null
      : Tag(text, icon: on ? Icons.check : null, colour: on ? Theme.of(context).colorScheme.primary : null);

  Widget _around() {
    final l = context.l;
    return SectionCard(
      title: l.adWall,
      trailing: _tag(_price(wallAddOnUgx), d.wallPicture != null),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        SwitchListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(l.adWallSub),
          value: d.wallPicture != null,
          onChanged: _busy
              ? null
              : (v) => v && d.wallOwn == null && d.a.picture == null
                  ? _wallFile()
                  : _set('wall', () => d.wallOn = v),
        ),
        if (d.wallPicture != null)
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: TextButton.icon(
                onPressed: _busy ? null : _wallFile,
                icon: const Icon(Icons.image_outlined, size: 18),
                label: Text(l.adWallOther)),
          ),
      ]),
    );
  }

  /// The same numbers that the app of a player works with.
  List<(String, bool)> _checks(ThemeData base) {
    final l = context.l;
    final pieces = sponsorPieces(d.pieceColourOf(true), d.pieceColourOf(false), d.board);
    final board = {for (final c in boardChecks(d.board, pieces)) c.kind: c.ok};
    final theme = skinTheme(base, d.a.colour).colorScheme;
    final texts = [theme.surface, theme.surfaceContainer, theme.surfaceContainerHigh, theme.primaryContainer]
            .every((b) =>
                contrastRatio(theme.primary, b) >= minTextContrast &&
                contrastRatio(theme.onSurface, b) >= minTextContrast &&
                contrastRatio(theme.onSurfaceVariant, b) >= minTextContrast) &&
        contrastRatio(theme.onPrimary, theme.primary) >= minTextContrast;
    return [
      (l.adcText, texts),
      (l.adcLight, board[CheckKind.whiteOnDark]!),
      (l.adcDark, board[CheckKind.blackOnDark]!),
      (l.adcSides, board[CheckKind.sidesApart]!),
      if (d.wallPicture != null) (l.adcCalm, true), // [calm] covers until it is
    ];
  }

  Widget _check(ThemeData base) {
    final l = context.l, t = Theme.of(context);
    Widget line(String text, bool ok) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Icon(ok ? Icons.check_circle : Icons.error,
                size: 20, color: ok ? t.colorScheme.primary : t.colorScheme.error),
            const SizedBox(width: 10),
            Expanded(child: Text(text, style: TextStyle(color: ok ? null : t.colorScheme.error))),
          ]),
        );
    return SectionCard(
      title: l.adSee,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (final (text, ok) in _checks(base)) line(text, ok),
        for (final i in d.issues)
          line(
              '${d.half ? '${i.first ? l.adBrand1 : l.adBrand2}: ' : ''}'
              '${switch (i.issue) {
                AdvertIssue.name => l.adNeedName,
                AdvertIssue.link => l.sponsorLinkBad,
                AdvertIssue.words => l.adNeedWords,
                AdvertIssue.tooSmall => l.adTooSmall,
              }}',
              false),
      ]),
    );
  }

  Widget _form(ThemeData base) {
    final l = context.l;
    return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      if (!widget.free) Padding(
        padding: const EdgeInsets.fromLTRB(4, 0, 4, 12),
        child: Text(l.adTryFree),
      ),
      SectionCard(
        child: Column(crossAxisAlignment: CrossAxisAlignment.start, children: [
          _choice(d.mode, {SponsorMode.single: l.adOne, SponsorMode.half: l.adTwo}, (m) => _set('mode', () {
                d.mode = m;
                _second = false;
                if (m == SponsorMode.half && d.pieces == PieceSet.own) d.pieces = PieceSet.brand;
                _fill();
              })),
          if (d.half && !widget.free) _note(l.adTwoSub(ugx(themeFeeUgx))),
        ]),
      ),
      _about(),
      _onPieces(),
      _around(),
      SectionCard(
        title: l.adBoard,
        child: _choice(d.boardId, {for (final b in advertBoards) b: boardName(l, b)},
            (b) => _set('board', () => d.boardId = b)),
      ),
      _check(base),
    ]);
  }

  // ---- the page

  @override
  Widget build(BuildContext context) {
    final l = context.l, base = Theme.of(context);
    final dark = _dark ?? base.brightness == Brightness.dark;
    final ready = d.issues.isEmpty;
    final sponsor = Sponsor.preview(d, placeholder: l.adBrand)!;
    final wide = MediaQuery.sizeOf(context).width >= kWideBreakpoint;
    final view = _view ?? (wide ? AdvertView.game : AdvertView.board);
    final show = Column(mainAxisSize: MainAxisSize.min, children: [
      Row(children: [
        Expanded(
          child: SegmentedButton<AdvertView>(
            segments: [
              ButtonSegment(value: AdvertView.board, label: Text(l.board)),
              ButtonSegment(value: AdvertView.game, label: Text(l.adGame)),
              ButtonSegment(value: AdvertView.page, label: Text(l.adPage)),
            ],
            showSelectedIcon: false,
            selected: {view},
            onSelectionChanged: (s) => setState(() => _view = s.first),
          ),
        ),
        IconButton(
          tooltip: dark ? l.themeLight : l.themeDark,
          onPressed: () => setState(() => _dark = !dark),
          icon: Icon(dark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
        ),
      ]),
      const SizedBox(height: 8),
      Flexible(
        child: AdvertPreview(sponsor,
            tournament: widget.tournament, view: view, brightness: dark ? Brightness.dark : Brightness.light),
      ),
    ]);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.adDesign),
        actions: [
          IconButton(
              tooltip: l.undo,
              onPressed: _before.isEmpty ? null : _undo,
              icon: const Icon(Icons.undo)),
        ],
      ),
      body: SafeArea(
        child: LayoutBuilder(builder: (context, box) {
          if (wide) {
            return Row(mainAxisAlignment: MainAxisAlignment.center, crossAxisAlignment: CrossAxisAlignment.start, children: [
              Flexible(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(20),
                  child: ConstrainedBox(constraints: const BoxConstraints(maxWidth: 560), child: _form(base)),
                ),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(0, 20, 24, 20),
                child: SizedBox(width: 360, child: show),
              ),
            ]);
          }
          // On a phone the picture stays above, so every change is seen.
          final keyboard = MediaQuery.viewInsetsOf(context).bottom > 0;
          return Column(children: [
            SizedBox(
              height: box.maxHeight * (keyboard ? .4 : .46),
              child: Padding(padding: const EdgeInsets.fromLTRB(12, 4, 12, 8), child: show),
            ),
            const Divider(height: 1),
            Expanded(
              child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(12, 12, 12, 16), child: _form(base)),
            ),
          ]);
        }),
      ),
      bottomNavigationBar: Material(
        color: base.colorScheme.surfaceContainer,
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 10, 16, 10),
            child: Row(children: [
              Expanded(
                child: Text(widget.free ? l.free : ugx(d.fee),
                    style: base.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800)),
              ),
              const SizedBox(width: 12),
              Expanded(
                flex: 2,
                child: FilledButton(
                  onPressed: ready && !_busy ? () => Navigator.pop(context, d) : null,
                  child: Text(l.adUse, textAlign: TextAlign.center, maxLines: 2),
                ),
              ),
            ]),
          ),
        ),
      ),
    );
  }
}

/// The look of an advert that waits for the owner, before anybody sees it.
/// Only the owner opens it (English, like the other owner pages).
class AdvertLook extends StatelessWidget {
  final String name, variant;
  final Sponsor sponsor;
  const AdvertLook(this.name, this.sponsor, this.variant, {super.key});

  @override
  Widget build(BuildContext context) {
    final t = TournamentDraft()
      ..name = name
      ..variantId = variant
      ..poolUgx = 0;
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
            title: Text(name),
            bottom: const TabBar(tabs: [Tab(text: 'Game'), Tab(text: 'Page')])),
        body: TabBarView(children: [
          for (final view in [AdvertView.game, AdvertView.page])
            Padding(
              padding: const EdgeInsets.all(12),
              child: AdvertPreview(sponsor,
                  tournament: t, view: view, brightness: Theme.of(context).brightness),
            ),
        ]),
      ),
    );
  }
}

/// The board alone, or a whole page.
enum AdvertView { board, game, page }

/// The real pages on a small phone, with the look of [sponsor].
class AdvertPreview extends ConsumerStatefulWidget {
  final Sponsor sponsor;
  final TournamentDraft tournament;
  final AdvertView view;
  final Brightness brightness;
  const AdvertPreview(this.sponsor,
      {super.key, required this.tournament, required this.view, required this.brightness});

  @override
  ConsumerState<AdvertPreview> createState() => _AdvertPreviewState();
}

class _AdvertPreviewState extends ConsumerState<AdvertPreview> {
  static const _phone = Size(360, 760);
  final _game = GameController();

  @override
  void initState() {
    super.initState();
    final t = widget.tournament;
    _game.start(GameSetup(Variants.byId(t.variantId), null, white,
        clock: TimeControl(t.baseMin, t.incSec)));
  }

  @override
  void dispose() {
    _game.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.view == AdvertView.board) return _board();
    final page = widget.view == AdvertView.page ? _tournament() : GameScreen(session: _game);
    return LayoutBuilder(builder: (context, box) {
      // As wide as there is room for; a phone in the hand scrolls the rest.
      final width = box.maxWidth.clamp(200.0, 340.0);
      return SingleChildScrollView(
        child: Center(
          child: Container(
            width: width,
            height: width * _phone.height / _phone.width,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24), border: Border.all(width: 5, color: const Color(0xFF111111))),
            foregroundDecoration: BoxDecoration(
                borderRadius: BorderRadius.circular(24), border: Border.all(width: 5, color: const Color(0xFF111111))),
            child: FittedBox(
              fit: BoxFit.cover,
              child: SizedBox.fromSize(
                size: _phone,
                child: MediaQuery(
                  data: MediaQuery.of(context).copyWith(
                      size: _phone, padding: EdgeInsets.zero, viewPadding: EdgeInsets.zero, viewInsets: EdgeInsets.zero),
                  child: ExcludeFocus(
                    child: ExcludeSemantics(
                      child: IgnorePointer(
                        child: Theme(
                          data: appTheme(widget.brightness),
                          child: SponsorFrame(widget.sponsor, child: page),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    });
  }

  /// The strip and both sides of the board: all of it fits above the form.
  Widget _board() => LayoutBuilder(
        builder: (context, box) => Align(
          alignment: Alignment.topCenter,
          child: SizedBox(
            width: box.maxWidth,
            height: min(box.maxHeight, box.maxWidth + 60),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Theme(
                data: appTheme(widget.brightness),
                child: MediaQuery.removePadding(
                  context: context,
                  removeTop: true,
                  child: SponsorFrame(
                    widget.sponsor,
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(8, 4, 8, 8),
                      child: Builder(builder: (context) {
                        final look = SponsorPieces.of(context)!;
                        return BoardView(
                            position: _game.game!.position,
                            theme: look.board!,
                            style: look.style!,
                            brand: look.brand,
                            squareNames: SquareNames.off);
                      }),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
      );

  Widget _tournament() => Builder(builder: (context) {
        final l = context.l, t = Theme.of(context), d = widget.tournament;
        final prizes = prizeAmounts(d.poolUgx, d.percents);
        return Scaffold(
          appBar: AppBar(title: Text(d.name.trim().isEmpty ? l.tournamentName : d.name.trim())),
          body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(children: [
              SectionCard(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  Wrap(spacing: 6, runSpacing: 6, children: [
                    Tag(clockText(l, d), icon: Icons.timer_outlined),
                    Tag(formatName(l, d.format), icon: Icons.groups_outlined),
                    Tag(variantName(l, d.variantId), icon: Icons.grid_on),
                  ]),
                  const SizedBox(height: 12),
                  Text(l.startsIn(timeLeft(l, const Duration(minutes: 42))),
                      style: t.textTheme.headlineSmall?.copyWith(color: t.colorScheme.primary)),
                  const SizedBox(height: 12),
                  FilledButton(onPressed: () {}, child: Text(l.join)),
                ]),
              ),
              if (d.poolUgx > 0)
                SectionCard(
                  title: l.prizes,
                  child: Column(children: [
                    for (final (i, p) in prizes.indexed)
                      Row(children: [
                        Expanded(child: Text(placeLabel(l, i + 1))),
                        Text(ugx(p),
                            style: TextStyle(fontWeight: FontWeight.w800, color: t.colorScheme.primary)),
                      ]),
                  ]),
                ),
              Text(l.pointsLine, style: TextStyle(color: t.colorScheme.onSurfaceVariant)),
            ]),
          ),
        );
      });
}
