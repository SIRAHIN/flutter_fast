# You are not going to need it

Build for the need you have. The one you imagine is usually wrong.

_Stands apart: it keeps the other principles from being used too much._

<a id="yagni-idea"></a>
## The idea

Code for a need that may come costs you four times. You build it, it delays what is wanted now, every reader carries it, and you repair it if you guessed wrong. When the need does come, you will know its shape, and you will build it better.

It pairs with [DRY](dry.md). DRY says when to join code that exists. This one says not to write code that nobody has asked for.

<a id="yagni-origin"></a>
## Where it comes from

Extreme Programming. Martin Fowler [traces the phrase](https://www.martinfowler.com/bliki/Yagni.html) to Kent Beck and Chet Hendrickson on one early project. Chet would list what the system would soon need, and Kent would answer that they were not going to need it.

<a id="yagni-picture"></a>
## A way to picture it

> You buy a van with nine seats because you might have a big family. For years you pay for the fuel and look for a wide parking space.

<a id="yagni-stack"></a>
## In your Flutter stack

- **Parameters:** add one when a caller needs to pass it. A default that no caller changes is a constant.
- **Interfaces and generics:** wait for the second case. One implementation behind a generic framework is a guess.
- **Config flags:** a flag doubles the states to test, and the off side is seldom run.
- **Layers:** a use case, an entity and a mapper are each a guess until a rule needs them. This guide leaves them out. See the next part.
- **Agents:** they like to add layers, options and fallbacks nobody asked for, because it looks thorough. Tell them not to, and cut it in review.

**Good**

```dart
class OrderCard extends StatelessWidget {
  const OrderCard({super.key, required this.order});

  final OrderModel order;
}
```

**Bad**

```dart
class OrderCard extends StatelessWidget {
  const OrderCard({
    super.key,
    required this.order,
    this.hasShadow = false,      // no caller sets it
    this.layoutStrategy,         // one strategy exists
  });
}
```

<a id="yagni-no-use-cases"></a>
## Why this guide has no use case layer

A use case that only forwards is code for a need that has not come, and so are an entity that copies a model and a mapper between them. In a small app each one is a class, a file and a provider that nobody needs. This guide leaves them out, so a feature is a model, a repository, a service and a screen.

The price is real. A job that needs two repositories runs in a notifier, and a rule that needs two models sits in a repository. When that happens in many places, or when the server's shape and the app's differ so much that screens suffer, add the layer then. By that time you know its shape: see [arch-unneeded-options](architecture.md#arch-unneeded-options).

<a id="yagni-rules"></a>
## Do and don't
- [DON'T build for a need nobody has yet.](#yagni-wait-for-need)
- [DO delete unused code in the same change that makes it unused.](style.md#style-delete-unused)
- [AVOID adding a layer, option or parameter that nobody needs yet.](architecture.md#arch-unneeded-options)

<a id="yagni-limit"></a>
## Where it stops

It is no excuse for a mess. Clear names, tests and small parts make later change cheap, so they are needed now. And some things are hard to add later, such as a database key or a public API. Think those through at the start.

<a id="yagni-wait-for-need"></a>
### DON'T build for a need nobody has yet.

Status: adopted · Checked by: `review`

Ask which caller needs it today. If the answer starts with "later we might", leave it out and write the idea in a ticket. An agent should name the caller in the PR for each new option, interface or flag.

**Good**

```dart
Future<void> share(ProductModel product);
```

**Bad**

```dart
Future<void> share(
  ProductModel product, {
  ShareTarget target = ShareTarget.system, // the only target
  bool retry = false,                      // nobody passes it
});
```

