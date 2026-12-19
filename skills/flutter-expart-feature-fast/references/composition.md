# Inheritance, mixins and composition

How to share code without growing it. Take the first answer that fits, and stop there.

<a id="comp-decide"></a>
## Which one to use

Start at the top and take the first row that fits. Inheritance comes last on purpose. It ties classes together more tightly than anything else here, and it is the hardest to undo.

|  | What you need | Use | Example |
|---|---|---|---|
| 1 | A sum or a check that needs only its inputs | A method on the model that owns the data, or a small value class | `order.canCancel` |
| 2 | Another object to do some work | A constructor parameter | A repository that takes a service |
| 3 | One widget frame with different content | A slot: `Widget`, `List<Widget>` or a builder | `actions:` on a bar |
| 4 | One widget with a few fixed looks | Named constructors or an enum | `LabelText.muted` |
| 5 | A fixed set of cases | A `sealed` class, or an enum if no case holds data | `Result`, `PaymentOutcome` |
| 6 | A contract that another layer fulfils, or a test fakes | An `abstract interface class` | `OrdersRepository` |
| 7 | The same start-up and clean-up steps in several `State` classes | A mixin `on State` | Listening for app resume |
| 8 | The same guarded steps in every child, and each child uses them all | A small `abstract base class` | `Repository` with `asyncGuard` |

If no row fits, write the code twice and wait for the third case. Two copies cost less than the wrong parent.

<a id="comp-tiny"></a>
## What to keep tiny

Code bloats one small addition at a time, so each part has a point where you stop and split. These are signs to look for, not line counts.

| Part | Keep it to | Stop and split when |
|---|---|---|
| Base class | One job, one level deep | One child does not use a member, or overrides it to do nothing |
| Mixin | One ability | A class wants half of it, or two mixins both want `build` |
| Interface | Methods over the same data | An implementation cannot honour a method |
| Repository | One set of data | Two groups of methods never touch the same field or store |
| Repository method | One job | A caller passes a flag to choose between two jobs |
| Widget | One frame and its slots | You add a second flag, or a callback that only passes through |

<a id="comp-modifier-table"></a>
## Which class modifier

