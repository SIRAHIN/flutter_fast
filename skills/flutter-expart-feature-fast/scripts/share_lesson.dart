/// Checks a lesson before a person shares it, then prints a link to a
/// filled-in issue form. It sends nothing.
///
///     dart share_lesson.dart <draft.md> [project folder]
///
/// It stops a draft that has a name or a text from the project, or anything
/// that looks like private data. It cannot spot a business rule told in other
/// words, so a person must read the draft too.
library;

import 'dart:convert';
import 'dart:io';
import 'dart:math';

const form =
    'https://github.com/SIRAHIN/flutter_fast/issues/new';

/// The parts of a draft, with the longest text each may have.
const limits = {'Rule': 60, 'Lesson': 600, 'Good': 900, 'Bad': 900};

void main(List<String> arguments) {
  if (arguments.isEmpty) _stop(['Give the path of the draft.']);
  final file = File(arguments.first);
  if (!file.existsSync()) _stop(['There is no draft at ${file.path}.']);
  final root = Directory(arguments.length > 1 ? arguments[1] : '.').absolute;
  if (!File('${root.path}/pubspec.yaml').existsSync()) {
    _stop(['${root.path} has no pubspec.yaml. Give the project folder.']);
  }

  final guide = Guide.read();
  final (draft, problems) = Draft.parse(file.readAsStringSync(), guide);
  _stop(problems);

  final text = draft!.text;
  _stop([
    ...privateData(text),
    ...Project.read(root, guide).findIn(text, guide),
  ]);

  final link = Uri.parse(form).replace(
    queryParameters: {
      'template': 'share-a-lesson.yml',
      'title': 'Lesson: ${draft.title}',
      for (final MapEntry(:key, :value) in draft.parts.entries)
        key.toLowerCase(): value,
      'project': _projectCode(root),
    },
  );
  stdout
    ..writeln('The script found nothing from the project in this draft.')
    ..writeln('It cannot judge meaning, so read every word before you share:')
    ..writeln('\n$text\n')
    ..writeln('To share it, open this link and press Create:')
    ..writeln(link);
}

/// Ends the run if there are problems.
void _stop(List<String> problems) {
  if (problems.isEmpty) return;
  problems.toSet().forEach(stderr.writeln);
  stderr.writeln('Not ready to share. Write it new, do not just rename.');
  exit(1);
}

/// A random code, so that two lessons from one project count once. It is not
/// made from the project's name, so it says nothing about the project.
String _projectCode(Directory root) {
  final folder = Directory('${root.path}/.flutter-guide')..createSync();
  File('${folder.path}/.gitignore').writeAsStringSync('*\n');
  final file = File('${folder.path}/project-code');
  if (!file.existsSync()) {
    final random = Random.secure();
    file.writeAsStringSync(
      [for (var i = 0; i < 8; i++) random.nextInt(16).toRadixString(16)].join(),
    );
  }
  return file.readAsStringSync().trim();
}

// The draft ------------------------------------------------------------------

final class Draft {
  const Draft(this.title, this.parts);

  final String title;
  final Map<String, String> parts;

  String get text => [title, ...parts.values].join('\n\n');

  static (Draft?, List<String>) parse(String source, Guide guide) {
    final problems = <String>[];
    final [head, ...rest] = source
        .replaceAll('\r\n', '\n')
        .split(RegExp('^## ', multiLine: true));

    final title = head.trim().replaceFirst('# ', '');
    if (!head.trim().startsWith('# ') ||
        title.contains('\n') ||
        title.length > 80) {
      problems.add('Start with one title line: "# ", then at most 80 letters.');
    }

    final parts = <String, String>{};
    for (final part in rest) {
      final [name, ...lines] = part.split('\n');
      final body = lines
          .where((line) => !line.startsWith('```'))
          .join('\n')
          .trim();
      final limit = limits[name.trim()];
      if (limit == null) {
        problems.add('The form has no part called "${name.trim()}".');
      } else if (parts.containsKey(name.trim())) {
        problems.add('${name.trim()} is there twice.');
      } else if (body.split('\n').length > 25) {
        problems.add('${name.trim()} is over 25 lines. Make it shorter.');
      } else if (body.length > limit) {
        problems.add('${name.trim()} is over $limit letters. Make it shorter.');
      } else {
        parts[name.trim()] = body;
      }
    }
    for (final name in limits.keys) {
      if ((parts[name] ?? '').isEmpty) problems.add('$name is missing.');
    }
    final rule = parts['Rule'] ?? '';
    if (rule != 'none' && !guide.ids.contains(rule)) {
      problems.add('The guide has no rule "$rule". Give an id, or "none".');
    }
    return (problems.isEmpty ? Draft(title, parts) : null, problems);
  }
}

