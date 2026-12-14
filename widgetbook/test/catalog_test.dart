import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:widgetbook_workspace/components.g.dart';

void main() {
  final stories = components.expand((component) => component.stories).toList();

  test('catalog lists every story', () {
    // 138 = the use cases carried over from the widgetbook 3 catalog.
    expect(stories, hasLength(138));
  });

  test('component paths are unique', () {
    // The navigation tree keys nodes by name, so a second component with the
    // same name and path is dropped along with its stories.
    final paths = components.map((component) => component.fullPath).toList();
    expect(paths.toSet(), hasLength(paths.length), reason: '$paths');
  });

  test('every local sample path exists', () {
    var checked = 0;
    for (final story in stories) {
      for (final arg in story.args.list.nonNulls) {
        if (arg.name != 'url' && arg.name != 'assetPath') continue;
        final path = arg.value as String;
        if (path.startsWith('http')) continue;
        expect(File(path).existsSync(), isTrue, reason: '${story.path}: $path');
        checked++;
      }
    }
    // Guards against the arg names changing and the loop checking nothing.
    expect(checked, greaterThan(100));
  });
}
