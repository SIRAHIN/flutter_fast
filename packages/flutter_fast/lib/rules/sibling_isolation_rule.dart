import 'package:analyzer/analysis_rule/analysis_rule.dart';
import 'package:analyzer/analysis_rule/rule_context.dart';
import 'package:analyzer/analysis_rule/rule_visitor_registry.dart';
import 'package:analyzer/dart/ast/ast.dart';
import 'package:analyzer/dart/ast/visitor.dart';

import '../src/paths.dart';

/// Base for isolation rules over sibling directories: a file inside
/// `<marker><x>/` must not import from `<marker><y>/`. Siblings are told
/// apart by their owner too, so `features/a/data/services/network/` and
/// `features/b/data/services/network/` are two different services. The
/// concrete rules supply the marker and the diagnostic.
abstract base class SiblingIsolationRule extends AnalysisRule {
  SiblingIsolationRule({
    required super.name,
    required super.description,
    required this.marker,
  });

  /// The path segment the isolated siblings live under, without a
  /// leading slash — matched in both file paths and package-form import
  /// URIs (for example `data/services/`).
  final String marker;

  @override
  void registerNodeProcessors(
    RuleVisitorRegistry registry,
    RuleContext context,
  ) {
    registry.addImportDirective(this, SiblingIsolationVisitor(this, context));
  }

  /// The sibling directory following [marker], named by where it lives
  /// under `lib/src/`, or null when the path is outside the marked tree.
  String? siblingOf(String path) {
    final index = path.indexOf(marker);
    if (index == -1) return null;
    final segment = path.substring(index + marker.length).split('/').first;
    if (segment.isEmpty) return null;
    final owner = path.substring(0, index);

    return '${srcRelative(owner) ?? owner}$marker$segment';
  }
}

final class SiblingIsolationVisitor extends SimpleAstVisitor<void> {
  SiblingIsolationVisitor(this.rule, this.context);

  final SiblingIsolationRule rule;
  final RuleContext context;

  @override
  void visitImportDirective(ImportDirective node) {
    final path = posixPath(context);
    final current = rule.siblingOf(path);
    if (current == null) return;

    final uri = node.uri.stringValue;
    if (uri == null) return;

    final imported = uri.startsWith('package:')
        ? rule.siblingOf(uri)
        : rule.siblingOf(resolveRelative(path, uri));

    if (imported != null && imported != current) {
      rule.reportAtNode(node);
    }
  }
}