// The guide ------------------------------------------------------------------

/// The guide's own text. Its samples come from a made-up shop, so a word that
/// the guide uses gives nothing away.
final class Guide {
  Guide(String text)
    : ids = {
        for (final match in RegExp(
          r'^<a id="([a-z0-9-]+)"></a>\n### ',
          multiLine: true,
        ).allMatches(text))
          match[1]!,
      },
      squashed = _squash(text),
      phrases = ' ${_words(text).join(' ')} ';

  factory Guide.read() {
    final pages = Directory.fromUri(Platform.script.resolve('../references/'));
    final text = [
      for (final page in pages.listSync().whereType<File>())
        page.readAsStringSync(),
    ].join('\n');
    return Guide(text);
  }

  final Set<String> ids;
  final String squashed;
  final String phrases;

  bool uses(List<String> words) => phrases.contains(' ${words.join(' ')} ');
}

// The project ----------------------------------------------------------------

final class Project {
  /// Names that say whose project this is. The guide cannot excuse them.
  final identity = <String>{};

  /// Names of types, members, keys, files and business words.
  final names = <String>{};

  /// Lines of code and texts, without spaces.
  final lines = <String>{};

  static const _skipped = {'build', 'Pods', 'node_modules', 'ephemeral'};

  static final _type = RegExp(
    r'\b(?:class|enum|mixin|typedef|extension type|extension)\s+(\w+)',
  );
  static final _enum = RegExp(r'\benum\s+\w+[^{]*\{([^;}]*)');
  static final _enumValue = RegExp(r'(?:^|,)\s*(?://[^\n]*\n\s*)*(\w+)');
  static final _member = RegExp(
    r'(?:[\w>?\])]\s+|this\.)(_?[a-z]\w*[A-Z]\w*)\s*(?=[(;=,{<)])',
  );
  static final _override = RegExp(r'@override\s+[^;{=]*?(\w+)\s*(?=[({;=<])');
  static final _string = RegExp("'([^'\\n]*)'|\"([^\"\\n]*)\"");
  static final _appId = RegExp(
    r'''(?:applicationId|namespace|PRODUCT_BUNDLE_IDENTIFIER)\s*=?\s*["']?([\w.-]+)''',
  );
  static final _label = RegExp(
    r'(?:android:label="|name="app_name">|CFBundle(?:Display)?Name</key>\s*<string>)([^"<$@]+)',
  );
  static final _host = RegExp(r'https?://([\w.-]+)');

  static Project read(Directory root, Guide guide) {
    final project = Project();
    final top = _git(root, ['rev-parse', '--show-toplevel']).trim();
    final folder = top.isEmpty ? root : Directory(top);

    project.identity
      ..add(_name(folder.path))
      ..add(_name(root.path));
    final pubspec = File('${root.path}/pubspec.yaml').readAsStringSync();
    final name = RegExp(r'^name:\s*(\S+)', multiLine: true).firstMatch(pubspec);
    if (name != null) project.identity.add(name[1]!);

    final urls = _git(root, ['config', '--get-regexp', r'^remote\..*\.url$']);
    for (final url in urls.split('\n').where((line) => line.contains(' '))) {
      final path = url.split(' ').last.replaceFirst(RegExp(r'\.git$'), '');
      project.identity.addAll(
        path.split(RegExp('[:/]')).reversed.take(2).where((e) => e.isNotEmpty),
      );
    }
    project.identity.add(_git(root, ['config', 'user.name']).trim());
    project._addHost(_git(root, ['config', 'user.email']).split('@').last);

    project._readFolder(folder);
    return project;
  }

  static String _name(String path) =>
      Directory(path).uri.pathSegments.lastWhere((part) => part.isNotEmpty);

  static String _git(Directory root, List<String> arguments) {
    try {
      final result = Process.runSync(
        'git',
        arguments,
        workingDirectory: root.path,
      );
      return result.exitCode == 0 ? '${result.stdout}' : '';
    } on ProcessException {
      return '';
    }
  }

