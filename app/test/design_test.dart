import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:licheckers/src/settings.dart';
import 'package:licheckers/src/theme.dart';

double contrast(Color a, Color b) {
  final x = a.computeLuminance(), y = b.computeLuminance();
  return (x > y ? x + .05 : y + .05) / (x > y ? y + .05 : x + .05);
}

void main() {
  test('square names: edges by default; old "off" stays off', () {
    expect(const AppSettings().squareNames, SquareNames.edges);
    expect(AppSettings.fromJson({'showCoords': false}).squareNames, SquareNames.off);
    expect(AppSettings.fromJson({'showCoords': true}).squareNames, SquareNames.edges);
    expect(AppSettings.fromJson({'squareNames': 'all'}).squareNames, SquareNames.all);
  });

  test('an unknown colour set falls back to the first one', () {
    expect(appStyleById('nope').id, appStyles.first.id);
    expect(AppSettings.fromJson({}).appStyle, 'green');
  });

  for (final st in appStyles) {
    for (final b in Brightness.values) {
      test('"${st.id}" ${b.name}: texts are readable', () {
        final s = appTheme(b, st.id).colorScheme;
        expect(contrast(s.primary, s.onPrimary), greaterThanOrEqualTo(4.5));
        expect(contrast(s.onSurface, s.surface), greaterThanOrEqualTo(7));
        expect(contrast(s.onSurfaceVariant, s.surface), greaterThanOrEqualTo(4.5));
        expect(contrast(s.onSurfaceVariant, s.surfaceContainer), greaterThanOrEqualTo(4.5));
        expect(contrast(s.secondary, s.surfaceContainer), greaterThanOrEqualTo(4.5));
        expect(contrast(s.onSurface, s.primaryContainer), greaterThanOrEqualTo(7));
      });
    }
  }
}
