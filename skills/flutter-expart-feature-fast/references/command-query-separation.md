# Command-query separation

A method does something, or it answers something. Not both.

_Builds on [Separation of concerns](separation-of-concerns.md)._

<a id="command-query-idea"></a>
## The idea

A query gives an answer and changes nothing, so you can call it twice, or never, or in a log line. A command changes something, and its name says so. Mix the two and nobody can ask without acting.

<a id="command-query-origin"></a>
## Where it comes from

Bertrand Meyer, in *Object-Oriented Software Construction*, 1988, the same book that gave us open-closed. Martin Fowler has [a short summary](https://www.martinfowler.com/bliki/CommandQuerySeparation.html).

<a id="command-query-picture"></a>
## A way to picture it

> Reading the fuel gauge should not burn fuel. If it did, you would stop looking at it.

<a id="command-query-stack"></a>
## In your Flutter stack

- **Getters:** no writes, no network, no log-out. A reader expects a getter to be free.
- **`build`:** it is a query, and Flutter runs it as often as it likes. Put effects in a tap handler, a listener or `initState`.
- **Repository reads:** `getUser` returns the user. It does not sign anyone out or leave behind a field that another method needs.
- **Commands:** return `Result<void, BusinessFailure>`. The caller learns if it worked, and reads the new state from the provider.

**Good**

```dart
// Asks.
Future<Result<SessionState, BusinessFailure>> sessionState();

// Acts.
Future<Result<void, BusinessFailure>> clearSession();
```

**Bad**

```dart
// Reads like a question, and deletes the tokens.
Future<bool> hasSession() async {
  final token = await tokens.read();
  final user = cache.user;
  if (token != null && user == null) await tokens.clear();
  return token != null && user != null;
}
```

<a id="command-query-rules"></a>
## Do and don't

- [DO start work in the tap handler and react in a listener.](state.md#state-start-then-listen)
- [DON'T change something in a method whose name asks a question.](#cqs-no-hidden-write)
- [DON'T write data in a provider's `build`.](state.md#state-no-write-in-build)

<a id="command-query-limit"></a>
## Where it stops

Some commands must answer. A create call returns the new id, because only the server knows it. A cache may fill itself on a read, as long as the caller cannot tell. And a `Result` that says whether a command worked is a report, not a query.

<a id="cqs-no-hidden-write"></a>
### DON'T change something in a method whose name asks a question.

Status: proposed · Checked by: `review`

This covers getters, and methods that start with `get`, `is`, `has` or `can`. The caller thinks the call is safe, so they will put it in a loop, a log or a `build`. Name the act and let the caller choose it: the repository asks, decides, and then clears.

**Good**

```dart
final state = await _repository.sessionState();
if (state case Success(data: SessionState.expired)) {
  await _repository.clearSession();
}
```

**Bad**

```dart
// Throws unless somebody called loadProfile() first.
ProfileModel get profile => _profile!;
```

**Exceptions:** Keeping a copy to answer faster next time is fine if the result is the same with or without it.
