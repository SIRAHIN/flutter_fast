# Liskov substitution

If code works with a type, it must work with anything that claims to be that type.

_Builds on [Information hiding](information-hiding.md)._

<a id="liskov-idea"></a>
## The idea

A type is a set of promises: what you may pass in, what comes back, what can go wrong. A subtype may promise more, but never less. It may not ask for more from its callers, and it may not surprise them.

In Dart this covers `implements` as well as `extends`. A class that implements a repository interface makes the same promises as one that extends a parent.

<a id="liskov-origin"></a>
## Where it comes from

Barbara Liskov, in her [1987 talk on data abstraction and hierarchy](https://john.cs.olemiss.edu/~hcc/csci555/notes/localcopy/Liskov_Data_Abstraction_and_Hierarchy_1987.pdf). She and Jeannette Wing [made it exact in 1994](https://www.cs.columbia.edu/~wing/publications/LiskovWing94.pdf).

<a id="liskov-picture"></a>
## A way to picture it

> A relief driver gets the same route sheet as the regular one. If the relief will not drive on Fridays, every Friday needs a special plan, and the sheet can no longer be trusted.

<a id="liskov-stack"></a>
## In your Flutter stack

- **Repository:** if the interface says `Result`, no implementation may throw for an expected failure.
- **Test fakes:** a fake that returns things the real class never would makes a test pass for the wrong reason.
- **Widgets:** a button that extends another and ignores `onPressed` is a trap.
- **Models:** if a child must turn off something the parent does, it is not a child. Use composition.

**Good**

```dart
final class OrdersRepositoryImpl extends Repository
    implements OrdersRepository {
  @override
  Future<Result<List<OrderModel>, BusinessFailure>> orders() {
    return asyncGuard(_fetchOrders); // a failure comes back as a value
  }
}
```

**Bad**

```dart
final class OrdersRepositoryImpl implements OrdersRepository {
  @override
  Future<Result<List<OrderModel>, BusinessFailure>> orders() async {
    throw Exception('No connection'); // the caller was promised a Result
  }
}
```

<a id="liskov-rules"></a>
## Do and don't

- [DO keep every promise of the type you extend or implement.](#sub-keep-promises)
- [DO keep a base class to one job that every child uses.](composition.md#comp-tiny-base)
- [DON'T override a method to throw "not supported".](composition.md#comp-no-unsupported)
- [DON'T extend a class to borrow a helper method.](composition.md#comp-no-helper-parent)

<a id="liskov-limit"></a>
## Where it stops

The compiler checks names and types, not promises. Those live in the doc comment, the `Result` type and the tests.

<a id="sub-keep-promises"></a>
### DO keep every promise of the type you extend or implement.

Status: proposed · Checked by: `review`

The caller has read only the interface. So anything that can happen must be in it: a failure, a null, an empty list. If an implementation needs to do something the interface does not allow, change the interface, and every caller will see it.

**Good**

```dart
/// Returns [PaymentDeclined] when the bank says no.
Future<Result<ReceiptModel, PaymentFailure>> pay(String orderId);
```

**Bad**

```dart
Future<ReceiptModel> pay(String orderId);

// and, far away in the implementation:
throw Exception('Payment declined');
```
