import 'package:flutter_fast/rules/cross_feature_import_rule.dart';

import '../support/harness.dart';

void main() {
  ruleTest(
    'flags a feature importing the presentation of another feature',
    rule: CrossFeatureImportRule.new,
    path: 'features/login/presentation/view/login_page.dart',
    source: "import '../../../profile/presentation/view/profile_page.dart';\n",
    flags: [
      "import '../../../profile/presentation/view/profile_page.dart';",
    ],
    siblings: {
      'features/profile/presentation/view/profile_page.dart': '// empty\n',
    },
  );

  ruleTest(
    'flags the same import in package form',
    rule: CrossFeatureImportRule.new,
    path: 'features/login/data/repositories/login_repository_impl.dart',
    source:
        "import 'package:test/src/features/profile/presentation/riverpod/profile_provider.dart';\n",
    flags: [
      "import 'package:test/src/features/profile/presentation/riverpod/profile_provider.dart';",
    ],
    siblings: {
      'features/profile/presentation/riverpod/profile_provider.dart':
          '// empty\n',
    },
  );

  ruleTest(
    'accepts the repository and models of another feature',
    rule: CrossFeatureImportRule.new,
    path: 'features/login/presentation/riverpod/login_provider.dart',
    source:
        "import '../../../profile/data/models/profile_model.dart';\n"
        "import '../../../profile/data/repositories/profile_repository.dart';\n",
    siblings: {
      'features/profile/data/models/profile_model.dart': '// empty\n',
      'features/profile/data/repositories/profile_repository.dart':
          '// empty\n',
    },
  );

  ruleTest(
    'accepts an import within the same feature',
    rule: CrossFeatureImportRule.new,
    path: 'features/login/presentation/view/login_page.dart',
    source: "import '../widgets/login_form.dart';\n",
    siblings: {
      'features/login/presentation/widgets/login_form.dart': '// empty\n',
    },
  );

  ruleTest(
    'accepts a feature importing shared core',
    rule: CrossFeatureImportRule.new,
    path: 'features/login/presentation/view/login_page.dart',
    source: "import '../../../../core/presentation/widgets/svg_icon.dart';\n",
    siblings: {'core/presentation/widgets/svg_icon.dart': '// empty\n'},
  );

  ruleTest(
    'accepts the router naming a page of every feature',
    rule: CrossFeatureImportRule.new,
    path: 'core/presentation/router/router.dart',
    source: "import '../../../features/login/presentation/view/login_page.dart';\n",
    siblings: {
      'features/login/presentation/view/login_page.dart': '// empty\n',
    },
  );
}