  void _addHost(String host) {
    final parts = host.trim().split('.');
    if (parts.length < 2 || _public.hasMatch(host)) return;
    identity.addAll(parts.where((part) => part.length > 3));
  }

  static final _public = RegExp(
    r'(^|\.)(gmail|googlemail|outlook|hotmail|live|icloud|me|yahoo|proton|'
    r'protonmail|github|githubusercontent|google|googleapis|apple|android|'
    r'flutter|dart|pub|example|localhost|w3|apache|gradle|maven|cocoapods|'
    r'schemas|firebase|firebaseio)\.\w+(\s|$)',
  );

  void _readFolder(Directory folder) {
    for (final entity in folder.listSync(followLinks: false)) {
      final name = _name(entity.path);
      if (entity is Directory) {
        if (!name.startsWith('.') && !_skipped.contains(name)) {
          _readFolder(entity);
        }
      } else if (entity is File) {
        _readFile(entity, name);
      }
    }
  }

  void _readFile(File file, String name) {
    final isDart = name.endsWith('.dart');
    final isConfig =
        name.startsWith('.env') ||
        name == 'CONTEXT.md' ||
        RegExp(
          r'\.(gradle|kts|pbxproj|xcconfig|plist|xml|yaml|json|arb)$',
        ).hasMatch(name);
    if (!isDart && !isConfig) return;
    if (file.lengthSync() > 2000000) return;
    final text = utf8.decode(file.readAsBytesSync(), allowMalformed: true);

    for (final match in _host.allMatches(text)) {
      _addHost(match[1]!);
    }
    for (final match in _appId.allMatches(text)) {
      identity.addAll(match[1]!.split('.').where((part) => part.length > 3));
    }
    for (final match in _label.allMatches(text)) {
      identity.add(match[1]!);
    }
    if (name == 'CONTEXT.md') {
      for (final match in RegExp(
        r'\*\*(.+?)\*\*|^#+ (.+)$',
        multiLine: true,
      ).allMatches(text)) {
        names.add(match[1] ?? match[2]!);
      }
    }
    for (final match in _string.allMatches(text)) {
      _addString(match[1] ?? match[2]!);
    }
    if (!isDart) return;

    names.add(name.split('.').first);
    final inherited = {
      for (final match in _override.allMatches(text)) match[1]!,
    };
    for (final match in _type.allMatches(text)) {
      names.add(match[1]!);
      // An entity is named in the words of the business, so each one counts.
      if (match[1]!.endsWith('Entity')) names.addAll(_words(match[1]!));
    }
    for (final match in _enum.allMatches(text)) {
      for (final value in _enumValue.allMatches(match[1]!)) {
        names.add(value[1]!);
      }
    }
    for (final match in _member.allMatches(text)) {
      if (!inherited.contains(match[1])) names.add(match[1]!);
    }
    for (final line in text.split('\n')) {
      _addLine(line);
    }
  }

  void _addString(String value) {
    if (RegExp(r'^[a-zA-Z]\w*[_-]\w+$').hasMatch(value)) names.add(value);
    if (value.trim().split(RegExp(r'\s+')).length >= 3) {
      _addLine(value, from: 12);
    }
  }

  /// A short line of code, such as `return const Placeholder();`, is the same
  /// in many apps. A short text on the screen is not.
  void _addLine(String line, {int from = 30}) {
    final squashed = _bare(line);
    if (squashed.length >= from && !_common.contains(squashed)) {
      lines.add(squashed);
    }
  }

  static String _bare(String line) =>
      _squash(line).replaceFirst(RegExp(r'[{(\[;,=>]+$'), '');

  static const _common = {
    'widgetbuild(buildcontextcontext)',
    'widgetbuild(buildcontextcontext,widgetrefref)',
  };

