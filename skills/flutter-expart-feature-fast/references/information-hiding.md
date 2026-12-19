# Information hiding

Put each decision that may change behind a door, and let one module hold the key.

_One of the three base principles. Most of the others [build on them](principles.md)._

<a id="hiding-idea"></a>
## The idea

Do not split a program by the steps it runs through. Split it by what may change. For each such decision, let one module know it and the others not. When it changes, one module changes.

<a id="hiding-origin"></a>
## Where it comes from

David Parnas, [On the Criteria To Be Used in Decomposing Systems into Modules](https://cse.sc.edu/~mgv/csce330f24/ParnasCriteria.pdf), 1972. He split the same small program in two ways and compared what each change would touch.

<a id="hiding-picture"></a>
## A way to picture it

> You tap a card to pay. The shop's reader says yes or no. It does not say which bank route it used, so the bank can change the route overnight and no shop has to know.

<a id="hiding-stack"></a>
## In your Flutter stack

- **Service:** the only place that knows which package you use.
- **Model:** the only place that knows how the server spells a field.
- **Repository:** the only place that knows if a value came from the network, the disk or memory.
- **Model and repository:** the only places that know the rule.

**Good**

```dart
// The app asks to keep a value. Only this service knows where.
abstract interface class TokenStore {
  Future<void> save(String token);
  Future<String?> read();
}
```

**Bad**

```dart
// The key and the package leak into a notifier.
final preferences = await SharedPreferences.getInstance();
await preferences.setString('access_token', token);
```

<a id="hiding-rules"></a>
## Do and don't

- [PREFER hiding a package behind a service of your own.](architecture.md#arch-wrap-packages)
- [DO clean server data once, in the model's factory.](data.md#data-clean-once)
- [PREFER a failure type for each layer.](errors.md#err-failure-per-layer)
- [DON'T import another feature's presentation code.](architecture.md#arch-no-cross-feature)

<a id="hiding-limit"></a>
## Where it stops

Hide what you expect to change. A door in front of something that never changes is only one more thing to open. See [arch-unneeded-options](architecture.md#arch-unneeded-options).