The limits apply outside the file that declares the class (Dart calls it the library). The [Dart docs](https://dart.dev/language/class-modifiers) have the full list.

| Modifier | Others may | Use it for |
|---|---|---|
| `final` | Neither extend nor implement it | A leaf: models, states, repository implementations |
| `sealed` | Neither, and a `switch` must cover every case | A closed family, such as `Result` |
| `abstract interface` | Implement it | Contracts with no code |
| `abstract base` | Extend it, not implement it | The rare base class with code. Its children must be `base`, `final` or `sealed`. |
| `abstract final` | Neither, and no one can create one | A home for constants |
| none | Do anything | Widgets, and classes a test must replace that have no interface |

<a id="comp-pass-parts"></a>
### PREFER passing a class its parts over extending one.

Status: adopted · Checked by: `review`

A part you pass in can be swapped, faked in a test, or dropped. A parent cannot: the child gets all of it, for good, and a change to the parent reaches every child. Dart also allows only one parent, so do not spend it on convenience.

**Good**

```dart
final class ReceiptsRepositoryImpl extends Repository
    implements ReceiptsRepository {
  const ReceiptsRepositoryImpl(this._remote, this._files);

  final RestClient _remote;
  final FileService _files;
}
```

**Bad**

```dart
class ReceiptsRepositoryImpl extends OrdersRepositoryImpl {
  // Gets every orders method, and still needs the file service.
}
```

**Exceptions:** Extend when the framework asks for it, as with `StatelessWidget` or a generated notifier, and for the cases in the table above.

<a id="comp-no-helper-parent"></a>
### DON'T extend a class to borrow a helper method.

Status: proposed · Checked by: `review`

`extends` says "is a kind of". An order list is not a kind of pagination. If the helper needs only its inputs, put it on the type that owns the data, or in a small class of its own. The same goes for shared fields: hold the other model as a field.

**Good**

```dart
final class CouponCode {
  const CouponCode(this.value);

  final String value;

  static const _staffPrefixes = ['STAFF', 'TEAM'];

  bool get isForStaff => _staffPrefixes.any(value.startsWith);
}
```

**Bad**

```dart
class CouponsRepository {
  List<String> staffPrefixes = ['STAFF', 'TEAM'];

  bool isStaffCoupon(String code) => staffPrefixes.any(code.startsWith);
}

// Placing an order is not a kind of coupon check.
class OrdersRepository extends CouponsRepository {}
```

<a id="comp-tiny-base"></a>
### DO keep a base class to one job that every child uses.

Status: adopted · Checked by: `review`

Every member of a base class is a promise each child must keep. The `Repository` base in flutter_template is the model: it runs a call and turns a failure into a `Result`, and does nothing else. When one child does not need a member, that member does not belong there.

**Good**

```dart
abstract base class Repository {
  const Repository({required this.crashReporter});

  @protected
  final CrashReporter crashReporter;

  @protected
  Future<Result<T, BusinessFailure>> asyncGuard<T>(
    Future<T> Function() operation,
  ) async { ... }
}
```

**Bad**

```dart
abstract class BaseRepository {
  Future<Result<T, BusinessFailure>> asyncGuard<T>(...);
  Future<void> clearCache();        // two children have a cache
  Future<List<T>> fetchPage(int p); // three children have pages
  String? get currentUserId;        // one child needs it
}
```

**Exceptions:** Go one level deep. If a child of your base class needs children of its own, pass parts instead.

**See it in flutter_template:** [the `Repository` base class](https://github.com/momshaddinury/flutter_template/blob/81c818860cd3744fd1d81de941c3e87e855b9d10/lib/src/data/base/repository.dart)

<a id="comp-plain-contract"></a>
### DO write a repository contract as an `abstract interface class` with no code.

Status: proposed · Checked by: `review`

The notifier says what it needs. How a failure is caught is the implementation's business. Put the guards in the parent of the contract and the notifier carries `try`/`catch` and logging with it. It also costs you in tests, because a class outside the file cannot `implement` a `base` class.

**Good**

```dart
// features/orders/data/repositories/orders_repository.dart
abstract interface class OrdersRepository {
  Future<Result<List<OrderModel>, BusinessFailure>> orders();
}

// features/orders/data/repositories/orders_repository_impl.dart
final class OrdersRepositoryImpl extends Repository
    implements OrdersRepository { ... }
```

**Bad**

```dart
// the contract, with the guards inside it
abstract base class OrdersRepository extends Repository {
  Future<Result<List<OrderModel>, BusinessFailure>> orders();
}
```

<a id="comp-no-unsupported"></a>
### DON'T override a method to throw "not supported".

Status: proposed · Checked by: `review`

The type promised the method, so a caller has every right to call it. The child breaks that promise at run time, where the compiler cannot warn you. The contract is too wide. Split it, so each class signs up only for what it can do. An override left empty is the same fault, only quieter.

**Good**

```dart
abstract interface class ProductSource {
  Future<List<ProductModel>> all();
}

abstract interface class EditableProductSource implements ProductSource {
  Future<void> delete(String id);
}
```

**Bad**

```dart
class SupplierProductSource implements EditableProductSource {
  @override
  Future<void> delete(String id) =>
      throw UnsupportedError('The supplier feed is read-only');
}
```

**Exceptions:** A hook that is documented as optional may be empty, such as `onDragStart` in a mixin. So may a test fake.

<a id="comp-mixin-ability"></a>
### DO use a mixin for one ability that several classes need along with their own state or lifecycle.

Status: proposed · Checked by: `review`

A mixin earns its place when the shared code must run inside the class: in `initState` and `dispose`, or on a field the class owns. If it only needs inputs, write a function or a method on the model. If it draws something around a child, write a wrapper widget.

**Good**

```dart
/// Runs [onResumed] each time the app comes back to the front.
mixin ResumeAware<T extends StatefulWidget> on State<T> {
  late final AppLifecycleListener _listener;

  void onResumed();

  @override
  void initState() {
    super.initState();
    _listener = AppLifecycleListener(onResume: onResumed);
  }

  @override
  void dispose() {
    _listener.dispose();
    super.dispose();
  }
}
```

**Bad**

```dart
// No state and no lifecycle, so it is only a place to keep functions.
mixin PriceMixin {
  String formatPrice(int cents) => ...;
  int applyDiscount(int cents, int percent) => ...;
}
```

**Exceptions:** Keep a mixin private to its file until a second file needs it.

**Trade-off:** A mixin that owns `build` uses up the only place for one: the widget can never add a second mixin that also wants `build`. If the ability draws something, make it a wrapper widget.

<a id="comp-slots"></a>
### PREFER a slot over a flag when the content differs.

Status: proposed · Checked by: `review`

With a flag, the widget must know every screen that uses it, and each new screen edits it again. With a slot (a `Widget` or a builder) the screen brings its own content and the widget stays closed. You also drop the callbacks that only passed through.

**Good**

```dart
class ProductBar extends StatelessWidget {
  const ProductBar({super.key, required this.title, this.actions = const []});

  final String title;
  final List<Widget> actions;
  ...
}

ProductBar(title: name, actions: [FavoriteButton(...), ShareButton(...)])
```

**Bad**

```dart
ProductBar(
  title: name,
  showCatalogActions: !isWishlist,
  isFavorite: isFavorite,
  onToggleFavorite: ...,
  onSave: ...,
  onShare: ...,
  onDelete: ...,
)
```

**Trade-off:** Do not turn everything into a slot. Open only the part you have seen change. A card whose title is always text should take a `String`, so every title looks the same.

<a id="comp-name-the-looks"></a>
### DO give each look a name, not a set of flags.

Status: adopted · Checked by: `review`

Two flags make four looks, and the design often has three. A named constructor or an enum lists the real ones. One optional parameter with a default is fine. Stop at the second flag that changes how the same widget looks, and ask whether every mix makes sense.

**Good**

```dart
const LabelText.regular(title);
const LabelText.muted(subtitle);
```

**Bad**

```dart
LabelText(title, isMuted: true, isDanger: true, isSmall: false)
```

**Exceptions:** Flags are right when they are facts that can be true in any mix, such as bold and italic in rich text, or selected and enabled on a day in a calendar.

<a id="comp-class-modifiers"></a>
### DO say how a class may be used, with a class modifier.

Status: proposed · Checked by: `review`

Without one, anybody can extend or implement your class, and you can no longer change it safely. The modifier lets the compiler hold the line, for people and for agents. Pick it from [the table above](#comp-modifier-table). Most classes are leaves, so most should be `final`.

**Good**

```dart
sealed class PaymentOutcome {}
final class PaymentTaken extends PaymentOutcome {}
final class PaymentRefused extends PaymentOutcome {}
```

**Bad**

```dart
class PaymentOutcome {}
class PaymentTaken extends PaymentOutcome {}
class PaymentRefused extends PaymentOutcome {}
// A switch over PaymentOutcome cannot be checked for missing cases.
```

**Trade-off:** A test in another file cannot fake a `final` class. Fake the service and run the real repository; the test then covers the mapping too.

<a id="comp-split-by-data"></a>
### DO split a repository by the data it owns, not by its size.

Status: proposed · Checked by: `review`

Ask whether the methods read and write the same data. If they do, keep them together, however many there are, or that data gets several owners. If they do not, split them, even when there are few. Do not make an interface for each caller: a notifier that calls only the methods it needs already has its narrow slice.

**Good**

```dart
ProductRepository          // the product list and the selected product
PhotoPermissionRepository  // asks for access, opens settings
ReviewPhotoRepository      // uploads and fetches review photos
```

**Bad**

```dart
abstract class ProductRepository {
  List<ProductModel> get products;
  void selectProduct(ProductModel product);
  Future<bool> requestPhotoPermission();
  Future<void> uploadReviewPhoto(Uint8List photo);
  // ... and ten more
}
```
