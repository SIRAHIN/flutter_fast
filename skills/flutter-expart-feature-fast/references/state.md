# State and wiring

How Riverpod holds state, builds objects, and lets them go.

<a id="state-generated-providers"></a>
### DO write every provider with `@riverpod`.

Status: adopted · Checked by: `review`

The generator picks the provider kind and makes auto-dispose the default. One way to write a provider also means one way to read it. Use the same providers for wiring; a second service locator would be a second owner of the same objects.

**Good**

```dart
@Riverpod(keepAlive: true)
AuthRepository authRepository(Ref ref) {
  return AuthRepositoryImpl(remote: ref.watch(authServiceProvider));
}
```

**Bad**

```dart
final authRepositoryProvider = Provider((ref) => AuthRepositoryImpl(getIt()));
```

<a id="state-async-value"></a>
### DO let `AsyncValue` carry loading, data and error.

Status: adopted · Checked by: `review`

With three separate fields a screen can be loading and failed at once. `AsyncValue` can be only one at a time, and every screen reads it the same way.

**Good**

```dart
@riverpod
class Login extends _$Login {
  @override
  AsyncValue<void> build() => const AsyncValue.data(null);
}
```

**Bad**

```dart
class LoginState {
  final bool isLoading;
  final String? error;
  final User? user;
}
```

<a id="state-class-for-variations"></a>
### DO put a state class inside `AsyncValue` when a screen has several outcomes.

Status: adopted · Checked by: `review`

A plain read has one good result, so `AsyncValue` of a model says it all. Some screens can end in several ways, or load in stages, or be refused in ways the page must draw. Give those a sealed class with one case for each, and the `switch` in the widget will not compile until it draws them all. The class holds only the variations. `AsyncValue` already has loading and error, so the class never has a case or a field for either.

**Good**

```dart
/// Loading and failure stay in AsyncValue.
sealed class CheckoutOutcome { const CheckoutOutcome(); }

final class OrderPlaced extends CheckoutOutcome { ... }
final class AddressNeeded extends CheckoutOutcome { ... }
final class ItemSoldOut extends CheckoutOutcome { ... }

// null means the user has not placed the order yet
@override
AsyncValue<CheckoutOutcome?> build() => const AsyncValue.data(null);
```

**Bad**

```dart
@freezed
class LogoutState with _$LogoutState {
  const factory LogoutState.initial() = LogoutStateInitial;
  const factory LogoutState.loading() = LogoutStateLoading;
  const factory LogoutState.success() = LogoutStateSuccess;
  const factory LogoutState.error(String message) = LogoutStateError;
}
```

**Exceptions:** If no case carries data, use an enum. If the state never waits for anything, such as which tool is picked, return the state class without `AsyncValue`.

**Trade-off:** Keep a failed request apart from a refusal. If the request failed, throw a `BusinessFailure`, and the page switches on its type in the error branch. Add a case to the state class only for a result the page draws as normal content, such as a sold-out item. Otherwise one failure can arrive by two roads.

<a id="state-lifetime-follows-owner"></a>
### DO keep a provider alive for as long as something holds its object.

Status: proposed · Checked by: `flutter_fast/invalid_di_lifetime`

Repositories stay alive because they own caches and streams. They hold their services, so the services must stay alive too. If a repository reads an auto-dispose service once, Riverpod drops its own copy while the repository still uses it. The next repository gets a second object.

**Good**

```dart
@Riverpod(keepAlive: true)
FileService fileService(Ref ref) => FileService();

@Riverpod(keepAlive: true)
ReceiptsRepository receiptsRepository(Ref ref) {
  return ReceiptsRepositoryImpl(files: ref.watch(fileServiceProvider));
}
```

**Bad**

```dart
@riverpod
FileService fileService(Ref ref) => FileService();

@Riverpod(keepAlive: true)
ReceiptsRepository receiptsRepository(Ref ref) {
  return ReceiptsRepositoryImpl(files: ref.read(fileServiceProvider));
}
```

