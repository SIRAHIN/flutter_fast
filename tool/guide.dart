/// Checks the guide, then builds the site into `build/site`.
///
///     dart run tool/guide.dart           # check and build
///     dart run tool/guide.dart --check   # check only
library;

import 'dart:io';

import 'package:markdown/markdown.dart' as md;

const skill = 'skills/flutter-expart-feature-fast';
const references = '$skill/references';
const output = 'build/site';

/// Page order in the index. Add a new page here.
const groups = {
  'Start here': ['overview', 'agents', 'review', 'contribute'],
  'Principles': [
    'principles',
    'separation-of-concerns',
    'information-hiding',
    'cohesion-and-coupling',
    'structured-programming',
    'liskov-substitution',
    'class-modifiers',
    'open-closed',
    'interface-segregation',
    'dependency-inversion',
    'law-of-demeter',
    'tell-dont-ask',
    'dry',
    'yagni',
    'command-query-separation',
    'names',
  ],
  'Guidelines': [
    'architecture',
    'layers',
    'composition',
    'state',
    'errors',
    'data',
    'navigation',
    'ui',
    'naming',
    'style',
    'testing',
    'workflow',
  ],
};

final _section = RegExp(
  r'^<a id="([a-z0-9-]+)"></a>\n(##|###) (.+)\n',
  multiLine: true,
);
final _keyword = RegExp(r"^(DO|DON'T|PREFER|AVOID|CONSIDER) (.+\.)$");
final _status = RegExp(r'^Status: (adopted|proposed) · Checked by: (.+)$');
final _link = RegExp(r'\]\(([^)\s]+)\)');
final _fence = RegExp(r'^```.*?^```$', multiLine: true, dotAll: true);

void main(List<String> arguments) {
  final pages = [
    for (final id in groups.values.expand((ids) => ids)) Page.read(id),
  ];
  final problems = check(pages);
  if (problems.isNotEmpty) {
    problems.forEach(stderr.writeln);
    stderr.writeln('${problems.length} problems');
    exitCode = 1;
    return;
  }

  final rules = pages.expand((page) => page.rules).length;
  stdout.writeln('Guide is sound: ${pages.length} pages, $rules rules.');
  if (arguments.contains('--check')) return;

  build(pages);
  stdout.writeln('Built $output/index.html');
}

/// One Markdown file of the guide.
final class Page {
  Page(this.id, this.path, this.title, this.intro, this.sections);

  factory Page.read(String id) {
    final path = id == 'overview' ? 'site/overview.md' : '$references/$id.md';
    final source = File(path).readAsStringSync();
    final starts = _section.allMatches(source).toList();
    final end = starts.isEmpty ? source.length : starts.first.start;
    final head = source.substring(0, end).trim();
    final lineEnd = head.contains('\n') ? head.indexOf('\n') : head.length;

    return Page(
      id,
      path,
      head.substring(0, lineEnd).replaceFirst('# ', ''),
      head.substring(lineEnd).trim(),
      [
        for (final (index, start) in starts.indexed)
          Section(
            id: start[1]!,
            isRule: start[2] == '###',
            heading: start[3]!,
            body: source
                .substring(
                  start.end,
                  index + 1 < starts.length
                      ? starts[index + 1].start
                      : source.length,
                )
                .trim(),
          ),
      ],
    );
  }

  final String id;
  final String path;
  final String title;
  final String intro;
  final List<Section> sections;

  Iterable<Section> get rules => sections.where((section) => section.isRule);

  String get source => File(path).readAsStringSync();
}

/// A `##` part or a `###` rule, with the id on the line above it.
final class Section {
  const Section({
    required this.id,
    required this.isRule,
    required this.heading,
    required this.body,
  });

  final String id;
  final bool isRule;
  final String heading;
  final String body;
}

// Check ----------------------------------------------------------------------

