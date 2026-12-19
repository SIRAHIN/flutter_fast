import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';
import 'package:analyzer/error/error.dart';

import '../src/guide_rules.dart';
import '../src/paths.dart';

/// Enforces the import directions inside the feature-first layout: a
/// `data` layer never imports a `presentation` layer, and a
/// `presentation` layer never imports a service. Widgets and notifiers
/// reach services only through a repository. Both rules hold for a
/// feature's layers and for the layers of `core`.
final class InvalidLayerImportRule extends AnalysisRule {
  InvalidLayerImportRule()
    : super(
        name: 'invalid_layer_import',
        description:
            'Imports must follow the layer rules: data never imports '
            'presentation, and presentation never imports a service.',
      );

  static const LintCode code = LintCode(
    'invalid_layer_import',
    'This import crosses a layer boundary the architecture forbids.',
    correctionMessage:
        'Data never imports presentation. Presentation reaches a service '
        'through a repository.'
        ' Guide: $guideUrl#arch-layers',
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

  final InvalidLayerImportRule rule;
  final RuleContext context;

  @override
  void visitImportDirective(ImportDirective node) {
    final path = posixPath(context);
    final layer = layerOf(path);
    if (layer == null) return;
    final uri = node.uri.stringValue;
    if (uri == null || uri.startsWith('dart:')) return;

    // A relative import is resolved first, so a folder that is only
    // named `data` or `services`, deeper in presentation or in another
    // package, is not mistaken for a layer.
    final target = uri.startsWith('package:')
        ? uri
        : resolveRelative(path, uri);

    final isForbidden = switch (layer) {
      'data' => isPresentationFile(target),
      'presentation' => isServiceFile(target),
      _ => false,
    };

    if (isForbidden) rule.reportAtNode(node);
  }
}
