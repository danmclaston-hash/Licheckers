import 'package:flutter/material.dart';

/// The opening: when the app starts, the pieces land on the board, the
/// name appears, and the app shows. About a second and a half; a tap skips
/// it. It plays only on a real start, never when you come back to an app
/// that is still open. With "reduce motion" the logo just stands still.
class Opening extends StatefulWidget {
  final Widget child;
  final bool still;
  const Opening({super.key, required this.child, this.still = false});

  @override
  State<Opening> createState() => _OpeningState();
}

class _OpeningState extends State<Opening> with SingleTickerProviderStateMixin {
  static const _ground = Color(0xFF0E1311); // same as the system's opening screen
  late final _c = AnimationController(
      vsync: this, duration: Duration(milliseconds: widget.still ? 700 : 1700));
  bool _done = false, _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    // Start only when the pictures are ready, so nothing pops in late.
    Future.wait([
      for (final n in const ['tile', 'piece'])
        precacheImage(AssetImage('assets/logo/$n.webp'), context, onError: (_, _) {})
    ]).whenComplete(() {
      if (mounted) _c.forward().whenComplete(_finish);
    });
  }

  void _finish() {
    if (mounted && !_done) setState(() => _done = true);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  double _part(double from, double to, Curve curve) =>
      curve.transform(((_c.value - from) / (to - from)).clamp(0.0, 1.0));

  @override
  Widget build(BuildContext context) {
    return Stack(textDirection: TextDirection.ltr, children: [
      widget.child,
      if (!_done)
        Positioned.fill(
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _finish,
            child: AnimatedBuilder(animation: _c, builder: (context, _) => _scene(context)),
          ),
        ),
    ]);
  }

  Widget _scene(BuildContext context) {
    final box = MediaQuery.sizeOf(context);
    final side = (box.shortestSide * .62).clamp(180.0, 340.0);
    final still = widget.still;
    final fall = still ? 1.0 : _part(.08, .52, Curves.bounceOut);
    final name = still ? 1.0 : _part(.45, .65, Curves.easeOut);
    final leave = 1 - _part(.86, 1, Curves.easeIn);
    Widget pic(String n) => Image(
        image: AssetImage('assets/logo/$n.webp'), width: side, height: side);
    return Opacity(
      opacity: leave,
      child: ColoredBox(
        color: _ground,
        child: Center(
          child: Column(mainAxisSize: MainAxisSize.min, children: [
            Stack(children: [
              pic('tile'),
              Transform.translate(
                offset: Offset(0, -(1 - fall) * box.height * .5),
                child: pic('piece'),
              ),
            ]),
            Opacity(
              opacity: name,
              child: const Text('Licheckers',
                  textDirection: TextDirection.ltr,
                  style: TextStyle(
                      fontFamily: 'Manrope',
                      decoration: TextDecoration.none,
                      fontSize: 34,
                      fontWeight: FontWeight.w800,
                      letterSpacing: -.5,
                      color: Color(0xFFEAEEE7))),
            ),
          ]),
        ),
      ),
    );
  }
}
