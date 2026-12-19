import 'package:flutter_fast/rules/invalid_di_lifetime_rule.dart';

import '../support/harness.dart';

const _annotations = '''
class Riverpod {
  const Riverpod({this.keepAlive = false});

  final bool keepAlive;
}

const riverpod = Riverpod();
''';

void main() {
  ruleTest(
    'flags an auto-disposed repository provider',
    rule: InvalidDiLifetimeRule.new,
    path: 'core/di/parts/repository.dart',
    source: '$_annotations\n@riverpod\nint login() => 1;\n',
    flags: ['@riverpod'],
  );

  ruleTest(
    'flags an auto-disposed service provider',
    rule: InvalidDiLifetimeRule.new,
    path: 'core/di/parts/services.dart',
    source: '$_annotations\n@Riverpod()\nint cache() => 1;\n',
    flags: ['@Riverpod()'],
  );

  ruleTest(
    'accepts a keep-alive repository provider',
    rule: InvalidDiLifetimeRule.new,
    path: 'core/di/parts/repository.dart',
    source: '$_annotations\n@Riverpod(keepAlive: true)\nint login() => 1;\n',
  );

  ruleTest(
    'accepts a keep-alive service provider',
    rule: InvalidDiLifetimeRule.new,
    path: 'core/di/parts/services.dart',
    source: '$_annotations\n@Riverpod(keepAlive: true)\nint cache() => 1;\n',
  );

  ruleTest(
    'ignores a feature provider',
    rule: InvalidDiLifetimeRule.new,
    path: 'features/login/presentation/riverpod/login_provider.dart',
    source: '$_annotations\n@riverpod\nint login() => 1;\n',
  );
}
