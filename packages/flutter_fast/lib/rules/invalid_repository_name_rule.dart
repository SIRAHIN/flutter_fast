import 'package:analyzer/error/error.dart';

import '../src/guide_rules.dart';
import 'di_naming_rule.dart';

/// Every name in the repository DI file carries "Repository".
final class InvalidRepositoryNameRule extends DiNamingRule {
  InvalidRepositoryNameRule()
    : super(
        name: 'invalid_repository_name',
        description:
            'Names in the repository DI file must include '
            '"Repository".',
        pathSuffix: 'di/parts/repository.dart',
        requiredSubstring: 'Repository',
      );

  static const LintCode code = LintCode(
    'invalid_repository_name',
    'Names in a repository file must include "Repository".',
    correctionMessage:
        'Try renaming to include "Repository".'
        ' Guide: $guideUrl#name-layer-suffix',
    severity: DiagnosticSeverity.WARNING,
  );

  @override
  LintCode get diagnosticCode => code;
}
