import 'package:analysis_server_plugin/plugin.dart';
import 'package:analysis_server_plugin/registry.dart';
import 'package:analyzer/analysis_rule/analysis_rule.dart';

import 'rules/cross_feature_import_rule.dart';
import 'rules/cross_service_import_rule.dart';
import 'rules/direct_dio_call_rule.dart';
import 'rules/hardcoded_design_value_rule.dart';
import 'rules/hardcoded_route_rule.dart';
import 'rules/hardcoded_text_rule.dart';
import 'rules/invalid_di_lifetime_rule.dart';
import 'rules/invalid_layer_import_rule.dart';
import 'rules/invalid_repository_name_rule.dart';
import 'rules/invalid_service_name_rule.dart';
import 'rules/svg_outside_svg_icon_rule.dart';
import 'rules/text_style_outside_typography_rule.dart';
import 'rules/widget_returning_helper_rule.dart';

/// The entry point the Dart analysis server looks for: a top-level
/// variable named [plugin].
final plugin = FlutterGuardianPlugin();

/// Every lint the plugin registers. The sync test reads this list, so a
/// lint added here without an entry in `guideRules` fails the build.
List<AnalysisRule> fastRules() => [
  InvalidRepositoryNameRule(),
  InvalidServiceNameRule(),
  InvalidLayerImportRule(),
  InvalidDiLifetimeRule(),
  HardcodedRouteRule(),
  DirectDioCallRule(),
  WidgetReturningHelperRule(),
  HardcodedTextRule(),
  HardcodedDesignValueRule(),
  CrossFeatureImportRule(),
  CrossServiceImportRule(),
  SvgOutsideSvgIconRule(),
  TextStyleOutsideTypographyRule(),
];

/// The lints that check the Flutter Engineering Guide's rules.
/// Registered as warning rules so they are enabled by default —
/// `dart analyze` treats warnings as fatal, which is what makes the
/// rules gate builds without any consumer configuration.
final class FlutterGuardianPlugin extends Plugin {
  @override
  String get name => 'flutter_fast';

  @override
  void register(PluginRegistry registry) {
    fastRules().forEach(registry.registerWarningRule);
  }
}
