import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

import '../src/guide_rules.dart';
import '../src/paths.dart';

/// Enforces the DI lifetime table: providers in the repository,
/// services, and externals parts of `core/di` are
/// `@Riverpod(keepAlive: true)`.
final class InvalidDiLifetimeRule extends AnalysisRule {
  InvalidDiLifetimeRule()
    : super(
        name: 'invalid_di_lifetime',
        description:
            'Repository, service, and external providers are '
            '@Riverpod(keepAlive: true).',
      );

  static const LintCode code = LintCode(
    'invalid_di_lifetime',
    'This provider does not follow the DI lifetime rule for its file.',
    correctionMessage:
        'Use @Riverpod(keepAlive: true) in repository.dart, services.dart, '
        'and externals.dart.'
        ' Guide: $guideUrl#state-lifetime-follows-owner',
    severity: DiagnosticSeverity.WARNING,
  );

  static const _keepAliveFiles = [
    'di/parts/repository.dart',
    'di/parts/services.dart',
    'di/parts/externals.dart',
  ];

  @override
  LintCode get diagnosticCode => code;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    final visitor = _Visitor(this, context);
    registry.addFunctionDeclaration(this, visitor);
    registry.addClassDeclaration(this, visitor);
  }
}

final class _Visitor extends SimpleAstVisitor<void> {
  _Visitor(this.rule, this.context);

  final InvalidDiLifetimeRule rule;
  final RuleContext context;

  void _checkMetadata(NodeList<Annotation> metadata) {
    final path = posixPath(context);
    final shouldKeepAlive = InvalidDiLifetimeRule._keepAliveFiles.any(
      path.endsWith,
    );
    if (!shouldKeepAlive) return;

    for (final annotation in metadata) {
      final name = annotation.name.name;
      if (name == 'riverpod') {
        rule.reportAtNode(annotation);
      }
      if (name == 'Riverpod') {
        final source = annotation.toSource();
        final isKeptAlive = source.contains('keepAlive: true');
        if (!isKeptAlive) rule.reportAtNode(annotation);
      }
    }
  }

  @override
  void visitFunctionDeclaration(FunctionDeclaration node) {
    _checkMetadata(node.metadata);
  }

  @override
  void visitClassDeclaration(ClassDeclaration node) {
    _checkMetadata(node.metadata);
  }
}
