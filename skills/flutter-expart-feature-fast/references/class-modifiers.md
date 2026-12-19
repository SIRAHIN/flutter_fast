# Class modifiers

Say who may extend, implement or add to a class, and let the compiler hold them to it.

_Builds on [Information hiding](information-hiding.md)._

<a id="modifiers-idea"></a>
## The idea

A class is open to everyone until you say otherwise. Each subclass or fake somebody writes is one more thing you can break. Close the class by default, and open it only in the way you mean.

The strongest form is `sealed`. It lists every case in one file, so a `switch` can be checked for a missing one.

<a id="modifiers-origin"></a>
## Where it comes from

This one is a language feature, not a theory. [Dart 3](https://dart.dev/language/class-modifiers) added it in 2023. The idea beneath it is older: a closed set of cases, checked by the compiler, has long been normal in languages such as ML and Haskell.

<a id="modifiers-picture"></a>
## A way to picture it

> A form with tick boxes can be checked: one box is marked, or none. A blank line can hold anything, so someone has to read each one.

<a id="modifiers-stack"></a>
## In your Flutter stack

- **`sealed`:** `Result`, the outcome of a payment, the state of a session.
- **`final`:** models and repository implementations.
- **`abstract interface`:** repository and service contracts.
- **`abstract base`:** the one parent that holds the guards.
- [The modifier table](composition.md#comp-modifier-table) has the full list.

**Good**

```dart
sealed class Result<T, E> {}

final message = switch (result) {
  Success(:final data) => 'Saved ${data.name}',
  Error(:final error) => error.message,
}; // add a third case and this stops compiling
```

**Bad**

```dart
class Result<T, E> {}

String message(Result result) {
  if (result is Success) return 'Saved';
  return 'Failed'; // a new case lands here in silence
}
```

<a id="modifiers-rules"></a>
## Do and don't

- [DO say how a class may be used, with a class modifier.](composition.md#comp-class-modifiers)
- [DO model separate outcomes with a sealed type or an enum.](data.md#data-sealed-outcomes)
- [DO write a repository contract as an `abstract interface class` with no code.](composition.md#comp-plain-contract)

<a id="modifiers-limit"></a>
## Where it stops

Do not seal a family that other files must add to, such as menu entries. And a `final` class cannot be faked in a test, so fake the repository beneath it.
