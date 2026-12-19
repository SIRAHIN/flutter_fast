import 'dart:io';

import 'package:flutter_fast/src/paths.dart';
import 'package:test/test.dart';

void main() {
  group('toPosix', () {
    test('rewrites Windows separators', () {
      expect(
        toPosix(r'C:\repo\lib\src\core\presentation\widgets\svg_icon.dart'),
        'C:/repo/lib/src/core/presentation/widgets/svg_icon.dart',
      );
    });

    test('leaves a posix path untouched', () {
      const path = '/repo/lib/src/core/presentation/widgets/svg_icon.dart';
      expect(toPosix(path), path);
    });

    test('rewrites the mixed form a Windows toolchain can produce', () {
      expect(toPosix(r'C:\repo/lib\src/data'), 'C:/repo/lib/src/data');
    });

    test('carries a Windows path into the markers rules match on', () {
      final path = toPosix(
        r'C:\repo\lib\src\features\login\presentation\login.dart',
      );
      expect(layerOf(path), 'presentation');
    });

    test('carries a Windows path into a sanctioned-file suffix', () {
      final path = toPosix(r'C:\repo\lib\src\core\di\parts\repository.dart');
      expect(path.endsWith('di/parts/repository.dart'), isTrue);
    });
  });

  group('layerOf', () {
    test('reads the layer of a feature file', () {
      expect(
        layerOf('/repo/lib/src/features/orders/data/models/order_model.dart'),
        'data',
      );
      expect(
        layerOf('/repo/lib/src/features/orders/presentation/view/page.dart'),
        'presentation',
      );
    });

    test('reads the layer of a core file', () {
      expect(layerOf('/repo/lib/src/core/data/repository.dart'), 'data');
      expect(
        layerOf('/repo/lib/src/core/presentation/theme/theme.dart'),
        'presentation',
      );
    });

    test('reads a package URI the same way', () {
      expect(
        layerOf('package:app/src/features/orders/data/models/order_model.dart'),
        'data',
      );
    });

    test('gives null for folders that are not a layer', () {
      expect(layerOf('/repo/lib/src/core/di/parts/repository.dart'), isNull);
      expect(layerOf('/repo/lib/src/core/base/result.dart'), isNull);
      expect(layerOf('/repo/lib/src/features/orders/orders.dart'), isNull);
    });

    test('gives null outside lib/src', () {
      expect(layerOf('/repo/test/features/orders/data/a.dart'), isNull);
      expect(layerOf('package:charts/data/series.dart'), isNull);
    });
  });

  group('featureOf', () {
    test('names the feature', () {
      expect(
        featureOf('/repo/lib/src/features/orders/data/models/order_model.dart'),
        'orders',
      );
    });

    test('gives null for core', () {
      expect(featureOf('/repo/lib/src/core/data/repository.dart'), isNull);
    });
  });

  group('isServiceFile', () {
    test('finds a service of a feature and of core', () {
      expect(
        isServiceFile('/repo/lib/src/features/a/data/services/s/s.dart'),
        isTrue,
      );
      expect(
        isServiceFile('/repo/lib/src/core/data/services/s/s.dart'),
        isTrue,
      );
    });

    test('skips repositories and presentation folders named services', () {
      expect(
        isServiceFile('/repo/lib/src/features/a/data/repositories/r.dart'),
        isFalse,
      );
      expect(
        isServiceFile(
          '/repo/lib/src/features/a/presentation/widgets/services/w.dart',
        ),
        isFalse,
      );
    });
  });

  // Every rule has to read its path through posixPath. Reading
  // `file.path` directly reintroduces the bug the helper exists to fix,
  // and it fails silently — on Windows the rule simply stops matching.
  test('no rule reads file.path directly', () {
    final offenders = Directory('lib/rules')
        .listSync()
        .whereType<File>()
        .where((file) => file.path.endsWith('.dart'))
        .where((file) => file.readAsStringSync().contains('.file.path'))
        .map((file) => file.uri.pathSegments.last)
        .toList();

    expect(offenders, isEmpty);
  });
}
