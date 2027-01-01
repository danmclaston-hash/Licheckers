import 'dart:async';
import 'dart:math';

import 'package:checkers_core/checkers_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:licheckers_shared/licheckers_shared.dart' show PlayerInfo;

import 'package:flutter/services.dart';

import '../board_session.dart';
import '../art.dart';
import '../avatar.dart';
import '../board_view.dart';
import '../friends/player_screen.dart';
import '../game_controller.dart';
import '../i18n.dart';
import '../layout.dart';
import '../online/sponsor.dart' show SponsorPieces;
import 'settings_screen.dart' show openBoardSettings;
import '../places.dart';
import '../settings.dart';
import '../sounds.dart';
import '../theme.dart';
import 'review_screen.dart';

/// The game. Focus mode: the two players (with clocks), the board, a strip
/// of moves, one status line and one row of buttons, all kept together
/// right around the board. Wide screens also get the full move list.
///
/// The same screen shows games on this device and online games: it only
/// talks to a [BoardSession]. [session] null = the game on this device.
class GameScreen extends ConsumerStatefulWidget {
  final BoardSession? session;

  /// The row of buttons under the board (default: undo/resign/play again).
  final Widget Function(BuildContext context, BoardSession s)? actions;

  /// Extra panel (the chat in online games).
  final Widget? panel;
  const GameScreen({super.key, this.session, this.actions, this.panel});

  @override
  ConsumerState<GameScreen> createState() => _GameScreenState();
}

class _GameScreenState extends ConsumerState<GameScreen> {
  /// The player turned the board around by hand.
  bool _flip = false;

  @override
  Widget build(BuildContext context) {
    final local = widget.session == null ? ref.watch(gameProvider) : null;
    final c = widget.session ?? local!;
    final s = ref.watch(settingsProvider);
    if (local != null) {
      local.animMs = s.shownAnimMs;
      local.onSound = Sounds.instance.play;
    }
    c.premoveEnabled = s.premove;
    c.autoCapture = s.autoCapture;
    c.confirmMoves = s.confirmMoves;
    return ListenableBuilder(
        listenable: c, builder: (context, _) => _build(context, c, s));
  }

