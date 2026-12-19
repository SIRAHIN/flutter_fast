import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

import '../src/guide_rules.dart';
import '../src/paths.dart';

/// A feature's presentation layer is closed: a file under
/// `features/<x>/` never imports from `features/<y>/presentation/`,
/// most of all its Riverpod providers. Another feature's repository
/// contract and models are open. Shared widgets and state live in
/// `core/presentation/`, which is outside any feature and so exempt, as
/// are `core/di` and the router that join the features.
final class CrossFeatureImportRule extends AnalysisRule {
  CrossFeatureImportRule()
    : super(
        name: 'cross_feature_import',
        description:
            'A feature never imports another feature\'s presentation code. '
            'Shared state belongs in core/presentation/application_state; '
            'shared widgets in core/presentation/widgets.',
      );

  static const LintCode code = LintCode(
    'cross_feature_import',
    'This import reaches into another feature\'s presentation code.',
    correctionMessage:
        'Use the other feature\'s repository or models, move shared state '
        'to core/presentation/application_state, or shared widgets to '
        'core/presentation/widgets.'
        ' Guide: $guideUrl#arch-no-cross-feature',
    severity: DiagnosticSeverity.WARNING,
  );

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    registry.addImportDirective(this, _Visitor(this, context));
  }
}

final class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final CrossFeatureImportRule rule;
  final RuleContext context;

  @override
  void visitImportDirective(ImportDirective node) {
    final path = posixPath(context);
    final current = featureOf(path);
    if (current == null) return;

    final uri = node.uri.stringValue;
    if (uri == null || uri.startsWith('dart:')) return;

    final target = uri.startsWith('package:')
        ? uri
        : resolveRelative(path, uri);
    final imported = featureOf(target);

    if (imported != null && imported != current && isPresentationFile(target)) {
      rule.reportAtNode(node);
    }
  }
}
