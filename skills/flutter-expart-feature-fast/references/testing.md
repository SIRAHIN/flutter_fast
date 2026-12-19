# Testing

What a test is worth, and which one to write. The rules follow from seven facts, so start there.

<a id="test-facts"></a>
## Seven facts

1. **A test is worth something only if it can fail.** One that stays green when the code is wrong tells you nothing.
2. **Tests can show that a bug is there. They can never show that none is left.** [Dijkstra said so in 1972](https://www.cs.utexas.edu/~EWD/transcriptions/EWD03xx/EWD340.html). So choose the cases most likely to be wrong, and do not read green as proof.
3. **A bug costs more once users have it.** At your desk, you still have the code in your head. After a release, someone must report it, someone must find it, and users wait for the next version.
4. **To test code, you must control what goes in and see what comes out.** The clock, the network, random numbers and the device are inputs too. If a test cannot replace them, it cannot control them.
5. **Tests are code, and you pay to keep them.** A test tied to how the code works breaks when you tidy up. A test tied to what the code promises breaks only when the promise does.
6. **Slow tests do not get run.** A test nobody runs finds nothing.
7. **Being closer to the real app costs speed.** An end-to-end test covers the most and runs the slowest.

Facts 6 and 7 pull against each other. That is why there are several kinds of test, and why most of them should be small.

<a id="test-which"></a>
## Which test for what

| You changed | Test | Put a fake in place of |
|---|---|---|
| A model | Unit | Nothing. Pass the values in. |
| A provider or notifier | Provider: loading, data, error | Its repositories |
| A repository | Unit: rules, parsing and failures | Its services |
| A widget with logic of its own | Widget | Nothing, or its provider's data |
| A service | Recorded responses, or none | The server |
| A journey the business cannot lose | End to end | Nothing |

<a id="test-can-fail"></a>
### DO write tests that fail when the code breaks.

Status: adopted · Checked by: `review`

From fact 1. Such a test still costs time to run and read, and it makes you feel safe when you are not. Break the code on purpose once. If the test stays green, delete it.

**Good**

```dart
test('refuses a label another address has', () async {
  final service = FakeAddressService([home, office]);
  final addresses = AddressRepositoryImpl(service);

  final result = await addresses.renameAddress(office, ' Home ');

  expect(result, isA<Error>());
  expect(service.labels[office.id], 'Office');
});
```

**Bad**

```dart
test('creates the repository', () {
  expect(AddressRepositoryImpl(FakeAddressService([])), isNotNull);
});
```

<a id="test-fail-first"></a>
### DO write the failing test first, and reproduce a bug before you fix it.

Status: adopted · Checked by: `review`

From facts 1 and 3. A test you have seen fail is one that can. For a bug, the failing test also proves that you found the cause and not something near it, and it stays to catch the bug if it comes back.

**Good**

```text
1. Add a test: " Home " is refused when "Home" is taken.   It fails.
2. Trim the label in the repository.                        It passes.
```

**Bad**

```text
1. Trim the label in the repository.
2. Add a test for it.   It passes, and nobody knows if it could fail.
```

**Exceptions:** A throwaway trial to learn what is possible needs no test. Delete it, then start with the test. If you cannot reproduce a bug in a test, say so in the PR and write down how you did reproduce it.

<a id="test-with-the-change"></a>
### DO change the tests in the same PR as the rule.

Status: adopted · Checked by: `review`

From fact 3. Repositories, notifiers and models hold the decisions, so test those first. A test written weeks later tends to record what the code does, not what it should do.

<a id="test-seams"></a>
### DO pass in the clock, new ids and random numbers.

Status: adopted · Checked by: `review`

From fact 4. Code that asks for the time itself gives a different answer tomorrow, and no test can hold it still. Take the value, or a function that makes it, through the constructor or the call. `core/di` supplies the real one.

**Good**

```dart
final class OrdersRepositoryImpl extends Repository
    implements OrdersRepository {
  const OrdersRepositoryImpl({required this.remote, required this.now});

  final OrdersService remote;
  final DateTime Function() now;

  @override
  Future<Result<Unit, ReturnFailure>> requestReturn(OrderModel order) async {
    if (!order.canBeReturned(at: now())) return Error(ReturnWindowClosed());
    ...
  }
}

test('refuses a return on day 15', () async {
  final order = OrderModel(id: '1', deliveredAt: DateTime(2026, 3, 1));
  final orders = OrdersRepositoryImpl(
    remote: FakeOrdersService(),
    now: () => DateTime(2026, 3, 16),
  );

  expect(await orders.requestReturn(order), isA<Error>());
});
```

**Bad**

```dart
if (!order.canBeReturned(at: DateTime.now())) ...
```

**Exceptions:** A value that no rule reads, such as the time on a log line.

<a id="test-thin-services"></a>
### DO keep logic out of services.

Status: adopted · Checked by: `review`

From fact 4. A service touches the real network, device or package, so it is the part a test can control least. Keep it thin: pass the call on and hand back what came. Put each decision in the repository or the model, where a test can reach it.

**Good**

```dart
Future<Response<dynamic>> getOrders() => _client.get('/orders');
```

**Bad**

```dart
Future<List<OrderModel>> getOrders() async {
  final response = await _client.get('/orders');
  final orders = OrderModel.listFrom(response.data);
  return orders.where((order) => !order.isCancelled).toList();
}
```

**Exceptions:** Logic about the connection itself, such as renewing a token or trying again. Give it a class of its own that takes the client, and test that class.

**See it in flutter_template:** [`TokenManager` and its tests](https://github.com/momshaddinury/flutter_template/blob/81c818860cd3744fd1d81de941c3e87e855b9d10/test/data/services/network/auth/token_manager_test.dart)

<a id="test-fakes"></a>
### PREFER a hand-written fake that keeps state over a mock that checks calls.

Status: adopted · Checked by: `review`

From fact 5. A fake is a small working copy: what you save, you can read back. The test then asks how things ended up, which is the promise. A mock asks which methods ran, which is the inside of the code. Change the order of two calls and the mock fails, though nothing is broken. [Flutter's guide](https://docs.flutter.dev/app-architecture/recommendations) asks for fakes too, and [Google found](https://abseil.io/resources/swe-book/html/ch13.html) that tests full of mocks took constant work and seldom caught a bug.

**Good**

```dart
final class FakeAddressRepository implements AddressRepository {
  FakeAddressRepository(List<AddressModel> saved)
    : labels = {for (final address in saved) address.id: address.label};

  final Map<String, String> labels;

  @override
  Future<Result<Unit, BusinessFailure>> renameAddress(
    String id,
    String label,
  ) async {
    labels[id] = label;
    return const Success(unit);
  }
  ...
}

expect(addresses.labels[office.id], 'Office');
```

**Bad**

```dart
verify(() => repository.getAddresses()).called(1);
verifyNever(() => repository.renameAddress(any(), any()));
```

**Exceptions:** When the call is the promise, such as "sends one crash report". Even then, a fake can keep a list of what it was sent.

**Trade-off:** You write and keep the fake. Share one for each repository. It must keep the promises of the real class, or tests pass for the wrong reason: see [Liskov substitution](liskov-substitution.md).

**See it in flutter_template:** [`FakeCrashReporter`](https://github.com/momshaddinury/flutter_template/blob/81c818860cd3744fd1d81de941c3e87e855b9d10/test/core/base/fake_crash_reporter.dart)

<a id="test-cheapest"></a>
### DO use the cheapest test that can catch the bug.

Status: adopted · Checked by: `review`

From facts 6 and 7. Ask where the mistake could be, and test that place alone. A wrong return window is a mistake in one model. You do not need a screen, a login and a server to find it. Use [the table above](#test-which) to choose.

**Good**

```dart
test('can be returned on day 14', () {
  final order = OrderModel(id: '1', deliveredAt: DateTime(2026, 3, 1));

  expect(order.canBeReturned(at: DateTime(2026, 3, 15)), isTrue);
});
```

**Bad**

```dart
testWidgets('can be returned on day 14', (tester) async {
  await tester.pumpWidget(const ShopApp());
  await signIn(tester);
  await openOrder(tester, '1');
  expect(find.text('Return'), findsOneWidget);
});
```

<a id="test-provider-states"></a>
### DO test the loading, data and error states of a provider.

Status: adopted · Checked by: `review`

From fact 2. Loading and error are the states you seldom see while you build, so mistakes stay there. Override the repository's provider with a fake. The notifier has no seam of its own, so the real one runs, and the test covers its screen logic too.

**Good**

```dart
test('shows loading, then the failure', () async {
  final container = ProviderContainer.test(
    retry: (_, _) => null,
    overrides: [
      ordersRepositoryProvider.overrideWithValue(
        FakeOrdersRepository(failure: BusinessFailure.offline),
      ),
    ],
  );
  final orders = container.listen(orderListProvider, (_, _) {});

  expect(orders.read().isLoading, isTrue);

  await pumpEventQueue();

  expect(orders.read(), isA<AsyncError>());
  expect(orders.read().error, BusinessFailure.offline);
});
```

**Bad**

```dart
// Replaces the thing under test, so it tests the mock.
orderListProvider.overrideWith((ref) async => [order]);
```

**Exceptions:** Turn off `retry` only in tests of a failure. Riverpod 3 [tries a failed provider again](https://riverpod.dev/docs/concepts2/retry) by default, so without this line the state stays at loading. Use `listen`, not `read`, or the provider may be disposed in the middle of the test.

<a id="test-repository"></a>
### DO test that a repository maps data and failures, against a fake service.

Status: adopted · Checked by: `review`

From fact 4. The repository is where the outside world becomes yours. Two things go wrong there: a field lands in the wrong place, or a failure gets the wrong name. Feed it each from a fake service and look at the `Result`.

**Good**

```dart
test('tells the notifier that the device is offline', () async {
  final orders = OrdersRepositoryImpl(FakeOrdersApiService(isOffline: true));

  final result = await orders.getOrders();

  expect(
    result,
    isA<Error>().having((e) => e.error, 'error', BusinessFailure.offline),
  );
});
```

**Bad**

```dart
test('calls the service', () async {
  await orders.getOrders();
  verify(() => service.getOrders()).called(1);
});
```

**Exceptions:** Test a model's `fromJson` with many cases on its own. Then one good answer and one failure are enough here.

<a id="test-widget-logic"></a>
### PREFER widget tests only where a widget has logic of its own.

Status: adopted · Checked by: `review`

From facts 5 and 7. A widget that only draws its state has no decision to get wrong, and a test of it repeats the layout. Test the ones that decide something: a form that checks input, a stepper with a limit, a list that loads more.

The same goes for a check of where a widget sits or how big it is. Ask whether the number is a promise to the user or a copy of the code. A copy breaks on every layout change and catches no bug.

**Good**

```dart
testWidgets('stops at the number in stock', (tester) async {
  await tester.pumpWidget(
    const MaterialApp(home: Material(child: QuantityStepper(max: 2))),
  );

  await tester.tap(find.byTooltip('Add one'));
  await tester.pump();
  await tester.tap(find.byTooltip('Add one'));
  await tester.pump();

  expect(find.text('2'), findsOneWidget);
});
```

**Bad**

```dart
testWidgets('shows a column with three texts', (tester) async {
  await tester.pumpWidget(const OrderSummary(order: order));
  expect(find.byType(Text), findsNWidgets(3));
});

// Repeats the padding from the widget. It fails when the design moves.
testWidgets('puts the total 16 below the lines', (tester) async {
  await tester.pumpWidget(const OrderSummary(order: order));
  expect(tester.getTopLeft(find.text('Total')).dy, 216);
});
```

**Exceptions:** Check a size or a position when the layout is the promise: a design system widget with a fixed size, a breakpoint, or a button that must stay large enough to tap.

<a id="test-service-recorded"></a>
### PREFER testing a service on recorded responses, or not at all.

Status: adopted · Checked by: `review`

From facts 1 and 4. A thin service has little to get wrong, and a fake server you made up only agrees with you. What can go wrong is that the real server sends something else. So save a real response, take out any personal data and tokens, and check that the service and the mapper can read it. Write where and when it was recorded, in the file or in the test that reads it, so that a reader can tell a recording from a sample someone typed. If you cannot get a real one, skip the test.

**Trade-off:** A recording is true on the day you made it. Record it again when the API changes. [Flutter's guide](https://docs.flutter.dev/app-architecture/recommendations) asks for unit tests of every service. This guide does not, because its services hold no logic.

<a id="test-few-journeys"></a>
### PREFER a handful of end-to-end tests, for journeys the business cannot lose.

Status: adopted · Checked by: `review`

From fact 7. Only a test of the whole app shows that the parts fit together. It is also the slowest, and it breaks for reasons that are not yours, such as a network or a device. Keep it for the few paths that stop the business when they break.

**Good**

```text
Sign in. Place an order and pay. Request a return.
```

**Bad**

```text
One end-to-end test for each screen and each error message.
```

<a id="test-coverage"></a>
### DON'T make a coverage number the goal.

Status: adopted · Checked by: `review`

From facts 1 and 2. Coverage says which lines ran, not whether a test would notice if they were wrong. Set a number to reach and people will reach it, with tests that cannot fail. [Martin Fowler](https://martinfowler.com/bliki/TestCoverage.html) makes the same case. Read the report to find rules that no test touches, then decide.

**Good**

```text
The report shows no test for OrdersRepositoryImpl. It holds a rule, so test it.
```

**Bad**

```text
CI fails below 80%.
```

<a id="test-sources"></a>
## Where these come from

The rules are this guide's own choices. These are the works behind them.

| Source | What it backs |
|---|---|
| Edsger Dijkstra, [The Humble Programmer](https://www.cs.utexas.edu/~EWD/transcriptions/EWD03xx/EWD340.html), 1972 | Fact 2 |
| Michael Feathers, [Working Effectively with Legacy Code](https://www.informit.com/store/working-effectively-with-legacy-code-9780131177055), 2004 | Fact 4. A place where a test can swap the behaviour without editing the code there is a [seam](https://www.informit.com/articles/article.aspx?p=359417). See [test-seams](#test-seams). |
| *Software Engineering at Google*, chapter [11](https://abseil.io/resources/swe-book/html/ch11.html) | Facts 3, 6 and 7, [test-cheapest](#test-cheapest) and [test-coverage](#test-coverage). It suggests about 80% unit tests, 15% integration and 5% end to end. |
| The same book, chapter [12](https://abseil.io/resources/swe-book/html/ch12.html) | Fact 5. Test through the public API, and test behaviour, not methods. |
| The same book, chapter [13](https://abseil.io/resources/swe-book/html/ch13.html) | [test-fakes](#test-fakes). The real thing first, then a fake, and checking calls last. |
| Vladimir Khorikov, [Unit Testing Principles, Practices, and Patterns](https://www.manning.com/books/unit-testing), 2020 | Fact 5. Test what can be seen from outside. It [keeps mocks](https://enterprisecraftsmanship.com/posts/when-to-mock/) for outside systems that other apps can see too, such as a mail server. |
| Martin Fowler, [Mocks Aren't Stubs](https://martinfowler.com/articles/mocksArentStubs.html), 2007 | [test-fakes](#test-fakes). Checking how things ended up, against checking which calls ran. |
| Gerard Meszaros, [xUnit Test Patterns](https://www.informit.com/store/xunit-test-patterns-refactoring-test-code-9780131495050), 2007 | The words "fake" and "mock", as Fowler explains them. |
| Kent Beck, [Test-Driven Development: By Example](https://www.informit.com/store/test-driven-development-by-example-9780321146533), 2002, and [Canon TDD](https://newsletter.kentbeck.com/p/canon-tdd), 2023 | [test-fail-first](#test-fail-first) |

**Who disagrees about mocks.** Steve Freeman and Nat Pryce make the case for them in [Growing Object-Oriented Software, Guided by Tests](https://www.informit.com/store/growing-object-oriented-software-guided-by-tests-9780321503626). In their style, often called the London school, you start from the outside and mock the parts you have not written yet. Writing the mock shows you what each part should offer. A failing test also points at one class. That helps most when the shape of the code is still open. Here the layers have settled it: you know that a notifier calls a repository before you write either. So a mock would teach little, and would tie the test to the calls.

**Where the evidence is mixed.** Fact 3 is widely held, and Google's book says it too. But [a study of 171 projects](https://arxiv.org/abs/1609.04886) found no steady rise in the cost of a fix from one phase to the next. It looked mostly at work before delivery, and all the teams used one process. So this page says that a bug costs more once users have it, and gives no number.
