import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter/painting.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:licheckers/src/tournament/advert.dart';
import 'package:licheckers/src/tournament/balance.dart';
import 'package:licheckers/src/tournament/sponsor_logo.dart';

// An 8x8 PNG: a white border around a yellow (255, 204, 0) middle.
final yellowPng = base64Decode(
    'iVBORw0KGgoAAAANSUhEUgAAAAgAAAAICAIAAABLbSncAAAAFklEQVR4nGP4jwMwgIgzDOhoMEhgAwAN6pQ5bH1eLQAAAABJRU5ErkJggg==');

Uint8List pixels(List<List<int>> list) =>
    Uint8List.fromList([for (final p in list) ...p]);

void main() {
  test('file checks: type and size', () {
    expect(logoFileProblem('logo.png', 1000), isNull);
    expect(logoFileProblem('logo.JPG', 1000), isNull);
    expect(logoFileProblem('logo.svg', 1000), LogoIssue.svg);
    expect(logoFileProblem('logo.exe', 1000), isNotNull);
    expect(logoFileProblem('big.png', 3 * 1024 * 1024), LogoIssue.big);
    expect(logoFileProblem('empty.png', 0), isNotNull);
  });

  test('the main colour ignores white, black, grey and see-through parts', () {
    final c = pictureColours(pixels([
      for (var i = 0; i < 50; i++) [255, 255, 255, 255], // white background
      for (var i = 0; i < 20; i++) [10, 10, 10, 255], // black text
      for (var i = 0; i < 20; i++) [128, 128, 128, 255], // grey
      for (var i = 0; i < 40; i++) [0, 200, 0, 0], // invisible green
      for (var i = 0; i < 10; i++) [200, 30, 30, 255],
    ]));
    expect(c.first, const Color(0xFFC81E1E));
    expect(c, contains(const Color(0xFFFFFFFF)), reason: 'the others can be picked');
  });

  test('a grey logo stays grey, it does not become blue', () {
    final c = pictureColours(pixels([for (var i = 0; i < 9; i++) [90, 90, 90, 255]]));
    expect(c, [const Color(0xFF5A5A5A)]);
    expect(pictureColours(pixels([[9, 9, 9, 0]])), isEmpty);
  });

  /// A picture of [w] x [h] from a rule.
  Uint8List draw(int w, int h, List<int> Function(int x, int y) at) =>
      pixels([for (var y = 0; y < h; y++) for (var x = 0; x < w; x++) at(x, y)]);

  test('which pictures can be printed on a piece', () {
    const white = [255, 255, 255, 255], red = [200, 30, 30, 255];
    bool disc(int x, int y) => (x - 50) * (x - 50) + (y - 50) * (y - 50) < 900;
    StampIssue? issue(List<int> Function(int, int) at) => logoShape(draw(100, 100, at), 100, 100).issue;
    expect(issue((x, y) => disc(x, y) ? red : white), isNull);
    expect(issue((x, y) => disc(x, y) ? red : const [0, 0, 0, 0]), isNull, reason: 'no background');
    expect(issue((x, y) => white), StampIssue.empty);
    expect(issue((x, y) => [x * 2, y * 2, (x * y) % 255, 255]), StampIssue.photo);
    expect(issue((x, y) => x > 20 && x < 80 && y > 20 && y < 80 ? red : white), StampIssue.block);
    expect(issue((x, y) => x > 4 && x < 96 && y > 45 && y < 55 && x % 9 > 3 ? red : white), isNotNull);
    expect(issue((x, y) => x > 5 && x < 95 && y > 5 && y < 95 && x % 6 < 3 ? red : white), StampIssue.detailed);
    final s = logoShape(draw(100, 100, (x, y) => disc(x, y) ? red : white), 100, 100);
    expect((s.x, s.y, s.width, s.height), (21, 21, 59, 59));
  });

  test('reads a real PNG: its yellow, its shape, and a small soft copy', () async {
    final p = await BrandPicture.read(yellowPng);
    final c = p.colours.first;
    expect((c.r * 255).round(), 255);
    expect((c.g * 255).round(), closeTo(204, 2));
    expect((c.b * 255).round(), lessThan(10));
    expect(pictureType(p.wall), 'png');
    expect(p.wall.length, lessThan(6000), reason: 'light on mobile data');
    expect(p.stamp != null, p.issue == null);
  });

  test('refuses bytes that are not a picture', () async {
    expect(() => BrandPicture.read(Uint8List.fromList(utf8.encode('hello'))), throwsA(isA<LogoError>()));
    expect(() => BrandPicture.read(Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 1, 2, 3])),
        throwsA(isA<LogoError>()));
  });

  test('links must be https', () async {
    expect(() => fetchLogo('http://example.com/a.png'), throwsA(isA<LogoError>()));
    expect(() => fetchLogo('not a link'), throwsA(isA<LogoError>()));
  });

  group('the advert', () {
    Advert ad() => Advert()
      ..mode = SponsorMode.single
      ..a.name = 'Kiosk';
    BrandPicture pic({bool stamp = true}) => BrandPicture(yellowPng, const [Color(0xFFFFCC00)],
        stamp ? yellowPng : null, stamp ? null : StampIssue.photo, yellowPng);

    test('the colour of the logo, until the host picks another', () {
      final b = BrandDraft()..picture = pic();
      expect(b.colour, const Color(0xFFFFCC00));
      b.pick = brandColours[3];
      expect(b.colour, brandColours[3]);
    });

    test('words, a logo, or words in place of a logo that is not clear', () {
      final d = ad();
      expect((d.wordsOf(true), d.paysPieces(true)), ('', false));
      d.a.print = PieceText.words;
      expect((d.wordsOf(true), d.wordsOf(false)), ('Kiosk', 'Kiosk'), reason: 'the name when nothing is written');
      d
        ..twoWords = true
        ..darkWords = 'Open';
      expect((d.wordsOf(true), d.wordsOf(false)), ('Kiosk', 'Open'));
      d.a
        ..print = PieceText.logo
        ..picture = pic();
      expect((d.wordsOf(true), d.stampOf(true)), ('', yellowPng));
      d.a.picture = pic(stamp: false);
      expect((d.wordsOf(true), d.stampOf(true)), ('Kiosk', null));
      d.mode = SponsorMode.half;
      d.b
        ..name = 'Boda'
        ..print = PieceText.words;
      expect((d.wordsOf(true), d.wordsOf(false)), ('Kiosk', 'Boda'));
    });

    test('what is missing is told', () {
      final d = Advert()..mode = SponsorMode.half;
      expect(d.issues.map((i) => (i.issue, i.first)),
          [(AdvertIssue.name, true), (AdvertIssue.name, false)]);
      d
        ..a.name = 'A'
        ..b.name = 'B'
        ..b.link = 'kiosk.ug';
      expect(d.issues, [(issue: AdvertIssue.link, first: false)]);
      d.mode = SponsorMode.none;
      expect(d.issues, isEmpty);
      final e = ad()..twoWords = true;
      e.a.print = PieceText.words;
      expect(e.issues, [(issue: AdvertIssue.words, first: false)], reason: 'the dark words are empty');
      e
        ..twoWords = false
        ..a.words = 'ABCDEFGHIJKLMNOP';
      expect(e.issues, [(issue: AdvertIssue.tooSmall, first: true)]);
    });

    test('a copy does not change with the first one (Undo)', () {
      final d = ad(), before = d.copy();
      d
        ..a.name = 'Other'
        ..boardId = 'marble';
      expect((before.a.name, before.boardId), ('Kiosk', 'timber'));
    });
  });
}
