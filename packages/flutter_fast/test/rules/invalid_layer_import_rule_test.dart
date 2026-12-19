import 'package:flutter_fast/rules/invalid_layer_import_rule.dart';

import '../support/harness.dart';

void main() {
  ruleTest(
    'flags data reaching into presentation of its own feature',
    rule: InvalidLayerImportRule.new,
    path: 'features/login/data/repositories/login_repository_impl.dart',
    source: "import '../../presentation/view/login_page.dart';\n",
    flags: ["import '../../presentation/view/login_page.dart';"],
    siblings: {'features/login/presentation/view/login_page.dart': '// empty\n'},
  );

  ruleTest(
    'flags data reaching into core presentation',
    rule: InvalidLayerImportRule.new,
    path: 'features/login/data/repositories/login_repository_impl.dart',
    source: "import '../../../../core/presentation/theme/theme.dart';\n",
    flags: ["import '../../../../core/presentation/theme/theme.dart';"],
    siblings: {'core/presentation/theme/theme.dart': '// empty\n'},
  );

  ruleTest(
    'flags core data reaching into presentation',
    rule: InvalidLayerImportRule.new,
    path: 'core/data/repository.dart',
    source: "import '../presentation/theme/theme.dart';\n",
    flags: ["import '../presentation/theme/theme.dart';"],
    siblings: {'core/presentation/theme/theme.dart': '// empty\n'},
  );

  ruleTest(
    'flags presentation reaching into a service',
    rule: InvalidLayerImportRule.new,
    path: 'features/login/presentation/view/login_page.dart',
    source: "import '../../data/services/login_service.dart';\n",
    flags: ["import '../../data/services/login_service.dart';"],
    siblings: {'features/login/data/services/login_service.dart': '// empty\n'},
  );

  ruleTest(
    'flags presentation reaching into a service of core',
    rule: InvalidLayerImportRule.new,
    path: 'features/login/presentation/view/login_page.dart',
    source: "import '../../../../core/data/services/storage_service.dart';\n",
    flags: [
      "import '../../../../core/data/services/storage_service.dart';",
    ],
    siblings: {'core/data/services/storage_service.dart': '// empty\n'},
  );

  ruleTest(
    'flags presentation reaching into a service in package form',
    rule: InvalidLayerImportRule.new,
    path: 'features/login/presentation/view/login_page.dart',
    source:
        "import 'package:test/src/features/login/data/services/login_service.dart';\n",
    flags: [
      "import 'package:test/src/features/login/data/services/login_service.dart';",
    ],
    siblings: {'features/login/data/services/login_service.dart': '// empty\n'},
  );

  ruleTest(
    'accepts presentation importing a repository and a model',
    rule: InvalidLayerImportRule.new,
    path: 'features/login/presentation/riverpod/login_provider.dart',
    source:
        "import '../../data/models/login_model.dart';\n"
        "import '../../data/repositories/login_repository.dart';\n",
    siblings: {
      'features/login/data/models/login_model.dart': '// empty\n',
      'features/login/data/repositories/login_repository.dart': '// empty\n',
    },
  );

  ruleTest(
    'accepts presentation importing the models of another feature',
    rule: InvalidLayerImportRule.new,
    path: 'features/login/presentation/riverpod/login_provider.dart',
    source: "import '../../../profile/data/models/profile_model.dart';\n",
    siblings: {'features/profile/data/models/profile_model.dart': '// empty\n'},
  );

  ruleTest(
    'accepts data importing data of the same feature',
    rule: InvalidLayerImportRule.new,
    path: 'features/login/data/repositories/login_repository_impl.dart',
    source: "import '../services/login_service.dart';\n",
    siblings: {'features/login/data/services/login_service.dart': '// empty\n'},
  );

  ruleTest(
    'accepts presentation importing Flutter',
    rule: InvalidLayerImportRule.new,
    path: 'features/login/presentation/view/login_page.dart',
    source: "import 'package:flutter/flutter.dart';\n",
    packages: ['flutter'],
  );

  ruleTest(
    'accepts a presentation folder that is only named services',
    rule: InvalidLayerImportRule.new,
    path: 'features/map/presentation/view/map_page.dart',
    source: "import '../widgets/services/legend.dart';\n",
    siblings: {'features/map/presentation/widgets/services/legend.dart': '// empty\n'},
  );

  ruleTest(
    'accepts a package that has a services folder of its own',
    rule: InvalidLayerImportRule.new,
    path: 'features/map/presentation/view/map_page.dart',
    source: "import 'package:charts/data/services/series.dart';\n",
    packageFiles: {'charts': 'lib/data/services/series.dart'},
  );

  ruleTest(
    'ignores a file outside any layer',
    rule: InvalidLayerImportRule.new,
    path: 'core/di/parts/repository.dart',
    source: "import '../../../features/login/data/services/login_service.dart';\n",
    siblings: {'features/login/data/services/login_service.dart': '// empty\n'},
  );
}
