# Dependency inversion

The rule says what it needs, and the detail does the fitting in.

_Builds on [Separation of concerns](separation-of-concerns.md) and [Information hiding](information-hiding.md)._

<a id="dependency-inversion-idea"></a>
## The idea

In plain layered code the rule calls the database, so the rule depends on it. Turn that round. Let the rule own an interface that says what it needs, and let the database code implement it. Both now depend on the interface, and the interface belongs to the rule.

Who owns the interface is the whole point. In this guide the contract sits beside its implementation in the feature's data folder, so the inversion is small. The contract is still written in the app's words, with models and business failures, so the notifier and the tests depend on it and only `core/di` names the implementation. A domain layer that owns the contract is left out on purpose: see [why this guide has no use case layer](yagni.md#yagni-no-use-cases).

<a id="dependency-inversion-origin"></a>
## Where it comes from

Robert Martin, [C++ Report, 1996](https://cs.utexas.edu/~downing/papers/DIP-1996.pdf). He called it inversion because it reverses the usual order, where the high level leans on the low.

<a id="dependency-inversion-picture"></a>
## A way to picture it

> A school writes a list of what its caterer must do. Any caterer who meets the list can have the job. The school does not rewrite the list each time it hires one.

<a id="dependency-inversion-stack"></a>
## In your Flutter stack

- **Contract:** `OrdersRepository`, an `abstract interface class` written with models and business failures.
- **Data:** `OrdersRepositoryImpl` implements it, in the same folder.
- **`core/di`:** the one place that names the implementation, and joins it in a provider.
- **Presentation:** depends on the contract, and never learns which implementation runs.

**Good**

```text
notifier  ->  OrdersRepository  <-  OrdersRepositoryImpl

// features/orders/data/repositories/orders_repository.dart
abstract interface class OrdersRepository { ... }

// features/orders/data/repositories/orders_repository_impl.dart
import 'orders_repository.dart';
```

**Bad**

```text
notifier  ->  OrdersRepositoryImpl

// features/orders/presentation/orders/riverpod/orders_provider.dart
import '../../../data/repositories/orders_repository_impl.dart';
```

<a id="dependency-inversion-rules"></a>
## Do and don't

- [DO write a repository contract as an `abstract interface class` with no code.](composition.md#comp-plain-contract)
- [DO split by feature first, and by layer inside each feature.](architecture.md#arch-layers)
- [DON'T import another feature's presentation code.](architecture.md#arch-no-cross-feature)

<a id="dependency-inversion-limit"></a>
## Where it stops

Injecting a dependency is not the same thing. Riverpod hands a class its parts, and that is dependency injection. Inversion is about which layer owns the interface. You can have one without the other.