  Widget _build(BuildContext context, BoardSession c, AppSettings s) {
    final l = context.l;
    final game = c.game;
    if (game == null) {
      return Scaffold(body: Center(child: Text(l.noGame)));
    }
    final viewing = c.viewIndex != null;
    final bottom = _flip ? 1 - c.bottomSide : c.bottomSide;
    final over = c.result != GameResult.ongoing;
    String name(int side) => c.playerName(l, side);
    final sponsor = SponsorPieces.of(context);
    // Whoever needs high contrast keeps it, also in an advertised tournament.
    final look = sponsor?.on == true && !s.highContrast ? sponsor : null;
    final style = look?.style ?? s.shownPieces;
    // A sponsor pays for the look of a tournament, so no table there.
    final place = sponsor?.on == true ? null : s.shownPlace;

    Widget bar(int side) => _PlayerBar(
          name: name(side),
          note: c.playerNote(l, side),
          account: c.playerAccount(side),
          side: side,
          style: style,
          active: !over && game.position.turn == side,
          thinking: c.thinking && game.position.turn == side,
          taken: _startCount(game.rules) -
              game.position.count(side == white ? bMan : wMan) -
              game.position.count(side == white ? bKing : wKing),
          clock: c.hasClock ? _ClockFace(session: c, side: side) : null,
        );

    Widget board(double side) => SizedBox(
          width: side,
          height: side * (s.shown3d ? BoardCamera.height : 1),
          child: BoardView(
            // While looking back at an old move the board shows that moment.
            position: c.shownPosition!,
            previous: viewing ? null : c.prevPosition,
            lastMove: viewing
                ? (c.viewIndex! > 0 ? game.moves[c.viewIndex! - 1] : null)
                : c.lastMove,
            moveSerial: c.moveSerial,
            flipped: bottom == black,
            theme: look?.board ?? s.shownBoard,
            style: style,
            view3d: s.shown3d,
            brand: sponsor?.brand,
            animMs: s.shownAnimMs,
            squareNames: s.squareNames,
            selected: c.selected,
            // While choosing the way of a capture the choices always show.
            targets: s.showLegalMoves || c.choosingWay ? c.targets : const {},
            mustMove: s.showLegalMoves ? c.mustMove : const {},
            route: c.route,
            premove: c.premoveSquares,
            // Looking at an old move: a tap on the board goes back to now.
            onTap: viewing ? (_) => c.backToLive() : over ? null : c.tap,
            onGrab: viewing || over ? null : c.grab,
            onDrop: viewing || over ? null : c.drop,
            onDragCancel: c.cancelDrag,
          ),
        );

    final actions = widget.actions?.call(context, c) ??
        _Actions(controller: c as GameController);

    return PlaceScene(
      place: place,
      beat: c.moveSerial,
      child: Theme(
        // Light words on dark cards can be read at every table.
        data: place == null ? Theme.of(context) : appTheme(Brightness.dark, s.appStyle),
        child: LayoutBuilder(builder: (context, box) {
      final wide = box.maxWidth >= kWideBreakpoint;
      // Keyboard (computers): arrows walk through the moves.
      return CallbackShortcuts(
        bindings: {
          const SingleActivator(LogicalKeyboardKey.arrowLeft): c.stepBack,
          const SingleActivator(LogicalKeyboardKey.arrowRight): c.stepForward,
          const SingleActivator(LogicalKeyboardKey.arrowUp): () => c.viewMove(0),
          const SingleActivator(LogicalKeyboardKey.arrowDown): c.backToLive,
          const SingleActivator(LogicalKeyboardKey.keyF): () => setState(() => _flip = !_flip),
        },
        child: Focus(
          autofocus: true,
          child: Scaffold(
        backgroundColor: place == null ? null : Colors.transparent,
        appBar: AppBar(
          backgroundColor: place == null ? null : Colors.transparent,
          scrolledUnderElevation: place == null ? null : 0,
          flexibleSpace: place == null ? null : const _Dim(top: true),
          title: Text(variantName(l, game.rules.id)),
          actions: [
            IconButton(
              tooltip: l.flipBoard,
              icon: const Icon(Icons.swap_vert),
              onPressed: () => setState(() => _flip = !_flip),
            ),
            if (game.moves.isNotEmpty)
              IconButton(
                tooltip: l.reviewGame,
                icon: const Icon(Icons.insights),
                onPressed: over
                    ? () => openReview(context, game,
                        white: name(white), black: name(black), result: c.result)
                    : null,
              ),
            PopupMenuButton<String>(
              tooltip: l.more,
              onSelected: (v) async {
                if (v == 'look') openBoardSettings(context);
                if (v == 'pdn') {
                  await Clipboard.setData(ClipboardData(
                      text: toPdn(game,
                          result: c.result,
                          tags: {'White': name(white), 'Black': name(black)})));
                  if (context.mounted) {
                    ScaffoldMessenger.of(context)
                        .showSnackBar(SnackBar(content: Text(l.pdnCopied)));
                  }
                }
              },
              itemBuilder: (_) => [
                PopupMenuItem(
                  value: 'look',
                  child: ListTile(
                    leading: const Icon(Icons.palette_outlined),
                    title: Text(l.boardAndPieces),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
                PopupMenuItem(
                  value: 'pdn',
                  child: ListTile(
                    leading: const Icon(Icons.content_copy),
                    title: Text(l.copyPdn),
                    contentPadding: EdgeInsets.zero,
                  ),
                ),
              ],
            ),
          ],
        ),
        bottomNavigationBar: wide
            ? null
            : _Dim(
                on: place != null,
                child: SafeArea(
                  top: false,
                  child: Padding(
                    padding: const EdgeInsets.symmetric(horizontal: 8),
                    child: actions,
                  ),
                ),
              ),
        body: SafeArea(
          bottom: wide,
          child: LayoutBuilder(builder: (context, inner) {
            // Everything that sits around the board, in pixels.
            const bars = 2 * 56.0, strip = 44.0, status = 40.0, gaps = 16.0;
            final tall = s.shown3d ? BoardCamera.height : 1.0;
            // The moves and whose turn it is, on a card when there is a table.
            final words = _Card(
              on: place != null,
              child: Column(mainAxisSize: MainAxisSize.min, children: [
                _MoveStrip(session: c),
                _StatusLine(session: c, name: name),
              ]),
            );
            // At a table the players sit further away, so the table shows.
            // Kept free: the page's own edge, the edge of the card, and the
            // taller status line with buttons.
            final used = bars + strip + status + (wide ? 32 : 0) + 6 + 8;
            double gap(double side) => place == null
                ? 6
                : ((inner.maxHeight - used - side * tall) / 2).clamp(6.0, side * .4);
            if (!wide) {
              // The buttons sit at the very bottom (thumb reach); the board
              // takes all the room left between them and the title bar.
              final side = max(
                  200.0,
                  min(inner.maxWidth - 12,
                      inner.maxHeight - bars - strip - status - gaps));
              return Align(
                alignment: const Alignment(0, -0.4),
                child: SingleChildScrollView(
                  child: SizedBox(
                    width: side,
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      bar(1 - bottom),
                      SizedBox(height: gap(side)),
                      board(side),
                      SizedBox(height: gap(side)),
                      bar(bottom),
                      words,
                      ?widget.panel,
                    ]),
                  ),
                ),
              );
            }
            const panel = 320.0;
            final side = max(
                240.0,
                min(inner.maxWidth - panel - 64,
                    inner.maxHeight - bars - strip - status - gaps - 16));
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Row(mainAxisSize: MainAxisSize.min, children: [
                  SizedBox(
                    width: side,
                    child: Column(mainAxisSize: MainAxisSize.min, children: [
                      bar(1 - bottom),
                      SizedBox(height: gap(side)),
                      board(side),
                      SizedBox(height: gap(side)),
                      bar(bottom),
                      words,
                    ]),
                  ),
                  const SizedBox(width: 24),
                  SizedBox(
                    width: panel,
                    height: side + bars + strip,
                    child: Card(
                      child: Column(children: [
                        Padding(
                          padding: const EdgeInsetsDirectional.fromSTEB(16, 12, 16, 4),
                          child: Align(
                            alignment: AlignmentDirectional.centerStart,
                            child: Text(l.moves,
                                style: Theme.of(context).textTheme.titleSmall),
                          ),
                        ),
                        Expanded(
                            flex: widget.panel == null ? 1 : 2,
                            child: _MoveList(session: c)),
                        if (widget.panel != null) ...[
                          const Divider(height: 1),
                          Expanded(flex: 3, child: widget.panel!),
                        ],
                        const Divider(height: 1),
                        actions,
                      ]),
                    ),
                  ),
                ]),
              ),
            );
          }),
        ),
          ),
        ),
      );
    }),
      ),
    );
  }

  static int _startCount(VariantRules r) => Position.initial(r).count(wMan);
}