List<String> check(List<Page> pages) {
  final problems = <String>[];
  final headings = <String, String>{};
  final homes = <String, String>{};

  for (final page in pages) {
    for (final section in page.sections) {
      final id = section.id;
      final first = homes[id];
      if (first != null) problems.add('${page.path}: $id is also in $first');
      homes[id] = page.path;
      if (!section.isRule) continue;

      headings[id] = section.heading;
      if (!_keyword.hasMatch(section.heading)) {
        problems.add(
          '${page.path}: $id needs a heading that starts with '
          "DO, DON'T, PREFER, AVOID or CONSIDER and ends with a full stop",
        );
      }
      if (!_status.hasMatch(section.body.split('\n').first)) {
        problems.add('${page.path}: $id needs a Status line');
      }
    }

    final prose = page.source.replaceAll(_fence, '');
    final marked = _section.allMatches(prose).length;
    if (RegExp(r'^###? ', multiLine: true).allMatches(prose).length != marked) {
      problems.add('${page.path}: a heading has no id on the line above it');
    }
  }

  final listed = {for (final page in pages) page.path};
  for (final file in Directory(references).listSync().whereType<File>()) {
    final path = file.path.replaceAll(r'\', '/');
    if (!listed.contains(path)) problems.add('$path: not in the page list');
  }

  for (final page in pages) {
    _checkLinks(page, homes, headings, problems);
  }

  for (final path in ['README.md', 'AGENTS.md', '$skill/SKILL.md']) {
    _checkPaths(path, problems);
  }

  const dropIn = '$skill/assets/AGENTS.md';
  final cited = RegExp(r'\[([a-z0-9]+(?:-[a-z0-9]+)+)\](?!\()');
  for (final match in cited.allMatches(File(dropIn).readAsStringSync())) {
    if (!headings.containsKey(match[1])) {
      problems.add('$dropIn: the guide has no rule ${match[1]}');
    }
  }

  final skillText = File('$skill/SKILL.md').readAsStringSync();
  if (!skillText.contains('\n${headings.length} rules,')) {
    problems.add('$skill/SKILL.md: the guide has ${headings.length} rules');
  }

  _checkVersions(problems);

  return problems;
}

/// Each marketplace reads its own file, and they must name one version.
void _checkVersions(List<String> problems) {
  final released = RegExp(
    r'^## (\d+\.\d+\.\d+) - ',
    multiLine: true,
  ).firstMatch(File('CHANGELOG.md').readAsStringSync())![1];

  for (final path in [
    'plugin.json',
    '.claude-plugin/plugin.json',
    'gemini-extension.json',
  ]) {
    if (!File(path).readAsStringSync().contains('"version": "$released"')) {
      problems.add('$path: the last version in CHANGELOG.md is $released');
    }
  }
}

void _checkLinks(
  Page page,
  Map<String, String> homes,
  Map<String, String> headings,
  List<String> problems,
) {
  final prose = page.source.replaceAll(_fence, '');

  for (final match in _link.allMatches(prose)) {
    final target = match[1]!;
    if (target.startsWith('http')) continue;

    final [file, ...rest] = target.split('#');
    final home = file.isEmpty ? page.path : '$references/$file';
    final isSound = rest.isEmpty
        ? File(home).existsSync()
        : homes[rest.first] == home;
    if (!isSound) problems.add('${page.path}: broken link $target');
  }

  // A list of rules must repeat each heading word for word.
  final entry = RegExp(
    r"^- \[((?:DO|DON'T|PREFER|AVOID|CONSIDER) .+)\]\([^)#]*#([a-z0-9-]+)\)$",
    multiLine: true,
  );
  for (final match in entry.allMatches(prose)) {
    if (headings[match[2]] != match[1]) {
      problems.add('${page.path}: ${match[2]} has another heading now');
    }
  }
}

void _checkPaths(String path, List<String> problems) {
  final folder = File(path).parent.path;
  final prose = File(path).readAsStringSync().replaceAll(_fence, '');
  for (final match in _link.allMatches(prose)) {
    final target = match[1]!.split('#').first;
    if (target.isEmpty || target.startsWith('http')) continue;
    if (FileSystemEntity.typeSync('$folder/$target') ==
        FileSystemEntityType.notFound) {
      problems.add('$path: broken link $target');
    }
  }
}

// Build ----------------------------------------------------------------------

void build(List<Page> pages) {
  final folder = Directory(output);
  if (folder.existsSync()) folder.deleteSync(recursive: true);
  Directory('$output/md').createSync(recursive: true);

  for (final name in ['style.css', 'script.js']) {
    File('site/$name').copySync('$output/$name');
  }
  // GitHub Pages would otherwise run the files through Jekyll.
  File('$output/.nojekyll').createSync();

  final html = File('site/template.html')
      .readAsStringSync()
      .replaceFirst('<!-- nav -->', _nav(pages))
      .replaceFirst(
        '<!-- pages -->',
        [
          for (final (index, page) in pages.indexed) _page(pages, index, page),
        ].join('\n'),
      );
  File('$output/index.html').writeAsStringSync(html);

  _writeForAgents(pages);
}

/// `llms.txt` lists the pages, and `llms-full.txt` holds them all.
void _writeForAgents(List<Page> pages) {
  final guide = pages.where((page) => page.id != 'overview').toList();
  final index = StringBuffer()
    ..writeln('# Flutter Engineering Guide')
    ..writeln()
    ..writeln(
      '> Rules for building Flutter apps with Riverpod, go_router and '
      'feature-first clean architecture. Each rule has an id, a reason, and good and bad '
      'samples.',
    )
    ..writeln()
    ..writeln('- [AGENTS.md](AGENTS.md): the short form, for a project root');

  for (final MapEntry(key: group, value: ids) in groups.entries) {
    index.write('\n## $group\n\n');
    for (final page in guide.where((page) => ids.contains(page.id))) {
      final lead = page.intro.split('\n').first;
      index.writeln('- [${page.title}](md/${page.id}.md): $lead');
      File(page.path).copySync('$output/md/${page.id}.md');
    }
  }

  File('$output/llms.txt').writeAsStringSync('$index');
  File(
    '$output/llms-full.txt',
  ).writeAsStringSync(guide.map((page) => page.source).join('\n'));
  File('$skill/assets/AGENTS.md').copySync('$output/AGENTS.md');
}

String _nav(List<Page> pages) {
  final titles = {for (final page in pages) page.id: page.title};

  return [
    for (final MapEntry(key: group, value: ids) in groups.entries) ...[
      '<h2>$group</h2><ul>',
      for (final id in ids)
        '<li><a href="#$id" data-nav="$id">'
            '${id == 'overview' ? 'Overview' : _inline(titles[id]!)}</a></li>',
      '</ul>',
    ],
  ].join();
}

String _page(List<Page> pages, int index, Page page) {
  final [lead, ...rest] = page.intro.split('\n\n');
  final outline = [
    for (final section in page.sections)
      '<li><a href="#${section.id}">${_heading(section)}</a></li>',
  ].join();
  final copy = page.rules.isEmpty
      ? ''
      : '<p class="grab"><button type="button" class="copyrules">'
            'Copy these rules for an agent</button></p>';

  String step(String name, String label, int at) {
    if (at < 0 || at >= pages.length) return '<span></span>';
    return '<a class="$name" href="#${pages[at].id}"><span>$label</span>'
        '${pages[at].id == 'overview' ? 'Overview' : _inline(pages[at].title)}'
        '</a>';
  }

  return '<article class="page" id="${page.id}" data-title="${page.title}">'
      '<div class="body"><h1>${_inline(page.title)}</h1>'
      '<p class="lead">${_inline(lead)}</p>$copy'
      '<details class="jump"><summary>On this page</summary>'
      '<ul>$outline</ul></details>'
      '${_body(rest.join('\n\n'))}'
      '${page.sections.map((section) => _sectionHtml(pages, section)).join()}'
      '<nav class="pager" aria-label="Pages">'
      '${step('prev', 'Previous', index - 1)}${step('next', 'Next', index + 1)}'
      '</nav></div><aside class="toc"><nav aria-label="On this page">'
      '<h2>On this page</h2><ul>$outline</ul></nav></aside></article>';
}

String _sectionHtml(List<Page> pages, Section section) {
  if (!section.isRule) {
    final all = section.id == 'all-rules' ? _allRules(pages) : '';
    return '<section class="part" id="${section.id}">'
        '<h2>${_heading(section)}</h2>${_body(section.body)}$all</section>';
  }

  final [first, ...rest] = section.body.split('\n');
  final status = _status.firstMatch(first)!;
  final label = status[1] == 'adopted' ? 'Adopted' : 'Proposed';

  return '<section class="rule" id="${section.id}">'
      '<h3>${_heading(section)}<a class="anchor" href="#${section.id}" '
      'aria-label="Link to this rule">#</a></h3>'
      '<p class="meta"><span class="rating r-${status[1]}">$label</span>'
      '<span>Checked by ${_inline(status[2]!)}</span>'
      '<span class="rid">${section.id}</span></p>'
      '${_body(rest.join('\n'))}</section>';
}

String _allRules(List<Page> pages) => [
  for (final page in pages)
    if (page.rules.isNotEmpty) ...[
      '<h3 class="sumh"><a href="#${page.id}">${_inline(page.title)}</a></h3>',
      '<ul class="rules">',
      for (final rule in page.rules)
        '<li><a href="#${rule.id}">${_heading(rule, wrap: true)}</a></li>',
      '</ul>',
    ],
].join();

String _heading(Section section, {bool wrap = false}) {
  final match = _keyword.firstMatch(section.heading);
  if (match == null) return _inline(section.heading);

  final text = _inline(match[2]!);
  return '${_badge(match[1]!)} ${wrap ? '<span>$text</span>' : text}';
}

String _badge(String keyword) {
  final name = keyword.toLowerCase().replaceAll("'", '');
  return '<span class="kw $name">${keyword.replaceAll("'", '’')}</span>';
}

String _inline(String text) => _links(
  md.markdownToHtml(
    text,
    extensionSet: md.ExtensionSet.gitHubWeb,
    inlineOnly: true,
  ),
);

/// Renders Markdown, then gives each known shape the class its style needs.
String _body(String source) {
  final samples = <String>[];
  final text = source.replaceAllMapped(
    RegExp(
      r'^(?:\*\*(Good|Bad)\*\*\n\n)?```(\w+)\n(.*?)\n```$',
      multiLine: true,
      dotAll: true,
    ),
    (match) {
      samples.add(_sample(match[1], match[2]!, match[3]!));
      return '<div data-sample="${samples.length - 1}"></div>';
    },
  );

  var html = _links(
    md.markdownToHtml(text, extensionSet: md.ExtensionSet.gitHubWeb),
  );

  html = html
      .replaceAllMapped(
        RegExp(r'<blockquote>\s*<p>(.*?)</p>\s*</blockquote>', dotAll: true),
        (match) => '<p class="picture">${match[1]}</p>',
      )
      .replaceAllMapped(
        RegExp(r'<p><em>(.*?)</em></p>', dotAll: true),
        (match) => '<p class="basis">${match[1]}</p>',
      )
      .replaceAll(
        '<p><strong>Trade-off:</strong>',
        '<p class="challenge"><strong>Trade-off:</strong>',
      )
      .replaceAllMapped(
        RegExp(r'<table>.*?</table>', dotAll: true),
        (match) =>
            '<div class="scroll" tabindex="0">${_table(match[0]!)}</div>',
      )
      .replaceAllMapped(
        RegExp(r'<ul>(.*?)</ul>', dotAll: true),
        (match) => _list(match[1]!),
      );

  return html.replaceAllMapped(
    RegExp(r'<div data-sample="(\d+)"></div>'),
    (match) => samples[int.parse(match[1]!)],
  );
}

String _table(String table) {
  final keywords = table.replaceAllMapped(
    RegExp(r"<td>(DO|DON(?:'|&#39;)T|PREFER|AVOID|CONSIDER)</td>"),
    (match) =>
        '<td class="kws">${_badge(match[1]!.replaceAll('&#39;', "'"))}</td>',
  );
  if (!table.contains('Its own notifier')) return keywords;

  return keywords
      .replaceFirst('<table>', '<table class="map">')
      .replaceAll('<td>No</td>', '<td class="no">No</td>');
}

String _list(String items) {
  final all = RegExp(
    r'<li>(.*?)</li>',
    dotAll: true,
  ).allMatches(items).map((match) => match[1]!.trim()).toList();
  bool each(Pattern start) => all.every((item) => item.startsWith(start));

  final rule = RegExp(
    r"^(<a [^>]*>)(DO|DON(?:'|&#39;)T|PREFER|AVOID|CONSIDER) (.*)</a>$",
    dotAll: true,
  );
  if (each(rule)) {
    return '<ul class="rules">${all.map((item) {
      final match = rule.firstMatch(item)!;
      final keyword = match[2]!.replaceAll('&#39;', "'");
      return '<li>${match[1]}${_badge(keyword)} <span>${match[3]}</span></a></li>';
    }).join()}</ul>';
  }

  final card = RegExp(
    r'^(<a [^>]*><strong>.*?</strong>)</a>: (.*)$',
    dotAll: true,
  );
  if (each(card)) {
    return '<ul class="cards">${all.map((item) {
      final match = card.firstMatch(item)!;
      return '<li>${match[1]}<span>${match[2]}</span></a></li>';
    }).join()}</ul>';
  }

  return each('<strong>') ? '<ul class="stack">$items</ul>' : '<ul>$items</ul>';
}

