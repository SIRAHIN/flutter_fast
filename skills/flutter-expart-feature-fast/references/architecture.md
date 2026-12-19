# Architecture

Where code lives, and which way it may call.

<a id="arch-layers"></a>
### DO split by feature first, and by layer inside each feature.

Status: adopted · Checked by: `flutter_fast/invalid_layer_import` (partly)

A feature is something a user can do, or a part of the business: orders, checkout, sign-in. Most changes touch one feature, so keep all of it in one folder. A reader finds it, a change stays inside it, and a feature that goes can be deleted whole. Inside the feature there are two layers. Data holds the models, the repositories and the services, which speak to the server, the disk and the packages. Presentation holds the screens, which show what data holds and tell it what the user did. Data never imports presentation, so you can test a repository with no device, server or widget.

There is no domain layer, no entity and no use case. A model is the app's own type for a thing, and a notifier calls a repository directly. That keeps a feature small and quick to build. [arch-unneeded-options](#arch-unneeded-options) says when to add more.

**Good**

```text
lib/src/
  core/              // shared by every feature
    di/              // wiring: the one place that names every type
    base/            // logging, Result and other pure Dart base types
    data/            // the Repository base class, failures, services for the whole app
    presentation/    // design system, router, application state, shared widgets
  features/
    orders/
      data/          // models, repositories (contract and Impl), services
      presentation/  // one folder per screen: riverpod/, view/, widgets/
```

**Bad**

```dart
// features/orders/data/repositories/orders_repository_impl.dart
import '../../presentation/order_list/riverpod/order_list_provider.dart';
```

**Exceptions:** `core/di` and the router name every feature, so they stay in `core`. Adding a feature still adds a line to each.

