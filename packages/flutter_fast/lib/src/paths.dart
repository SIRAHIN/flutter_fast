import 'package:analyzer/analysis_rule/rule_context.dart';

/// The path of the unit being visited, in posix form.
///
/// Every rule matches its scope against `/`-joined markers, so the path
/// has to arrive in that shape. Use this rather than reading
/// `file.path` directly.
///
/// The fallback to `definingUnit` matters for the DI files, which are
/// `part` files: the defining unit resolves to the library, while the
/// unit being visited is the one whose path names the layer.
String posixPath(RuleContext context) =>
    toPosix((context.currentUnit ?? context.definingUnit).file.path);

/// Rewrites native separators to `/`.
///
/// The analyzer reports paths in the host convention, so on Windows a
/// file arrives as `C:\repo\lib\src\...`. Left alone, every marker match
/// in every rule silently fails there — the scope checks never match, so
/// a rule either goes quiet or loses the exemption that keeps it quiet.
String toPosix(String path) => path.replaceAll(r'\', '/');

/// Resolves a relative import [uri] against the directory of the file
/// at [filePath], without touching the file system.
String resolveRelative(String filePath, String uri) {
  final segments = filePath.split('/')..removeLast();
  for (final part in uri.split('/')) {
    if (part == '..') {
      if (segments.isNotEmpty) segments.removeLast();
    } else if (part != '.' && part.isNotEmpty) {
      segments.add(part);
    }
  }

  return segments.join('/');
}

/// The part of [pathOrUri] after `lib/src/`, or null when it is not in
/// the app's source folder.
///
/// It takes a file path or a `package:` URI, so a file and its imports
/// are read in the same shape: `features/orders/data/models/order.dart`.
String? srcRelative(String pathOrUri) {
  if (pathOrUri.startsWith('package:')) {
    const marker = '/src/';
    final index = pathOrUri.indexOf(marker);

    return index == -1 ? null : pathOrUri.substring(index + marker.length);
  }
  const marker = '/lib/src/';
  final index = pathOrUri.indexOf(marker);

  return index == -1 ? null : pathOrUri.substring(index + marker.length);
}

/// The layer a file belongs to, `data` or `presentation`, or null for
/// anything else.
///
/// A feature holds its layers: `features/<feature>/<layer>/…`. `core`
/// holds the same two: `core/<layer>/…`. Other folders under `core`, such
/// as `di` and `base`, belong to no layer.
String? layerOf(String pathOrUri) {
  final relative = srcRelative(pathOrUri);
  if (relative == null) return null;
  final segments = relative.split('/');
  final String layer;
  if (segments.first == 'features' && segments.length > 3) {
    layer = segments[2];
  } else if (segments.first == 'core' && segments.length > 2) {
    layer = segments[1];
  } else {
    return null;
  }

  return layer == 'data' || layer == 'presentation' ? layer : null;
}

/// The name of the feature a file belongs to, or null for `core` and
/// anything outside `features/`.
String? featureOf(String pathOrUri) {
  final relative = srcRelative(pathOrUri);
  if (relative == null) return null;
  final segments = relative.split('/');
  if (segments.first != 'features' || segments.length < 3) return null;

  return segments[1];
}

/// Whether the file sits in a `services/` folder of a data layer.
bool isServiceFile(String pathOrUri) {
  if (layerOf(pathOrUri) != 'data') return false;
  final segments = srcRelative(pathOrUri)!.split('/');
  final layerIndex = segments.first == 'features' ? 2 : 1;

  return segments.length > layerIndex + 2 &&
      segments[layerIndex + 1] == 'services';
}

/// Whether the file is in a presentation layer, a feature's or `core`'s.
bool isPresentationFile(String pathOrUri) =>
    layerOf(pathOrUri) == 'presentation';
