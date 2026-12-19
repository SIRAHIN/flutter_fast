# Separation of concerns

Think about one thing at a time, and give each thing its own home.

_One of the three base principles. Most of the others [build on them](principles.md)._

<a id="separation-idea"></a>
## The idea

A program has many sides: how it looks, what the rules are, where data is kept. You cannot think well about all of them at once. So look at one side with the others out of sight. Code that mixes them takes that choice away, because you must read all of it to change any of it.

The test is simple. If you change how something looks, you should not have to touch how it is saved.

<a id="separation-origin"></a>
## Where it comes from

Edsger Dijkstra, in [On the role of scientific thought](https://www.cs.utexas.edu/~EWD/transcriptions/EWD04xx/EWD447.html), a short essay from 1974. He was writing about how to think. Programmers then took it as a way to lay out code.

<a id="separation-picture"></a>
## A way to picture it

> At a restaurant the cook, the waiter and the cashier each have one job. The menu can get a new cover, and the cook never hears about it.

<a id="separation-stack"></a>
## In your Flutter stack

- **Presentation:** how it looks and what the user did.
- **Notifier:** what the screen is doing now: loading, selected, failed.
- **Data:** what the business allows, and where things come from and how they are spelt there. It would be the same with no screen at all.
- **Agents:** a task that stays inside one concern needs fewer files open, so there is less to get wrong.

**Good**

```dart
// Each line lives in its own layer.
Text(order.total.formatted(context))             // looks
ref.read(ordersProvider.notifier).cancel(id)     // screen
if (!order.canCancel) return ...;                // rule
await remote.cancelOrder(id);                    // storage
```

**Bad**

```dart
onPressed: () async {
  if (order.status != 'pending') return;         // rule
  await dio.post('/orders/${order.id}/cancel');  // storage
  setState(() => color = Colors.grey);           // looks
}
```

<a id="separation-rules"></a>
## Do and don't

- [DO split by feature first, and by layer inside each feature.](architecture.md#arch-layers)
- [DO send every request along one path.](architecture.md#arch-one-path)
- [DO put business rules on the model or in the repository, not in a widget.](architecture.md#arch-rules-on-model)
- [PREFER design system widgets that know nothing of Riverpod.](ui.md#ui-plain-design-system)
- [DON'T import another feature's presentation code.](architecture.md#arch-no-cross-feature)

<a id="separation-limit"></a>
## Where it stops

Splitting is not free. Each new home is one more place to look. Split where the parts change for different reasons, and leave together what always changes together.