**Trade-off:** A feature folder is easy to find and to delete, but a thing that two features need must have one owner: see [arch-no-cross-feature](#arch-no-cross-feature). If two features share nothing, ask whether they should be two packages.

<a id="arch-one-path"></a>
### DO send every request along one path.

Status: adopted · Checked by: `review`

The path is widget, notifier, repository, service. With one path you always know where to look, and a test can stand in for any step. When a widget can also call a repository, two places start the same work, and only one of them gets the fix.

**Good**

```dart
onPressed: () => ref.read(ordersProvider.notifier).cancel(order.id)
```

**Bad**

```dart
// A widget reaching past its notifier.
onPressed: () => ref.read(ordersRepositoryProvider).cancel(order.id)
```

<a id="arch-no-cross-feature"></a>
### DON'T import another feature's presentation code.

Status: adopted · Checked by: `flutter_fast/cross_feature_import`

A feature should be safe to change, or delete, on its own. When checkout reads the cart screen's provider, a change to that screen can break checkout. What a feature offers to others is its data: its models and the contract of its repositories. Share the fact through the repository of the feature that owns it. Both features then depend on that repository, and not on each other's screens.

**Good**

```dart
// features/checkout/presentation/checkout/riverpod/checkout_provider.dart
final cart = await ref.watch(cartRepositoryProvider).cart();
```

**Bad**

```dart
// features/checkout/presentation/checkout/riverpod/checkout_provider.dart
import '../../../../cart/presentation/cart/riverpod/cart_provider.dart';
```

**Exceptions:** `core` is open to every feature. The router lists every page, so it may import any feature's presentation.

**Trade-off:** One feature's data may use another's, but the arrows must point one way. If cart and checkout each import the other's repository, they are one feature, or the part they share is a third feature. See [the table of what a file may import](layers.md#layers-imports).

**See the lint:** [`cross_feature_import`](https://github.com/SIRAHIN/flutter_fast/blob/main/packages/flutter_fast/lib/rules/cross_feature_import_rule.dart)

<a id="arch-core-on-second-use"></a>
### PREFER moving a service or a base class to `core` when a second feature needs it.

Status: proposed · Checked by: `review`

A service belongs to the feature whose repository calls it. A second feature may use that repository, but it should not reach past it to the service: then two repositories share a package, and neither owns it. Move the service to `core/data`, where every feature expects shared code, and let each repository take it as a parameter. Wait for the second use: before it, you are guessing what is shared.

**Good**

```text
core/data/services/network/rest_client.dart       // every feature's repository
features/shipping/data/services/location/         // only shipping uses it
```

**Bad**

```dart
// features/refunds/data/repositories/refunds_repository_impl.dart
import '../../../orders/data/services/orders_api/orders_api_service.dart';
```

**Exceptions:** A model or a repository stays with the feature that owns it, and other features import it from there. For widgets, see [ui-share-on-second-use](ui.md#ui-share-on-second-use).

**Trade-off:** `core/data` grows into a drawer of things nobody owns. Move code in one piece at a time, name each service for its job, and leave a service in its feature if only one repository ever calls it.

<a id="arch-rules-on-model"></a>
### DO put business rules on the model or in the repository, not in a widget.

Status: adopted · Checked by: `review`

A rule in a widget is tied to that screen. The next screen that needs it gets a copy, and the copies drift apart. If the rule needs one model, put it on the model. If it needs a repository or two models, put it in the repository. A notifier keeps screen state: what is loading, selected or being dragged. To tell them apart, ask if the rule would still hold with a different screen.

**Good**

```dart
class OrderModel {
  bool get canCancel =>
      status == OrderStatus.pending && shippedAt == null;
}

// In the widget
if (order.canCancel) const CancelButton(),
```

**Bad**

```dart
// In the widget
if (order.status == OrderStatus.pending && order.shippedAt == null)
  const CancelButton(),
```

**Trade-off:** A job that needs two repositories, such as paying with the cart and the wallet, can only run in a notifier, which then holds a rule. Keep it to one short method, and test it. If these pile up, a use case layer would pay for itself: see [arch-unneeded-options](#arch-unneeded-options).

<a id="arch-validate-in-ui"></a>
### DO check the shape of input in the form, and keep business rules on the model or in the repository.

Status: adopted · Checked by: `review`

A form check needs a `BuildContext`, a translated message and an answer on each keystroke, so it belongs in a validator. It sends no request, so it needs no repository. A business rule is different: it must hold even when the value did not come from that form. Put the rule on a model, let the validator read it, and let the repository enforce it before it sends the request.

**Good**

```dart
// data: the rule
class CustomerModel {
  static const minimumAge = 18;

  static bool isOldEnough(DateTime birth, DateTime today) =>
      !DateTime(birth.year + minimumAge, birth.month, birth.day)
          .isAfter(today);
}

// presentation: the shape
validator: context.validator.apply([
  RequiredValidation(),
  EmailValidation(),
]),
```

**Bad**

```dart
// The age rule lives only in a date picker.
showDatePicker(
  context: context,
  firstDate: DateTime(1900),
  lastDate: now.copyWith(year: now.year - 18),
);
```

**Exceptions:** On a login form, check only that the fields are filled. A length check there locks out people with older passwords when you raise the minimum.

**Trade-off:** The app cannot have the last word. Someone can call the server without it, so the server must check each rule too.

<a id="arch-plain-values"></a>
### PREFER plain values over request objects when calling a repository.

Status: adopted · Checked by: `review`

A request object follows the shape of an API body. Pass it up to the notifier and the screens change each time the API does. Plain values keep the two apart: the repository builds the body.

**Good**

```dart
ref.read(authRepositoryProvider).login(
  email: email,
  password: password,
);
```

**Bad**

```dart
ref.read(authRepositoryProvider).login(
  LoginRequestModel(email: email, password: password),
);
```

**Exceptions:** When the values already form one thing in the business, such as an address, pass that model.

**Trade-off:** Two strings are easy to swap and the compiler will not notice. Always name the parameters.

<a id="arch-wrap-packages"></a>
### PREFER hiding a package behind a service of your own.

Status: proposed · Checked by: `flutter_fast/direct_dio_call` (partly: Dio only)

A package has its own release plan and you have yours. Behind a service, swapping it touches one file, and a test can replace it.

**Good**

```dart
abstract interface class ShareService {
  Future<void> shareFile(String path);
}
```

**Bad**

```dart
// In a widget
await Share.shareXFiles([XFile(path)]);
```

**Exceptions:** A package that is itself a widget with a controller, such as a map or a video player. A wrapper there copies every method and hides nothing.

<a id="arch-unneeded-options"></a>
### AVOID adding a layer, option or parameter that nobody needs yet.

Status: adopted · Checked by: `review`

Every option tells the reader that the value may change. They must then think about a case that does not exist. Add it when the second case arrives; by then you know its shape.

**Good**

```dart
const SectionCard({required this.child});
```

**Bad**

```dart
const SectionCard({
  required this.child,
  this.elevation = 2,       // never set by any caller
  this.clip = Clip.none,    // never set by any caller
});
```

**Trade-off:** The same goes for a use case layer, an entity or a mapper. This guide leaves them out. Add one when a rule needs two repositories in many places, or when the server's shape and the app's differ so much that screens suffer.
