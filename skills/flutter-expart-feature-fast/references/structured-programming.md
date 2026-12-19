# Structured programming

You should be able to understand a piece of code by reading it, top to bottom, where it stands.

_Builds on [Separation of concerns](separation-of-concerns.md)._

<a id="structure-idea"></a>
## The idea

Code on the page stands still, and code that runs does not. We are good at the first and poor at the second. So write code whose running order follows its order on the page. Then you can check one part without keeping the rest in your head. This is called local reasoning.

<a id="structure-origin"></a>
## Where it comes from

Edsger Dijkstra, in a [1968 letter](https://www.cs.utexas.edu/~EWD/transcriptions/EWD02xx/EWD215.html) against the `goto` statement. Few languages have `goto` now, but a deep callback, a hidden field or an exception thrown for a normal event can send the reader hunting in the same way.

<a id="structure-picture"></a>
## A way to picture it

> A stage manager reads the evening's plan from the top. If line 4 says "do line 9, unless somebody did line 2 yesterday", no one can check the plan from the page.

<a id="structure-stack"></a>
## In your Flutter stack

- **Notifier:** start the work, set the state, stop. A listener in the widget reacts. The reader never follows a chain of callbacks.
- **Repository:** deal with the odd cases first, then write the main path with no nesting. Return a `Result`, so a refusal is a value on the page and not a jump to a `catch` somewhere else.
- **Agents:** an agent sees only the files it opened. Code that can be read on its own is code it can change safely.

**Good**

```dart
Future<Result<void, BusinessFailure>> cancel(OrderModel order) async {
  if (!order.canCancel) return const Error(OrderAlreadySent());

  return _remote.cancel(order.id);
}
```

**Bad**

```dart
Future<void> cancel(OrderModel order, {Function? onDone, Function? onError}) async {
  if (order.canCancel) {
    try {
      await _remote.cancel(order.id);
      onDone?.call();
    } catch (e) {
      onError?.call(e);
    }
  } else {
    throw OrderAlreadySent();
  }
}
```

<a id="structure-rules"></a>
## Do and don't

- [DO deal with the odd cases first, and return.](#read-odd-cases-first)
- [DO start work in the tap handler and react in a listener.](state.md#state-start-then-listen)
- [DO return a `Result` from every repository call that can fail.](errors.md#err-return-result)
- [DON'T make a call depend on an earlier call that the reader cannot see.](#read-no-hidden-order)
- [DON'T write data in a provider's `build`.](state.md#state-no-write-in-build)
- [DON'T use `part` for code you write.](style.md#style-part-generated-only)

<a id="structure-limit"></a>
## Where it stops

Splitting a method into ten tiny ones can make it harder to read, because the reader now jumps between them. Split where a part has a good name of its own.

<a id="read-odd-cases-first"></a>
### DO deal with the odd cases first, and return.

Status: proposed · Checked by: `review`

Each guard at the top is a thing the reader can forget about afterwards. What is left is the main path, at one level.

**Good**

```dart
if (orders.isEmpty) return const SizedBox.shrink();

return OrderList(orders: orders);
```

**Bad**

```dart
if (orders.isNotEmpty) {
  return OrderList(orders: orders);
} else {
  return const SizedBox.shrink();
}
```

<a id="read-no-hidden-order"></a>
### DON'T make a call depend on an earlier call that the reader cannot see.

Status: proposed · Checked by: `review`

If `updateStatus` works only after someone has called `getDetails`, nothing on the page says so. Call them in another order, or open two orders, and the update goes to the wrong one. Pass the value in.

**Good**

```dart
repository.updateOrderStatus(orderId: order.id, status: status);
```

**Bad**

```dart
// Uses the order that was last opened, whichever that was.
repository.updateOrderStatus(status: status);
```

**Exceptions:** A session or a login is shared state by nature. Give it a clear owner and a name, and let everything read it from there.
