import 'package:flutter_fast/rules/cross_service_import_rule.dart';

import '../support/harness.dart';

void main() {
  ruleTest(
    'flags a service importing another service',
    rule: CrossServiceImportRule.new,
    path: 'features/login/data/services/cache/cache_service.dart',
    source: "import '../network/rest_client.dart';\n",
    flags: ["import '../network/rest_client.dart';"],
    siblings: {
      'features/login/data/services/network/rest_client.dart': '// empty\n',
    },
  );

  ruleTest(
    'flags a service importing a service of another feature',
    rule: CrossServiceImportRule.new,
    path: 'features/login/data/services/network/login_service.dart',
    source: "import '../../../../profile/data/services/network/client.dart';\n",
    flags: [
      "import '../../../../profile/data/services/network/client.dart';",
    ],
    siblings: {
      'features/profile/data/services/network/client.dart': '// empty\n',
    },
  );

  ruleTest(
    'flags a service importing a service of core',
    rule: CrossServiceImportRule.new,
    path: 'features/login/data/services/network/login_service.dart',
    source: "import '../../../../../core/data/services/network/client.dart';\n",
    flags: [
      "import '../../../../../core/data/services/network/client.dart';",
    ],
    siblings: {'core/data/services/network/client.dart': '// empty\n'},
  );

  ruleTest(
    'accepts an import within the same service',
    rule: CrossServiceImportRule.new,
    path: 'features/login/data/services/network/transport/dio_builder.dart',
    source: "import '../rest_client.dart';\n",
    siblings: {
      'features/login/data/services/network/rest_client.dart': '// empty\n',
    },
  );

  ruleTest(
    'ignores a repository composing services',
    rule: CrossServiceImportRule.new,
    path: 'features/login/data/repositories/login_repository_impl.dart',
    source: "import '../services/network/rest_client.dart';\n",
    siblings: {
      'features/login/data/services/network/rest_client.dart': '// empty\n',
    },
  );
}
