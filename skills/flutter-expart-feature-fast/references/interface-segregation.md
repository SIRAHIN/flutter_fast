# Interface segregation

Nobody should have to depend on methods they do not use.

_Builds on [Cohesion and coupling](cohesion-and-coupling.md)._

<a id="interface-segregation-idea"></a>
## The idea

When a wide interface changes for one caller, every other caller is touched too. So give each caller a view of only what it needs.

In this stack a notifier calls only the repository methods it needs, so it already sees a narrow view. So the width of a repository hurts less than the textbook says, and the test for splitting one is different: do its methods share the same data?

<a id="interface-segregation-origin"></a>
## Where it comes from

Robert Martin, from [consulting work at Xerox](https://en.wikipedia.org/wiki/Interface_segregation_principle). One large `Job` class served every task of a printer, so a change for stapling reached the code for printing.

<a id="interface-segregation-picture"></a>
## A way to picture it

> A hotel guest signs one page to use the pool. Nobody hands the guest the whole staff handbook to sign.

<a id="interface-segregation-stack"></a>
## In your Flutter stack

- **Repository:** split by data, not by the number of methods.
- **Notifier:** calls only the methods it needs. This is your narrow view.
- **Service:** if one implementation cannot honour a method, the interface is too wide.
- **Widget:** pass `name` and `onTap`, not the whole model, when that is all it shows.

**Good**

```dart
// Split: these share no data.
ProductRepository
NotificationPermissionRepository

// Keep whole: many methods, one saved record.
SessionRepository
```

**Bad**

```dart
// An interface for each caller. The notifier's own calls did this already.
abstract interface class CartReader { ... }
abstract interface class CartWriter { ... }
abstract interface class CartClearer { ... }
```

<a id="interface-segregation-rules"></a>
## Do and don't

- [DO split a repository by the data it owns, not by its size.](composition.md#comp-split-by-data)
- [DON'T override a method to throw "not supported".](composition.md#comp-no-unsupported)

<a id="interface-segregation-limit"></a>
## Where it stops

Do not split to reach a number. A repository with many methods over one record is fine. Two repositories that share a record are worse, because the record then has two owners.