/// Every page is one `#id` on the site, so file names go.
String _links(String html) => html
    .replaceAllMapped(
      RegExp(r'href="(?!http)([a-z-]*)(?:\.md)?(?:#([a-z0-9-]+))?"'),
      (match) => 'href="#${match[2] ?? match[1]}"',
    )
    .replaceAllMapped(
      RegExp(r'<a (href="#([a-z0-9-]+)")>\2</a>'),
      (match) => '<a class="ref" ${match[1]}>${match[2]}</a>',
    );

String _sample(String? verdict, String language, String code) {
  final isDart = language == 'dart';
  final body = isDart ? _highlight(code) : _escape(code);
  final pre = '<pre tabindex="0"><code>$body</code></pre>';
  if (verdict == null) return '<figure class="code">$pre</figure>';

  final mark = verdict == 'Good' ? '✓' : '✕';
  return '<figure class="code ${verdict.toLowerCase()}"><figcaption>'
      '<span class="mark" aria-hidden="true">$mark</span>$verdict'
      '</figcaption>$pre</figure>';
}

String _escape(String code) => code
    .replaceAll('&', '&amp;')
    .replaceAll('<', '&lt;')
    .replaceAll('>', '&gt;');

final _token = RegExp(
  r'''(?<c>//[^\n]*)|(?<s>'[^'\n]*'|"[^"\n]*")|(?<a>@\w+)'''
  r'|(?<k>\b(?:abstract|as|async|await|base|bool|break|case|catch|class|const|'
  r'continue|covariant|default|do|double|else|enum|extends|extension|false|'
  r'final|finally|for|get|if|implements|import|in|int|interface|is|late|mixin|'
  r'new|null|on|override|part|required|rethrow|return|sealed|static|super|'
  r'switch|this|throw|true|try|var|void|while|with|yield)\b)'
  r'|(?<t>\b_?[A-Z]\w*)',
);

String _highlight(String code) => code.splitMapJoin(
  _token,
  onMatch: (match) {
    final token = match as RegExpMatch;
    final name = token.groupNames.firstWhere(
      (name) => token.namedGroup(name) != null,
    );
    return '<span class="$name">${_escape(match[0]!)}</span>';
  },
  onNonMatch: _escape,
);