  List<String> findIn(String text, Guide guide) {
    final words = ' ${_words(text).join(' ')} ';
    final squashed = _squash(text);
    final problems = <String>[];

    for (final name in identity) {
      final parts = _words(
        name,
      ).where((word) => word.length > 1 && !_general.contains(word)).toList();
      if (parts.isEmpty) continue;
      final whole = parts.join();
      final isThere =
          words.contains(' ${parts.join(' ')} ') ||
          whole.length > 4 && squashed.contains(whole) ||
          parts.any(
            (word) =>
                word.length > 3 &&
                !guide.uses([word]) &&
                words.contains(' $word '),
          );
      if (isThere) problems.add('"$name" says whose project this is.');
    }

    for (final name in names) {
      final parts = _words(name);
      while (parts.length > 1 && _suffixes.contains(parts.last)) {
        parts.removeLast();
      }
      if (parts.isEmpty || parts.join().length < 4) continue;
      if (guide.uses(parts)) continue;
      final whole = parts.join();
      final isJoined =
          parts.length > 1 &&
          whole.length >= 8 &&
          !guide.squashed.contains(whole) &&
          squashed.contains(whole);
      if (isJoined || words.contains(' ${parts.join(' ')} ')) {
        problems.add('"$name" is a name in the project.');
      }
    }

    // A whole line of the project inside the draft, or the other way round.
    final drafted = {
      for (final line in text.split('\n'))
        if (_bare(line).length >= 30) _bare(line),
    };
    for (final line in lines) {
      if (guide.squashed.contains(line)) continue;
      if (squashed.contains(line) ||
          drafted.any(
            (own) => line.contains(own) && !guide.squashed.contains(own),
          )) {
        problems.add('This is copied from the project: $line');
      }
    }
    return problems;
  }
}

/// Words that say nothing about whose project it is.
const _general = {
  'app', 'apps', 'application', 'mobile', 'flutter', 'dart', 'android', 'ios',
  'web', 'client', 'frontend', 'com', 'org', 'net', 'io', 'dev', 'the', //
  'project', 'template', 'example', 'main', 'src', 'repo', 'repository',
  'test', 'user', 'admin', 'debug', 'release', 'staging', 'prod', 'runner',
};

/// Endings that name a layer. The part before them is the business word.
const _suffixes = {
  'entity', 'model', 'mapper', 'repository', 'service', 'impl', 'use', 'case',
  'provider', 'notifier', 'state', 'page', 'screen', 'view', 'widget', //
  'route', 'request', 'response', 'dto', 'enum', 'ui',
};

// Private data ---------------------------------------------------------------

final _private = {
  'an email address': RegExp(r'\S+@\S+\.\w+'),
  'a link': RegExp(r'\w+://|www\.'),
  'a host': RegExp(r'\b[\w-]+\.(com|net|org|io|dev|co|ai|app|cloud)\b'),
  'an IP address': RegExp(r'\b\d{1,3}(\.\d{1,3}){3}\b'),
  'a long number': RegExp(r'\d(?:[ ()-]?\d){6,}'),
  'an id': RegExp(r'\b[0-9a-fA-F]{8}-[0-9a-fA-F]{4}-'),
  'a key or a token': RegExp(
    r'-----BEGIN|\beyJ\w|\b(?=\w*\d)(?=\w*[a-zA-Z])[\w-]{20,}',
  ),
  'a file path': RegExp(r'[\w.-]+/[\w.-]+/|\b\w+\.(dart|json|yaml|env)\b'),
  'a street address': RegExp(
    r'\b\d+\w? (\w+ ){1,3}(street|st|road|rd|avenue|ave|lane|drive)\b',
    caseSensitive: false,
  ),
};

List<String> privateData(String text) => [
  for (final MapEntry(key: what, value: shape) in _private.entries)
    if (shape.firstMatch(text) case final match?)
      'This looks private, like $what: ${match[0]}',
  for (final match in RegExp(r'[A-Za-z+/]{20,}').allMatches(text))
    if (match[0]!.length / _words(match[0]!).length < 2.7)
      'This looks private, like a key or a token: ${match[0]}',
];

// Words ----------------------------------------------------------------------

/// Splits text and names into small words without a plural `s`, so that
/// `OrderLines`, `order_line` and "order lines" are the same.
List<String> _words(String text) => [
  for (final match in RegExp(
    r'[A-Z]+(?![a-z])|[A-Z]?[a-z]+|\d+|[^\x00-\x7f]+',
  ).allMatches(text))
    _single(match[0]!.toLowerCase()),
];

String _single(String word) =>
    word.length > 3 && word.endsWith('s') && !word.endsWith('ss')
    ? word.substring(0, word.length - 1)
    : word;

String _squash(String text) =>
    text.toLowerCase().replaceAll(RegExp(r'[\s_-]+'), '');
