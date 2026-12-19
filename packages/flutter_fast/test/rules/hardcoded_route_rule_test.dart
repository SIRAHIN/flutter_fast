import 'package:flutter_fast/rules/hardcoded_route_rule.dart';

import '../support/harness.dart';

const _goRoute = '''
class GoRoute {
  const GoRoute({this.path, this.name});

  final String? path;
  final String? name;
}
''';

const _context = '''
class BuildContext {
  void pushNamed(String name) {}
  void push(String location) {}
  void go(String location) {}
}
''';

void main() {
  ruleTest(
    'flags a literal GoRoute path',
    rule: HardcodedRouteRule.new,
    path: 'core/presentation/router/router.dart',
    source: "$_goRoute\nfinal route = GoRoute(path: '/login');\n",
    flags: ["path: '/login'"],
  );

  ruleTest(
    'flags a literal GoRoute name',
    rule: HardcodedRouteRule.new,
    path: 'core/presentation/router/router.dart',
    source: "$_goRoute\nfinal route = GoRoute(name: 'login');\n",
    flags: ["name: 'login'"],
  );

  ruleTest(
    'accepts a GoRoute path taken from a constant',
    rule: HardcodedRouteRule.new,
    path: 'core/presentation/router/router.dart',
    source:
        "$_goRoute\nconst login = '/login';\nfinal r = GoRoute(path: login);\n",
  );

  ruleTest(
    'flags a literal handed to pushNamed',
    rule: HardcodedRouteRule.new,
    path: 'features/login/presentation/view/login_page.dart',
    source:
        "$_context\nvoid go(BuildContext context) {\n  context.pushNamed('home');\n}\n",
    flags: ["'home'"],
  );

  ruleTest(
    "flags the guide's bad sample, a literal path handed to push",
    rule: HardcodedRouteRule.new,
    path: 'features/login/presentation/view/login_page.dart',
    source:
        "$_context\nvoid f(BuildContext context) {\n  context.push('/registration');\n}\n",
    flags: ["'/registration'"],
  );

  ruleTest(
    'flags a literal path handed to go',
    rule: HardcodedRouteRule.new,
    path: 'features/login/presentation/view/login_page.dart',
    source:
        "$_context\nvoid f(BuildContext context) {\n  context.go('/home');\n}\n",
    flags: ["'/home'"],
  );

  ruleTest(
    'accepts push on something that is not a route',
    rule: HardcodedRouteRule.new,
    path: 'features/login/presentation/view/login_page.dart',
    source:
        "class Stack {\n  void push(String v) {}\n}\n\nvoid f(Stack s) {\n  s.push('value');\n}\n",
  );

  ruleTest(
    'flags an interpolated path handed to push',
    rule: HardcodedRouteRule.new,
    path: 'features/orders/presentation/view/orders_page.dart',
    source:
        "$_context\nvoid f(BuildContext context, int id) {\n  context.push('/orders/\$id');\n}\n",
    flags: ["'/orders/\$id'"],
  );

  ruleTest(
    'accepts an interpolated string that does not start with a slash',
    rule: HardcodedRouteRule.new,
    path: 'features/orders/presentation/view/orders_page.dart',
    source:
        "class Stack {\n  void push(String v) {}\n}\n\nvoid f(Stack s, int id) {\n  s.push('\$id');\n}\n",
  );
}
