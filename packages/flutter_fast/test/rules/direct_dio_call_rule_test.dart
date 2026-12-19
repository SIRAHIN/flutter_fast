import 'package:flutter_fast/rules/direct_dio_call_rule.dart';

import '../support/harness.dart';

const _source = '''
class Dio {
  void get(String path) {}
}

void load(Dio dio) {
  dio.get('/profile');
}
''';

void main() {
  ruleTest(
    'flags a Dio call from a repository',
    rule: DirectDioCallRule.new,
    path: 'features/login/data/repositories/login_repository_impl.dart',
    source: _source,
    flags: ["dio.get('/profile')"],
  );

  ruleTest(
    'allows the network layer to call Dio',
    rule: DirectDioCallRule.new,
    path: 'features/login/data/services/network/transport/dio_builder.dart',
    source: _source,
  );

  ruleTest(
    'ignores a same-named method on another type',
    rule: DirectDioCallRule.new,
    path: 'features/login/data/repositories/login_repository_impl.dart',
    source: '''
class Cache {
  void get(String key) {}
}

void load(Cache cache) {
  cache.get('profile');
}
''',
  );
}