/// A soft dark edge, so words and buttons stay clear on the picture of a place.
class _Dim extends StatelessWidget {
  final bool on, top;
  final Widget? child;
  const _Dim({this.on = true, this.top = false, this.child});

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(
          gradient: !on
              ? null
              : LinearGradient(
                  begin: top ? Alignment.topCenter : Alignment.bottomCenter,
                  end: top ? Alignment.bottomCenter : Alignment.topCenter,
                  colors: const [Color(0xB3000000), Color(0x00000000)],
                ),
        ),
        child: child,
      );
}

/// The card under the words below the board when there is a table.
class _Card extends StatelessWidget {
  final bool on;
  final Widget child;
  const _Card({required this.on, required this.child});

  @override
  Widget build(BuildContext context) => Container(
        margin: on ? const EdgeInsets.only(top: 6) : null,
        decoration: !on
            ? null
            : BoxDecoration(
                color: Theme.of(context).colorScheme.surface.withValues(alpha: .86),
                borderRadius: BorderRadius.circular(14),
              ),
        child: Material(type: MaterialType.transparency, child: child),
      );
}

class _PlayerBar extends StatelessWidget {
  final String name;
  final String? note;
  final int side, taken;
  final bool active, thinking;
  final PieceStyle style;
  final Widget? clock;

