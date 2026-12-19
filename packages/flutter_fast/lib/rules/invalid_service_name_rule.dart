import 'package:analyzer/error/error.dart';

import '../src/guide_rules.dart';
import 'di_naming_rule.dart';

/// Every name in the services DI file carries "Service".
final class InvalidServiceNameRule extends DiNamingRule {
  InvalidServiceNameRule()
    : super(
        name: 'invalid_service_name',
        description: 'Names in the services DI file must include "Service".',
        pathSuffix: 'di/parts/services.dart',
        requiredSubstring: 'Service',
      );

  static const LintCode code = LintCode(
    'invalid_service_name',
    'Names in a service file must include "Service".',
    correctionMessage:
        'Try renaming to include "Service".'
        ' Guide: $guideUrl#name-layer-suffix',
    severity: DiagnosticSeverity.WARNING,
  );

  @override
  LintCode get diagnosticCode => code;
}
