# Cohesion and coupling

Keep together what changes together, and let the rest know little of each other.

_One of the three base principles. Most of the others [build on them](principles.md)._

<a id="cohesion-idea"></a>
## The idea

Cohesion asks how well the parts of one module belong together. Coupling asks how much one module must know about another. You want the first high and the second low. They tend to move together: pull unlike things out of a class, and the ties it had to others go with them.

<a id="cohesion-origin"></a>
## Where it comes from

Larry Constantine worked the two ideas out [in the 1960s](https://history.computer.org/pioneers/constantine.html). They became widely known through *Structured Design*, the 1974 paper he wrote with Wayne Stevens and Glenford Myers.

<a id="cohesion-picture"></a>
## A way to picture it

> A bakery keeps its oven, gloves and trays in one room. That is cohesion. If two bakeries share one set of trays, they must phone each other all day. That is coupling.

<a id="cohesion-stack"></a>
## In your Flutter stack

- **Feature folder:** a screen, its notifier and its widgets sit together, because they change together.
- **Between features:** nothing is shared directly. Two features meet in the repository of the one that owns the fact.
- **Repository:** one set of data for each. The product list and the upload of a review photo do not belong in one class.
- **Parameters:** pass `order.id` when the id is all that is needed. Pass the whole order and the method is tied to its shape.

**Good**

```dart
// Each class has one subject.
ProductRepository           // the list and the selected product
ReviewPhotoRepository       // uploads and fetches review photos
```

**Bad**

```dart
// checkout_page.dart is now tied to the cart screen.
import '../../cart/riverpod/cart_provider.dart';
```

<a id="cohesion-rules"></a>
## Do and don't

- [DO split by feature first, and by layer inside each feature.](architecture.md#arch-layers)
- [DO split a repository by the data it owns, not by its size.](composition.md#comp-split-by-data)
- [PREFER plain values over request objects when calling a repository.](architecture.md#arch-plain-values)
- [DON'T import another feature's presentation code.](architecture.md#arch-no-cross-feature)

<a id="cohesion-limit"></a>
## Where it stops

No coupling at all would mean no program. The aim is few ties, each of them in plain sight.
