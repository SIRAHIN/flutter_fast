import 'dart:io';

import 'package:test/test.dart';

const script = 'skills/flutter-expart-feature-fast/scripts/share_lesson.dart';

/// A draft that shares nothing from a project.
String draft({
  String title = 'An agent put a rule in a widget',
  String rule = 'arch-one-path',
  String lesson = 'The agent called the repository from a widget.',
  String good = 'final orders = ref.watch(ordersProvider);',
  String bad = 'final orders = ref.read(orderRepositoryProvider);',
}) =>
    '# $title\n\n## Rule\n\n$rule\n\n## Lesson\n\n$lesson\n\n'
    '## Good\n\n```dart\n$good\n```\n\n## Bad\n\n```dart\n$bad\n```\n';

void main() {
  late Directory project;

  void write(String path, String text) {
    File('${project.path}/$path')
      ..createSync(recursive: true)
      ..writeAsStringSync(text);
  }

  ProcessResult run(String text) {
    write('.flutter-guide/draft.md', text);
    return Process.runSync(Platform.resolvedExecutable, [
      script,
      '${project.path}/.flutter-guide/draft.md',
      project.path,
    ]);
  }

  void expectStopped(String text, String because) {
    final result = run(text);
    expect(result.exitCode, 1, reason: '${result.stdout}');
    expect(result.stderr, contains(because));
    expect(result.stdout, isNot(contains('https://')));
  }

  setUp(() {
    project = Directory.systemTemp.createTempSync('clinic_');
    write('pubspec.yaml', 'name: norvik_care_app\n');
    write(
      'android/app/build.gradle.kts',
      'applicationId = "com.helsebro.patient"\n',
    );
    write(
      'ios/Runner/Info.plist',
      '<key>CFBundleDisplayName</key>\n<string>Pillevakt</string>\n',
    );
    write(
      'android/app/src/main/AndroidManifest.xml',
      '<application android:label="Dosevenn">',
    );
    write('lib/src/ord.dart', "const t = 'Husk å ta medisinen';\n");
    write('CONTEXT.md', '# Words\n\n**Triage slot**: a time for a nurse.\n');
    write('.env', 'API=https://api.sykehus-nord.no/v1\n');
    write('lib/src/dose.dart', '''
class InsulinDoseEntity {}
enum WardTier { bronze, palliative(2), intensive }
class HomePage extends StatelessWidget {
  @override
  Widget build(BuildContext context) => const Text('Take it before breakfast');
  void settleWardCredit() {}
}
final key = json['admission_band'];
final isLate = dose.minutesSinceLastMeal > 45 && dose.units >= 12;
''');
    for (final arguments in [
      ['init', '-q'],
      ['config', 'user.name', 'Ingrid Solbakken'],
      ['config', 'user.email', 'ingrid@fjordsoft.no'],
      ['remote', 'add', 'origin', 'git@github.com:kystdata/pasient.git'],
    ]) {
      Process.runSync('git', arguments, workingDirectory: project.path);
    }
  });

  tearDown(() => project.deleteSync(recursive: true));

  group('A draft with nothing from the project', () {
    test('gives a filled-in form', () {
      final result = run(draft());
      expect(result.exitCode, 0, reason: '${result.stderr}');

      final link = Uri.parse(
        RegExp(r'https://\S+').firstMatch('${result.stdout}')![0]!,
      );
      expect(link.host, 'github.com');
      expect(link.path, '/SIRAHIN/flutter_fast/issues/new');
      expect(link.queryParameters, {
        'template': 'share-a-lesson.yml',
        'title': 'Lesson: An agent put a rule in a widget',
        'rule': 'arch-one-path',
        'lesson': 'The agent called the repository from a widget.',
        'good': 'final orders = ref.watch(ordersProvider);',
        'bad': 'final orders = ref.read(orderRepositoryProvider);',
        'project': matches(r'^[0-9a-f]{8}$'),
      });
    });

    test('keeps one random project code, and tells git to ignore it', () {
      String code() =>
          RegExp(r'project=(\w+)').firstMatch('${run(draft()).stdout}')![1]!;
      expect(code(), code());

      final status = Process.runSync('git', [
        'status',
        '--porcelain',
        '-uall',
      ], workingDirectory: project.path);
      expect(status.stdout, isNot(contains('.flutter-guide')));
    });

    test('may have no rule', () {
      expect(run(draft(rule: 'none')).exitCode, 0);
    });

    test('may use lines that every Flutter app has', () {
      const code =
          'Widget build(BuildContext context, WidgetRef ref) {\n'
          '  return const Placeholder();\n}';
      write('lib/a.dart', 'class A {\n  @override\n  $code\n}\n');
      expect(run(draft(good: code)).exitCode, 0);
    });

    test('may use a name that the guide uses too', () {
      write('lib/order.dart', 'class OrderRepository {}');
      expect(run(draft(bad: 'OrderRepository();')).exitCode, 0);
    });
  });

  group('A name from the project stops the draft:', () {
    final names = {
      'the package': 'Norvik',
      'the package, as one word': 'NorvikCare',
      'the app id': 'helsebro',
      'the name on the iPhone': 'Pillevakt',
      'the name on Android': 'Dosevenn',
      'the host': 'sykehus-nord',
      'the repository owner': 'kystdata',
      'the repository': 'pasient',
      'the person': 'Solbakken',
      'the company in the email': 'Fjordsoft',
      'a class': 'InsulinDoseEntity()',
      'a class, in words': 'an insulin dose',
      'a class, in capitals': 'INSULIN_DOSE',
      'a class, with another suffix': 'insulinDoseProvider',
      'a class, in one lower-case word': 'insulindose',
      'a word of an entity': 'insulin',
      'a value of an enum': 'palliative',
      'a method': 'settleWardCredit()',
      'a JSON key': 'admission_band',
      'a word of the business': 'triage slots',
    };
    names.forEach((where, name) {
      test(where, () {
        expectStopped(draft(lesson: 'It was $name again.'), 'project');
        expectStopped(draft(bad: 'final it = "$name";'), 'project');
        expectStopped(draft(title: 'About $name'), 'project');
      });
    });
  });

  group('Copied text stops the draft:', () {
    test('a line of code', () {
      expectStopped(
        draft(
          bad:
              'final isLate =  dose.minutesSinceLastMeal > 45 '
              '&& dose.units >= 12;',
        ),
        'copied',
      );
    });

    test('a text on the screen', () {
      expectStopped(draft(lesson: 'Take it before breakfast'), 'copied');
      expectStopped(draft(lesson: 'Husk å ta medisinen'), 'copied');
    });
  });

  group('Private data stops the draft:', () {
    final values = {
      'an email': 'ola.n@mail.example',
      'a link': 'https://example.com/a',
      'a host': 'api.example.com',
      'an IP address': '10.20.30.40',
      'a phone number': '+47 912 34 567',
      'a long number': '4839201758',
      'a UUID': '3f2b8c1e-9a47-4d21-8f0a-6b1c2d3e4f5a',
      'a token': 'sk_live_a8Fk29dLq0ZxPw7',
      'a token with no digits': 'AbCdEfGhIjKlMnOpQrStUvWxYz',
      'a JWT': 'eyJhbGciOiJIUzI1NiJ9.eyJzdWIiOiIxIn0.abc',
      'a private key': '-----BEGIN PRIVATE KEY-----',
      'a file path': 'lib/src/cart/cart_page.dart',
      'a home folder': '/Users/ola/app',
      'a street': '12 Harbour Street',
    };
    values.forEach((what, value) {
      test(what, () => expectStopped(draft(lesson: 'See $value'), 'private'));
    });
  });

  group('The form is closed:', () {
    test('no other heading', () {
      expectStopped('${draft()}\n## Logs\n\nx\n', 'Logs');
    });

    test('no text outside the headings', () {
      expectStopped(draft(title: 'A\n\nMore here'), 'title');
    });

    test('no empty part', () => expectStopped(draft(good: ''), 'Good'));

    test('no unknown rule', () {
      expectStopped(draft(rule: 'not-a-rule'), 'rule');
    });

    test('no long text', () {
      expectStopped(draft(lesson: 'a word ' * 100), 'Lesson');
      expectStopped(draft(bad: 'run();\n' * 30), 'Bad');
    });
  });

  test('A folder that is not a project stops the draft', () {
    File('${project.path}/pubspec.yaml').deleteSync();
    expectStopped(draft(), 'pubspec.yaml');
  });

  test('In a repo with many packages, it reads them all', () {
    write('packages/pay/pubspec.yaml', 'name: pay\n');
    write('packages/pay/lib/a.dart', 'class CoPayBracket {}');
    write('apps/one/pubspec.yaml', 'name: one_app\n');
    write('apps/one/draft.md', draft(lesson: 'It was CoPayBracket.'));
    final result = Process.runSync(Platform.resolvedExecutable, [
      script,
      '${project.path}/apps/one/draft.md',
      '${project.path}/apps/one',
    ]);
    expect(result.exitCode, 1);
    expect(result.stderr, contains('project'));
  });
}
