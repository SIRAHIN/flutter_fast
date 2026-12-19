# Tell, do not ask

Tell an object what you want done. Do not fetch its data and decide for it.

_Builds on [Information hiding](information-hiding.md) and [Cohesion and coupling](cohesion-and-coupling.md)._

<a id="tell-idea"></a>
## The idea

Code that reads an object's fields, decides, and then writes back has taken the object's job. The next caller will have to make the same decision, and may make it differently. Give the object the request, and let it apply its own rule.

It is a cousin of the [Law of Demeter](law-of-demeter.md). Demeter limits how far you reach. This one asks why you were reaching.

<a id="tell-origin"></a>
## Where it comes from

Andy Hunt wrote it up in [a 1998 column](https://toolshed.com/articles/1998-07-01-TellDontAsk.html), starting from a line in Alec Sharp's *Smalltalk by Example*. He and Dave Thomas made it widely known.

<a id="tell-picture"></a>
## A way to picture it

> You tell the waiter you would like the soup. You do not walk into the kitchen, count the bowls, and then decide if there is soup.

<a id="tell-stack"></a>
## In your Flutter stack

- **Model:** `cart.add(item)` returns the new cart, or a refusal. The limit lives inside.
- **Repository:** tells the model, then tells the service to save. It decides only what no single model can.
- **Notifier:** tells the repository, then puts the answer in `state`. It does not check the rule first.
- **Widget:** calls one notifier method. It may read `cart.isFull` to grey out a button, because showing a thing is not deciding it.

**Good**

```dart
// Model
CartUpdate add(CartItem item) {
  if (items.length >= maxItems) return const CartFull();
  return CartChanged(CartModel(items: [...items, item]));
}

// Caller
final update = cart.add(item);
```

**Bad**

```dart
// Each caller asks, then decides.
if (cart.items.length < CartModel.maxItems) {
  cart.items.add(item);
}
```

<a id="tell-rules"></a>
## Do and don't

- [PREFER telling the object that owns the data, and letting it decide.](#tell-the-owner)
- [DO put business rules on the model or in the repository, not in a widget.](architecture.md#arch-rules-on-model)
- [DO give each expected refusal a case of its own.](errors.md#err-named-refusal)
- [DON'T guard against a value that cannot occur.](data.md#data-no-impossible-guards)

<a id="tell-limit"></a>
## Where it stops

Martin Fowler [does not use it](https://martinfowler.com/bliki/TellDontAsk.html) as a rule, since it can push people to remove every getter. A screen has to ask in order to show things. And the models here do not change in place, so to tell one means it hands back a new one.

<a id="tell-the-owner"></a>
### PREFER telling the object that owns the data, and letting it decide.

Status: proposed · Checked by: `review`

When you write `if` on another object's fields and then act on that same object, move both into it. The test is who else would need the same `if`. Where the choice needs a service or a second model, the repository makes it.

**Good**

```dart
final update = cart.add(item);

return switch (update) {
  CartFull() => const Error(CartLimitReached()),
  CartChanged(:final cart) => _repository.save(cart),
};
```

**Bad**

```dart
if (cart.items.length >= 20) return;
cart.items.add(item);
```

**Exceptions:** Reading a value to show it, or to enable a button, is fine. The owner still checks when the call comes.
