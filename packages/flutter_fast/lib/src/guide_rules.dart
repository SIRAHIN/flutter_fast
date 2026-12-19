/// The link between this package and the Flutter Engineering Guide.
///
/// The guide and the lints ship from one repository under one tag, and
/// this file is the single list of which lint checks which guide rule.
/// `test/guide_sync_test.dart` fails when it and the guide's
/// `Checked by:` lines disagree, so neither side can change alone.
library;

/// Where the guide is published. A rule id is an anchor on this page.
const guideUrl = 'https://sirahin.github.io/flutter_fast/';

/// One guide rule a lint checks.
final class GuideRuleCheck {
  const GuideRuleCheck(this.ruleId, {this.isPartial = false});

  /// The rule's id in the guide, such as `nav-route-enum`.
  final String ruleId;

  /// True when the lint catches only some breaches of the rule, so
  /// review still has to look for the rest. The guide then says
  /// `(partly)` after the lint's name.
  final bool isPartial;
}

/// Every lint in the package, by name, with the guide rules it checks.
///
/// An empty list means the lint enforces a convention of the template
/// that the guide does not state as a rule.
const guideRules = <String, List<GuideRuleCheck>>{
  'invalid_layer_import': [
    GuideRuleCheck('arch-layers', isPartial: true),
    GuideRuleCheck('layer-service-types-stay', isPartial: true),
  ],
  'cross_feature_import': [GuideRuleCheck('arch-no-cross-feature')],
  'cross_service_import': [GuideRuleCheck('layer-services-apart')],
  'invalid_di_lifetime': [GuideRuleCheck('state-lifetime-follows-owner')],
  'invalid_repository_name': [
    GuideRuleCheck('name-layer-suffix', isPartial: true),
  ],
  'invalid_service_name': [
    GuideRuleCheck('name-layer-suffix', isPartial: true),
  ],
  'hardcoded_route': [GuideRuleCheck('nav-route-enum')],
  'direct_dio_call': [GuideRuleCheck('arch-wrap-packages', isPartial: true)],
  'widget_returning_helper': [GuideRuleCheck('ui-widget-classes')],
  'hardcoded_design_value': [GuideRuleCheck('ui-tokens', isPartial: true)],
  'text_style_outside_typography': [
    GuideRuleCheck('ui-tokens', isPartial: true),
  ],
  'hardcoded_text': [],
  'svg_outside_svg_icon': [],
};