  /// Shows the picture; a tap opens the player's page.
  final PlayerInfo? account;
  const _PlayerBar({
    required this.name,
    this.note,
    required this.side,
    required this.taken,
    required this.active,
    required this.thinking,
    required this.style,
    this.clock,
    this.account,
  });

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final s = t.colorScheme;
    // Both players get the same card; the one whose turn it is gets a
    // coloured frame and a tinted fill, so the turn shows at a glance.
    return AnimatedContainer(
      duration: const Duration(milliseconds: 160),
      height: 56,
      padding: const EdgeInsetsDirectional.only(start: 10, end: 6),
      decoration: BoxDecoration(
        color: active ? s.primaryContainer : s.surfaceContainer,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(width: active ? 2 : 1, color: active ? s.primary : s.outlineVariant),
      ),
      child: Row(children: [
        // The colour this player plays, as a piece.
        Container(
          width: 32,
          height: 32,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: side == white
                  ? [style.whiteA, style.whiteB]
                  : [style.blackA, style.blackB],
            ),
            // A ring keeps both colours visible on light and dark cards.
            border: Border.all(
                width: 2,
                color: side == white ? s.outline : const Color(0xFF8A8F98)),
          ),
        ),
        const SizedBox(width: 10),
        if (account case final a?) ...[
          Semantics(
            button: true,
            label: name,
            excludeSemantics: true,
            child: InkWell(
              customBorder: const CircleBorder(),
              onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => PlayerScreen(id: a.id))),
              child: Avatar(a.name, path: a.avatar, radius: 18),
            ),
          ),
          const SizedBox(width: 10),
        ],
        Expanded(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: t.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w800)),
              if (note != null || taken > 0)
                Row(children: [
                  if (note != null)
                    Flexible(
                      child: Text(note!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: t.textTheme.bodySmall?.copyWith(color: s.onSurfaceVariant)),
                    ),
                  // The pieces this player has captured: a small coin of
                  // the other colour and how many.
                  if (taken > 0) ...[
                    if (note != null) const SizedBox(width: 8),
                    Container(
                      width: 12,
                      height: 12,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: side == white ? style.blackB : style.whiteA,
                        border: Border.all(color: s.outline),
                      ),
                    ),
                    const SizedBox(width: 4),
                    Text('$taken',
                        style: t.textTheme.labelMedium?.copyWith(
                            color: s.onSurfaceVariant,
                            fontFeatures: const [FontFeature.tabularFigures()])),
                  ],
                ]),
            ],
          ),
        ),
        if (thinking)
          const Padding(
            padding: EdgeInsetsDirectional.only(end: 10),
            child: SizedBox(
                width: 16,
                height: 16,
                child: CircularProgressIndicator(strokeWidth: 2)),
          ),
        if (clock != null) ...[const SizedBox(width: 8), clock!] else const SizedBox(width: 4),
      ]),
    );
  }
}

class _StatusLine extends StatelessWidget {
  final BoardSession session;
  final String Function(int side) name;
  const _StatusLine({required this.session, required this.name});

  @override
  Widget build(BuildContext context) {
    final c = session, g = c.game!;
    final t = Theme.of(context);
    final l = context.l;
    final reason = reasonText(l, c.resultReason);
    final bot = c is GameController ? c : null;
    if (bot != null && bot.botFailed) {
      // The engine could not answer: say so and offer to try again.
      return SizedBox(
        height: 40,
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          Flexible(child: Text(l.botFailed, overflow: TextOverflow.ellipsis)),
          TextButton(onPressed: bot.retryBot, child: Text(l.tryAgain)),
        ]),
      );
    }
    if (c.waiting != null && c.result == GameResult.ongoing) {
      return SizedBox(
        height: 48,
        child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
          TextButton(onPressed: c.cancelMove, child: Text(l.cancel)),
          const SizedBox(width: 12),
          Flexible(
            child: FilledButton.icon(
              onPressed: c.confirmMove,
              icon: const Icon(Icons.check),
              label: Text(l.playThisMove, maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
          ),
        ]),
      );
    }
    final String text;
    switch (c.result) {
      case GameResult.ongoing:
        text = c.choosingWay
            ? l.chooseWay
            : c.premoveSquares.isNotEmpty
                ? l.premoveSet
                : c.mustMove.isNotEmpty
                    ? l.mustCapture
                    : (c.thinking
                        ? l.isThinking(name(g.position.turn))
                        : l.toMove(name(g.position.turn)));
      case GameResult.draw:
        text = l.drawBecause(reason);
      case GameResult.whiteWins:
        text = l.wonBecause(name(white), reason);
      case GameResult.blackWins:
        text = l.wonBecause(name(black), reason);
    }
    final over = c.result != GameResult.ongoing;
    return SizedBox(
      height: 40,
      child: Center(
        child: Text(text,
            textAlign: TextAlign.center,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: (over ? t.textTheme.titleMedium : t.textTheme.bodyMedium)
                ?.copyWith(
                    fontWeight: over ? FontWeight.w700 : FontWeight.w500,
                    color: over ? t.colorScheme.primary : t.colorScheme.onSurfaceVariant)),
      ),
    );
  }
}

