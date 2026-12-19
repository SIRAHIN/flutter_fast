# Errors

Who finds out that something failed, and what they can do about it.

<a id="err-return-result"></a>
### DO return a `Result` from every repository call that can fail.

Status: adopted · Checked by: `review`

A method that throws does not say so in its type. The caller learns of it from the docs, or from a crash. `Result` puts the failure in the signature, so the compiler asks every caller what they will do. Flutter's own guide [gives the same reason](https://docs.flutter.dev/app-architecture/design-patterns/result).

**Good**

```dart
abstract interface class AuthenticationRepository {
  Future<Result<Unit, BusinessFailure>> logout();
}

switch (await repository.logout()) {
  case Success():
    showSignedOut();
  case Error(:final error):
    showFailure(error);
}
```

**Bad**

```dart
abstract interface class AuthenticationRepository {
  /// Throws [NetworkException] when offline.
  Future<void> logout();
}
```

**Exceptions:** A call that cannot fail returns its plain value. `List<Locale> get supportedLocales` needs no `Result`.

**Trade-off:** Wrap every call and people learn to skip the error case. Use `Result` where there is a device, a file, a permission or a server behind the call. Return the plain value elsewhere.

<a id="err-named-refusal"></a>
### DO give each expected refusal a case of its own.

Status: adopted · Checked by: `review`

"That name is taken" is a normal answer, not an accident. Give it a name and the screen can show the right words under the right field. The compiler also points at every screen that has not handled it.

**Good**

```dart
sealed class RenameAddressFailure {}
final class NameTaken extends RenameAddressFailure {}
final class NotSaved extends RenameAddressFailure {}

Future<Result<Unit, RenameAddressFailure>> renameAddress(
  AddressModel address,
  String name,
) async {
  if (_isTaken(address, name)) return Result.error(NameTaken());
  ...
}
```

**Bad**

```dart
Future<void> renameAddress(AddressModel address, String name) async {
  if (_isTaken(address, name)) throw const AddressNameTakenException();
  ...
}
```

<a id="err-one-guard"></a>
### DO keep `try`/`catch` in one guard.

Status: adopted · Checked by: `review`

Each hand-written `catch` is one more place to forget the log, or to swallow a bug. With one guard, every repository sorts failures the same way, and a fix reaches all of them.

**Good**

```dart
@override
Future<Result<Unit, BusinessFailure>> logout() {
  return asyncGuard(() async {
    await remote.logout();
    await tokens.clear();
    return unit;
  });
}
```

**Bad**

```dart
@override
Future<bool> logout() async {
  try {
    await remote.logout();
    return true;
  } catch (_) {
    return false;
  }
}
```

**Exceptions:** When one known failure is a good answer, such as a 404 that means "nothing set yet", pass `recover` to the guard.

**See it in flutter_template:** [`asyncGuard` and `syncGuard`](https://github.com/momshaddinury/flutter_template/blob/81c818860cd3744fd1d81de941c3e87e855b9d10/lib/src/data/base/repository.dart)

<a id="err-bugs-are-not-failures"></a>
### DON'T turn a bug into an error message.

Status: proposed · Checked by: `review`

An `Exception` is the world going wrong, and the user can try again. A Dart `Error` is your code going wrong, and trying again will not help. Report it, and throw it again in debug, so you see it before your users do.

**Good**

```dart
} on Exception catch (e, stackTrace) {
  return _recoverable<T>(e, stackTrace, recover);
} catch (e, stackTrace) {
  return _bug<T>(e, stackTrace); // reports, then rethrows in debug
}
```

**Bad**

```dart
} catch (e) {
  return Result.error(BusinessFailure.unexpected());
}
```

<a id="err-failure-per-layer"></a>
### PREFER a failure type for each layer.

Status: proposed · Checked by: `review`

A widget cannot act on "HTTP 409". It can act on "someone else changed this". `InfraFailure` stays in data and speaks of HTTP and parsing. `BusinessFailure` crosses into the notifier and speaks of the business.

**Good**

```dart
final infra = e.toInfraFailure(stackTrace);
return Error(infra.toBusinessFailure());
```

**Bad**

```dart
// In a widget
if (error is DioException && error.response?.statusCode == 409) ...
```

**Trade-off:** Two types and a conversion are worth it when a server can fail in many ways. An app with no server can start with `BusinessFailure` alone.

**See it in flutter_template:** [`toBusinessFailure`](https://github.com/momshaddinury/flutter_template/blob/81c818860cd3744fd1d81de941c3e87e855b9d10/lib/src/data/failures/infra_failure_mapper.dart)

<a id="err-throw-in-fetch-provider"></a>
### PREFER throwing the failure inside a provider that only fetches.

Status: proposed · Checked by: `review`

Riverpod makes an `AsyncError` only when the provider throws. Without this step the page gets an `AsyncData` with a failure inside it, and has to check twice. This is the one place where turning a `Result` back into a throw is right.

**Good**

```dart
@riverpod
Future<ProfileModel> profile(Ref ref) async {
  final result = await ref.watch(profileRepositoryProvider).profile();

  return switch (result) {
    Success(:final data) => data,
    Error(:final error) => throw error,
  };
}
```

**Bad**

```dart
@riverpod
Future<Result<ProfileModel, BusinessFailure>> profile(Ref ref) {
  return ref.watch(profileRepositoryProvider).profile();
}
```
