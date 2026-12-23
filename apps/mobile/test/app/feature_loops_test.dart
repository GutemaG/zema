import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;

/// Pairs of features that import each other. Take a pair out when its loop is
/// gone; don't add one: move what both need to lib/app, lib/shared or the
/// feature it belongs to.
const _known = {
  'account, contribute',
  'account, settings',
  'clips, library',
  'contribute, detection',
  'contribute, identify',
  'contribute, library',
  'contribute, lyrics',
  'detection, library',
  'identify, lyrics',
  'library, lyrics',
  'library, player',
  'library, settings',
  'lyrics, player',
  'lyrics, settings',
};

void main() {
  test('no new features import each other', () {
    final imports = <(String, String)>{};
    final line = RegExp("^import '([.][^']+)'", multiLine: true);
    for (final file in Directory('lib/features').listSync(recursive: true)) {
      if (file is! File || !file.path.endsWith('.dart')) continue;
      final from = p.split(file.path)[2];
      for (final m in line.allMatches(file.readAsStringSync())) {
        final to = p.split(p.normalize(p.join(p.dirname(file.path), m[1])));
        if (to[1] == 'features' && to[2] != from) imports.add((from, to[2]));
      }
    }
    expect({
      for (final (a, b) in imports)
        if (a.compareTo(b) < 0 && imports.contains((b, a))) '$a, $b',
    }, _known);
  });
}