class _Actions extends StatelessWidget {
  final GameController controller;
  const _Actions({required this.controller});

  @override
  Widget build(BuildContext context) {
    final c = controller;
    final l = context.l;
    final over = c.result != GameResult.ongoing;
    // Big, easy buttons (56 px tall) right under the board.
    const size = Size(0, 48);
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 4, 4, 8),
      child: Row(children: [
        Expanded(
          // When the game is over this becomes "New game" (back to the grid).
          child: over
              ? FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(minimumSize: size),
                  onPressed: () => Navigator.of(context).maybePop(),
                  icon: const Icon(Icons.grid_view),
                  label: Text(l.newGame, overflow: TextOverflow.ellipsis),
                )
              : FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(minimumSize: size),
                  onPressed: c.canUndo ? c.undo : null,
                  icon: const Icon(Icons.undo),
                  label: Text(l.undo, overflow: TextOverflow.ellipsis),
                ),
        ),
        const SizedBox(width: 8),
        Expanded(
          child: over
              ? FilledButton.icon(
                  style: FilledButton.styleFrom(minimumSize: size),
                  onPressed: c.rematch,
                  icon: const Icon(Icons.replay),
                  label: Text(l.playAgain, overflow: TextOverflow.ellipsis),
                )
              : FilledButton.tonalIcon(
                  style: FilledButton.styleFrom(minimumSize: size),
                  onPressed: () async {
                    final yes = await showDialog<bool>(
                      context: context,
                      builder: (d) => AlertDialog(
                        title: Text(l.resignQ),
                        content: Text(l.resignBody),
                        actions: [
                          TextButton(
                              onPressed: () => Navigator.pop(d, false),
                              child: Text(l.keepPlaying)),
                          FilledButton(
                              onPressed: () => Navigator.pop(d, true),
                              child: Text(l.resign)),
                        ],
                      ),
                    );
                    if (yes == true) c.resign();
                  },
                  icon: const Icon(Icons.flag_outlined),
                  label: Text(l.resign, overflow: TextOverflow.ellipsis),
                ),
        ),
      ]),
    );
  }
}

class _MoveList extends StatelessWidget {
  final BoardSession session;
  const _MoveList({required this.session});

  @override
  Widget build(BuildContext context) {
    final t = Theme.of(context);
    final c = session, game = c.game!;
    final moves = game.moves;
    if (moves.isEmpty) {
      return Center(
          child: Text(context.l.noMovesYet, style: t.textTheme.bodySmall));
    }
    final rows = (moves.length + 1) ~/ 2;
    const tab = TextStyle(fontFeatures: [FontFeature.tabularFigures()]);
    final shown = c.viewIndex ?? moves.length; // moves played in the shown position
    Widget cell(int i) => i >= moves.length
        ? const SizedBox.shrink()
        : InkWell(
            onTap: () => c.viewMove(i + 1),
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
              color: shown == i + 1 ? t.colorScheme.primaryContainer : null,
              child: Text(moveText(game.rules, moves[i]), style: tab),
            ),
          );
    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: rows,
      itemBuilder: (_, i) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 2),
        // Move notation reads left to right in every language.
        child: Directionality(
          textDirection: TextDirection.ltr,
          child: Row(children: [
            SizedBox(
                width: 34,
                child: Text('${i + 1}.',
                    style: t.textTheme.bodySmall
                        ?.copyWith(color: t.colorScheme.onSurfaceVariant))),
            Expanded(child: Align(alignment: Alignment.centerLeft, child: cell(2 * i))),
            Expanded(child: Align(alignment: Alignment.centerLeft, child: cell(2 * i + 1))),
          ]),
        ),
      ),
    );
  }
}

/// One scrolling row of moves under the board, with back and forward
/// buttons to look at earlier positions (like lichess). Tap a move to see
/// the board at that moment; the "live" button returns to the game.
class _MoveStrip extends StatefulWidget {
  final BoardSession session;
  const _MoveStrip({required this.session});

