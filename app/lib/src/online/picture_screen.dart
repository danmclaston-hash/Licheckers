import 'dart:math';
import 'dart:typed_data';
import 'dart:ui' as ui;

import 'package:file_picker/file_picker.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image/image.dart' as img;
import 'package:supabase_flutter/supabase_flutter.dart' show PostgrestException;

import '../i18n.dart';
import 'account.dart';

/// The size of every stored picture: sharp enough for the profile page, and
/// about 15 KB, so a list of 100 players stays light on mobile data.
const pictureSize = 256;

/// Choose, or remove, my profile picture.
Future<void> editPicture(BuildContext context, WidgetRef ref) async {
  final l = context.l;
  final say = ScaffoldMessenger.of(context);
  final nav = Navigator.of(context);
  final account = ref.read(accountProvider.notifier);
  final has = ref.read(accountProvider)?.avatar != null;
  final add = await showModalBottomSheet<bool>(
    context: context,
    showDragHandle: true,
    constraints: const BoxConstraints(maxWidth: 480),
    builder: (c) => SafeArea(
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Text(l.pictureRules, textAlign: TextAlign.center),
        ),
        ListTile(
            leading: const Icon(Icons.photo_library_outlined),
            title: Text(l.choosePicture),
            onTap: () => Navigator.pop(c, true)),
        if (has)
          ListTile(
              leading: const Icon(Icons.delete_outline),
              title: Text(l.removePicture),
              onTap: () => Navigator.pop(c, false)),
        const SizedBox(height: 8),
      ]),
    ),
  );
  if (add == null) return;
  try {
    if (!add) return await account.removePicture();
    final file = await FilePicker.pickFile(type: FileType.image);
    if (file == null) return;
    final ui.Image picture;
    try {
      picture = await openPicture(await file.xFile.readAsBytes());
    } catch (_) {
      say.showSnackBar(SnackBar(content: Text(l.pictureBad)));
      return;
    }
    final jpg = await nav.push(
        MaterialPageRoute<Uint8List>(builder: (_) => CropPictureScreen(picture: picture)));
    if (jpg == null) return;
    await account.setPicture(jpg);
    say.showSnackBar(SnackBar(content: Text(l.pictureSaved)));
  } on PostgrestException catch (e) {
    say.showSnackBar(SnackBar(
        content: Text(e.message.contains('30 days') ? l.pictureWait : l.errGeneric)));
  } catch (_) {
    say.showSnackBar(SnackBar(content: Text(l.errGeneric)));
  }
}

/// Reads any picture the device knows. A photo of a modern phone is far too
/// big to keep in memory on a cheap one, so it is made smaller while reading.
Future<ui.Image> openPicture(Uint8List bytes) async {
  final data = await ui.ImmutableBuffer.fromUint8List(bytes);
  final codec = await ui.instantiateImageCodecWithSize(data, getTargetSize: (w, h) {
    final scale = min(1.0, 1280 / max(w, h));
    return ui.TargetImageSize(
        width: max(1, (w * scale).round()), height: max(1, (h * scale).round()));
  });
  return (await codec.getNextFrame()).image;
}

/// The square [part] of [picture] as a small JPEG. Drawing it anew leaves
/// everything hidden behind: place, time and phone of the photo.
Future<Uint8List> cutPicture(ui.Image picture, Rect part) async {
  const size = Rect.fromLTWH(0, 0, pictureSize + .0, pictureSize + .0);
  final recorder = ui.PictureRecorder();
  Canvas(recorder)
    ..drawRect(size, Paint()..color = Colors.white) // behind a see-through one
    ..drawImageRect(picture, part, size, Paint()..filterQuality = FilterQuality.medium);
  final small = await recorder.endRecording().toImage(pictureSize, pictureSize);
  final raw = await small.toByteData(format: ui.ImageByteFormat.rawRgba);
  small.dispose();
  return img.encodeJpg(
      img.Image.fromBytes(
          width: pictureSize, height: pictureSize, bytes: raw!.buffer, numChannels: 4),
      quality: 85);
}

/// Move and zoom the picture under a round window.
class CropPictureScreen extends StatefulWidget {
  final ui.Image picture;
  const CropPictureScreen({super.key, required this.picture});

  @override
  State<CropPictureScreen> createState() => _CropPictureScreenState();
}

class _CropPictureScreenState extends State<CropPictureScreen> {
  final _view = TransformationController();
  double _window = 0;
  bool _busy = false;

  @override
  void dispose() {
    _view.dispose();
    widget.picture.dispose();
    super.dispose();
  }

  /// The picture as shown at zoom 1: its short side fills the window.
  Size get _shown {
    final w = widget.picture.width, h = widget.picture.height;
    final k = _window / min(w, h);
    return Size(w * k, h * k);
  }

  Future<void> _use() async {
    setState(() => _busy = true);
    final a = _view.toScene(Offset.zero), b = _view.toScene(Offset(_window, _window));
    final k = widget.picture.width / _shown.width;
    final jpg = await cutPicture(
        widget.picture, Rect.fromLTRB(a.dx * k, a.dy * k, b.dx * k, b.dy * k));
    if (mounted) Navigator.pop(context, jpg);
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l;
    return Scaffold(
      appBar: AppBar(title: Text(l.profilePicture)),
      body: SafeArea(
        child: LayoutBuilder(builder: (context, box) {
          final window = min(box.maxWidth - 32, max(160.0, min(box.maxHeight - 170, 360.0)));
          if (window != _window) {
            _window = window;
            // Start in the middle.
            _view.value = Matrix4.translationValues(
                (window - _shown.width) / 2, (window - _shown.height) / 2, 0);
          }
          return Center(
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              SizedBox.square(
                dimension: window,
                child: Stack(children: [
                  ClipRect(
                    child: InteractiveViewer(
                      transformationController: _view,
                      constrained: false,
                      minScale: 1,
                      maxScale: 6,
                      child: SizedBox.fromSize(
                          size: _shown, child: RawImage(image: widget.picture, fit: BoxFit.fill)),
                    ),
                  ),
                  Positioned.fill(
                    child: IgnorePointer(
                      child: CustomPaint(
                          painter: _RoundWindow(Theme.of(context).colorScheme.surface)),
                    ),
                  ),
                ]),
              ),
              const SizedBox(height: 16),
              Text(l.pictureHint, textAlign: TextAlign.center),
              const SizedBox(height: 16),
              SizedBox(
                width: window,
                child: FilledButton(onPressed: _busy ? null : _use, child: Text(l.save)),
              ),
            ]),
          );
        }),
      ),
    );
  }
}

/// Covers the corners, so only the round part shows clearly.
class _RoundWindow extends CustomPainter {
  final Color colour;
  const _RoundWindow(this.colour);

  @override
  void paint(Canvas canvas, Size size) {
    final all = Offset.zero & size;
    canvas.drawPath(
        Path()
          ..fillType = PathFillType.evenOdd
          ..addRect(all)
          ..addOval(all),
        Paint()..color = colour.withValues(alpha: .75));
  }

  @override
  bool shouldRepaint(_RoundWindow old) => old.colour != colour;
}
