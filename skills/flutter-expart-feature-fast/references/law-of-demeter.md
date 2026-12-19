# Law of Demeter

Ask the thing you hold. Do not reach through it to the things it holds.

_Builds on [Cohesion and coupling](cohesion-and-coupling.md)._

<a id="demeter-idea"></a>
## The idea

A method should use its own fields, its parameters, and what it creates. It should not walk from one object to the next to the next. Each step in `order.customer.address.city` ties you to one more shape, and any of them can change or be null.

<a id="demeter-origin"></a>
## Where it comes from

Ian Holland proposed it [at Northeastern University in late 1987](https://www2.ccs.neu.edu/research/demeter/demeter-method/LawOfDemeter/general-formulation.html). The name comes from the project he worked on, called Demeter.

<a id="demeter-picture"></a>
## A way to picture it

> You ask the shop what a thing costs. You do not ask for the key to the office so that you can read the ledger yourself.

<a id="demeter-stack"></a>
## In your Flutter stack

- **Screen:** read flat values from the notifier's state, such as `state.customerCity`.
- **Notifier:** does the walking once, in `build`, and turns nested models into what the screen shows.
- **Model:** gives a getter for a question that is asked often, such as `order.canCancel`.
- **Widget tree:** do not climb it to find someone else's controller. Pass the controller in.

**Good**

```dart
class OrderView {
  const OrderView({required this.number, required this.customerCity});

  final String number;
  final String? customerCity;
}

Text(order.customerCity ?? '')
```

**Bad**

```dart
Text(state.value?.order.customer?.address?.city ?? '')
```

<a id="demeter-rules"></a>
## Do and don't

- [PREFER giving a screen flat values, not nested models.](#state-flat-for-screen)
- [DO put business rules on the model or in the repository, not in a widget.](architecture.md#arch-rules-on-model)
- [DON'T import another feature's presentation code.](architecture.md#arch-no-cross-feature)

<a id="demeter-limit"></a>
## Where it stops

Counting dots is not the test. `list.where(...).map(...).toList()` has many and is fine, because each step returns the same kind of thing. Nor should you write a getter for every nested field. Flatten what the screen shows.

<a id="state-flat-for-screen"></a>
### PREFER giving a screen flat values, not nested models.

Status: proposed · Checked by: `review`

The screen then depends on one shape, made for it. When the server moves the city somewhere else, the notifier changes and the screen does not. Work the values out from the model in `build`, and do not store a second copy, or the two will drift apart ([data-one-owner](data.md#data-one-owner)).

**Good**

```dart
@riverpod
Future<OrderView> orderView(Ref ref, String id) async {
  final order = await ref.watch(orderProvider(id).future);
  return OrderView(
    number: order.number,
    customerCity: order.customer?.address?.city,
  );
}
```

**Bad**

```dart
// Four widgets, each digging for itself.
Text(order.customer!.address!.city)
```

**Exceptions:** If the screen shows most of a flat model, use the model. A copy with the same fields earns nothing.