  @override
  State<_MoveStrip> createState() => _MoveStripState();
}

class _MoveStripState extends State<_MoveStrip> {
  final _scroll = ScrollController();
  int _seen = -1;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.session, game = c.game!;
    final l = context.l;
    final t = Theme.of(context);
    final moves = game.moves;
    final shown = c.viewIndex ?? moves.length;
    // Follow the newest move while playing.
    if (moves.length != _seen) {
      _seen = moves.length;
      if (c.viewIndex == null) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (_scroll.hasClients) {
            _scroll.animateTo(_scroll.position.maxScrollExtent,
                duration: const Duration(milliseconds: 160), curve: Curves.easeOut);
          }
        });
      }
    }
    const tab = TextStyle(fontFeatures: [FontFeature.tabularFigures()]);
    return SizedBox(
      height: 44,
      child: Directionality(
        textDirection: TextDirection.ltr, // notation reads left to right
        child: Row(children: [
          IconButton(
            tooltip: l.prevMove,
            icon: const Icon(Icons.chevron_left),
            onPressed: shown > 0 ? c.stepBack : null,
          ),
          Expanded(
            child: moves.isEmpty
                ? Center(child: Text(l.noMovesYet, style: t.textTheme.bodySmall))
                : ListView.builder(
                    controller: _scroll,
                    scrollDirection: Axis.horizontal,
                    itemCount: moves.length,
                    itemBuilder: (_, i) {
                      final on = shown == i + 1;
                      return Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 2, vertical: 6),
                        child: InkWell(
                          borderRadius: BorderRadius.circular(6),
                          onTap: () => c.viewMove(i + 1),
                          child: Container(
                            alignment: Alignment.center,
                            padding: const EdgeInsets.symmetric(horizontal: 8),
                            decoration: BoxDecoration(
                              color: on ? t.colorScheme.primaryContainer : null,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              '${i.isEven ? '${i ~/ 2 + 1}. ' : ''}${moveText(game.rules, moves[i])}',
                              style: tab.copyWith(
                                  fontWeight: on ? FontWeight.w700 : FontWeight.w400),
                            ),
                          ),
                        ),
                      );
                    },
                  ),
          ),
          IconButton(
            tooltip: l.nextMove,
            icon: const Icon(Icons.chevron_right),
            onPressed: c.viewIndex != null ? c.stepForward : null,
          ),
          if (c.viewIndex != null)
            IconButton(
              tooltip: l.backToGame,
              icon: const Icon(Icons.last_page),
              onPressed: c.backToLive,
            ),
        ]),
      ),
    );
  }
}

/// A player's clock: big even-width digits. The running clock is filled;
/// under 10 seconds it turns red and shows tenths.
class _ClockFace extends StatefulWidget {
  final BoardSession session;
  final int side;
  const _ClockFace({required this.session, required this.side});

  @override
  State<_ClockFace> createState() => _ClockFaceState();
}

class _ClockFaceState extends State<_ClockFace> {
  Timer? _t;

  @override
  void initState() {
    super.initState();
    _t = Timer.periodic(const Duration(milliseconds: 100), (_) {
      final c = widget.session;
      if (mounted && c.clockRunning && c.game?.position.turn == widget.side) {
        setState(() {});
      }
    });
  }

  @override
  void dispose() {
    _t?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.session;
    final s = Theme.of(context).colorScheme;
    final ms = c.timeLeft(widget.side);
    final running = c.clockRunning && c.game?.position.turn == widget.side;
    final low = ms < 10000;
    final String text;
    if (low) {
      text = '${ms ~/ 1000}.${(ms % 1000) ~/ 100}';
    } else {
      final total = (ms / 1000).ceil();
      text = '${total ~/ 60}:${(total % 60).toString().padLeft(2, '0')}';
    }
    final bg = running ? (low ? s.error : s.primary) : s.surfaceContainerHigh;
    final fg = running ? (low ? s.onError : s.onPrimary) : (low ? s.error : s.onSurface);
    return Container(
      constraints: const BoxConstraints(minWidth: 80),
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(10)),
      child: Text(text,
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr,
          style: TextStyle(
              color: fg,
              fontSize: 22,
              fontWeight: FontWeight.w800,
              fontFeatures: const [FontFeature.tabularFigures()])),
    );
  }
}
