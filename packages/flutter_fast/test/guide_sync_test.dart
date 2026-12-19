import 'dart:convert';
import 'dart:io';

import 'package:flutter_fast/main.dart';
import 'package:flutter_fast/src/guide_rules.dart';
import 'package:test/test.dart';

/// The guide and the lints must say the same thing.
///
/// These tests read the guide's rule pages from the repository this
/// package lives in. They fail when a rule cites a lint that does not
/// exist, when a lint names a rule the guide does not have, and when the
/// two disagree on whether the lint covers the whole rule.
const _references = '../../skills/flutter-expart-feature-fast/references';

final _anchor = RegExp(r'<a id="([a-z0-9-]+)"></a>');
final _status = RegExp(r'^Status: (?:adopted|proposed) · Checked by: (.+)$');
final _cite = RegExp(r'`flutter_fast/([a-z_]+)`( \(partly[^)]*\))?');

/// `rule id -> {lint name -> partly}` as the guide's pages state it.
Map<String, Map<String, bool>> _guideCitations() {
  final cited = <String, Map<String, bool>>{};
  final pages = Directory(
    _references,
  ).listSync().whereType<File>().where((file) => file.path.endsWith('.md'));
  for (final page in pages) {
    String? ruleId;
    for (final line in page.readAsLinesSync()) {
      ruleId = _anchor.firstMatch(line)?.group(1) ?? ruleId;
      final status = _status.firstMatch(line);
      if (status == null || ruleId == null) continue;
      for (final cite in _cite.allMatches(status.group(1)!)) {
        (cited[ruleId] ??= {})[cite.group(1)!] = cite.group(2) != null;
      }
    }
  }

  return cited;
}

/// The same shape, built from [guideRules].
Map<String, Map<String, bool>> _manifestCitations() {
  final cited = <String, Map<String, bool>>{};
  guideRules.forEach((lint, checks) {
    for (final check in checks) {
      (cited[check.ruleId] ??= {})[lint] = check.isPartial;
    }
  });

  return cited;
}

void main() {
  final rules = fastRules();

  test('every registered lint is in the manifest, and nothing else is', () {
    expect(guideRules.keys.toSet(), {for (final rule in rules) rule.name});
  });

  test('the guide and the manifest cite the same lints for each rule', () {
    expect(_guideCitations(), _manifestCitations());
  });

  test('a lint that checks a guide rule links to it in its message', () {
    for (final rule in rules) {
      final checks = guideRules[rule.name]!;
      if (checks.isEmpty) continue;
      final messages = [
        for (final code in rule.diagnosticCodes) code.correctionMessage ?? '',
      ];
      expect(
        messages,
        everyElement(contains('$guideUrl#${checks.first.ruleId}')),
        reason: '${rule.name} should link to ${checks.first.ruleId}',
      );
    }
  });

  test('the package has the same version as the guide', () {
    final plugin =
        jsonDecode(File('../../plugin.json').readAsStringSync())
            as Map<String, dynamic>;
    final pubspec = File('pubspec.yaml').readAsStringSync();
    expect(pubspec, contains('\nversion: ${plugin['version']}\n'));
  });
}