**See it in flutter_template:** [the service providers](https://github.com/momshaddinury/flutter_template/blob/81c818860cd3744fd1d81de941c3e87e855b9d10/lib/src/core/di/parts/services.dart)

<a id="state-watch-to-wire"></a>
### DO use `ref.watch` when one provider builds on another.

Status: proposed · Checked by: `review`

`ref.watch` records the link. When a test overrides the repository, or logout resets it, everything built on it is built again. `ref.read` takes a copy and forgets where it came from.

**Good**

```dart
return AuthRepositoryImpl(remote: ref.watch(authServiceProvider));
```

**Bad**

```dart
return AuthRepositoryImpl(remote: ref.read(authServiceProvider));
```

**Exceptions:** In a callback, such as a tap handler or an interceptor, use `ref.read`.

<a id="state-start-then-listen"></a>
### DO start work in the tap handler and react in a listener.

Status: adopted · Checked by: `review`

A build can run many times, so a toast or a route change in `build` can happen twice, or at the wrong moment. A listener runs once for each change of state.

**Good**

```dart
// initState
ref.listenManual(loginProvider, (_, next) {
  if (next case AsyncError(:final error)) showError(error);
});

// Tap handler
void _onLogin() => ref.read(loginProvider.notifier).login(email, password);
```

**Bad**

```dart
@override
Widget build(BuildContext context) {
  final state = ref.watch(loginProvider);
  if (state.hasError) showError(state.error!);
  ...
}
```

**See it in flutter_template:** [the login page](https://github.com/momshaddinury/flutter_template/blob/81c818860cd3744fd1d81de941c3e87e855b9d10/lib/src/presentation/features/authentication/login/view/login_page.dart)

<a id="state-local-in-widget"></a>
### DO keep form values, controllers and drags in the widget.

Status: adopted · Checked by: `review`

State belongs to the smallest thing that needs it. A half-typed name matters to one field, and should vanish with it. In a provider it outlives the screen, and someone has to clear it.

**Good**

```dart
class _NameFormState extends State<NameForm> {
  final _name = TextEditingController();

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }
}
```

**Bad**

```dart
@riverpod
TextEditingController nameController(Ref ref) => TextEditingController();
```

<a id="state-no-write-in-build"></a>
### DON'T write data in a provider's `build`.

Status: proposed · Checked by: `review`

Riverpod decides when `build` runs. It may run again after an override, a refresh or a retry, and a write there runs again with it.

**Good**

```dart
Future<void> markSeen() async {
  await ref.read(onboardingRepositoryProvider).markCompleted();
}
```

**Bad**

```dart
@override
Future<bool> build() async {
  await ref.watch(onboardingRepositoryProvider).markCompleted();
  return true;
}
```

<a id="state-watch-unused"></a>
### DON'T watch a provider whose state you do not use.

Status: proposed · Checked by: `review`

Each watch makes the widget build again on every change. If nothing on screen uses the value, the work is wasted, and the reader looks for a use that is not there.

**Good**

```dart
ref.read(ordersProvider.notifier).refresh();
```

**Bad**

```dart
ref.watch(ordersProvider); // value never used
```

<a id="state-check-mounted"></a>
### DO check `ref.mounted` after each `await` in a notifier.

Status: proposed · Checked by: `review`

The user can leave the page while the request runs. The notifier is then gone, and Riverpod 3 throws if you touch `state`.

**Good**

```dart
final result = await ref.read(authRepositoryProvider).login(...);
if (!ref.mounted) return;
state = ...;
```

**Bad**

```dart
final result = await ref.read(authRepositoryProvider).login(...);
state = ...; // throws if the page has closed
```

**See it in flutter_template:** [the login notifier](https://github.com/momshaddinury/flutter_template/blob/81c818860cd3744fd1d81de941c3e87e855b9d10/lib/src/presentation/features/authentication/login/riverpod/login_provider.dart)
