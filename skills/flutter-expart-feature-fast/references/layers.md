# Layers and who calls whom

Each layer depends only on the layer directly below it. Components of the same layer must not depend on each other.

<a id="layers-rule"></a>
## The rule

**1. A component may depend only on the layer directly below its own.** A notifier may combine several repositories, and a repository several services. No component may skip a layer.

**2. A component must not depend on another component of its own layer.** A service must not call a service, a repository a repository, or a feature provider a feature provider. When two must be combined, the layer above combines them. Both rules hold across features: a notifier may call the repository of another feature, which is a layer below it, but not that feature's notifier.

**One exception: application state.** Any provider may watch the session, theme, language or router state, because the whole app depends on them. The dependency runs one way: application state must not watch a feature provider. The lint says the same, ["readable by every feature"](https://github.com/SIRAHIN/flutter_fast/blob/main/packages/flutter_fast/lib/rules/cross_feature_import_rule.dart).

<a id="layers-map"></a>
## Who may call whom

The same rule as a table. Read across. Each row is the caller. "Several" means it may use as many as it needs.

|  | Its own notifier | Another notifier | Application state | Repository | Service |
|---|---|---|---|---|---|
| **Widget** | **Yes** | No | **Yes** | No | No |
| **Feature notifier** |  | No | **Yes** | **Several** | No |
| **Application state** |  | No | **Yes**, one way | **Several** | No |
| **Repository** |  | No | No | No | **Several** |
| **Service** |  | No | No | No | No |

`core/di` stands outside the table. It builds each object, so it names every type. Start-up may also wait for a storage package to open.

<a id="layers-imports"></a>
## What a file may import

The same rules, as imports. Read across. Each row is the folder the file is in, and "another feature" is any feature but its own.

| A file in | Its own feature | Another feature | `core` |
|---|---|---|---|
| `data` | `data` | `data` | `base`, `data` |
| `presentation` | `data`, `presentation` | `data` | `base`, `data`, `presentation`, `di` |

Anything not in the table is forbidden, with two limits. A widget and a notifier import a repository's contract and its models, never a service: see [layer-service-types-stay](#layer-service-types-stay). And a feature's `presentation` is closed to every other feature. [The lints](https://github.com/SIRAHIN/flutter_fast/tree/main/packages/flutter_fast) check the layer border and the feature border.

`core/di` and the router stand outside the table, because they join the features: `core/di` names the data types of every feature, and the router lists every page. Files in `core` follow the same rows by their own folder, so `core/data` is a data layer and `core/presentation` is a presentation layer.

<a id="layers-types"></a>
## What may cross each border

| Type | Lives in | May be seen by |
|---|---|---|
| Service and package types | data | Repositories only. They never leave the data layer. |
| Model | data | Every layer, widgets too, and every other feature |
| Repository contract | data | Notifiers and application state |
| `Result` and `BusinessFailure` | `core/base` | Repositories and notifiers. A widget sees the failure inside `AsyncValue`. |
| State class | presentation | Its notifier and its widgets |

<a id="layers-data"></a>
## Data: from a service to a model

In these rules a model is the typed form of raw data, which in most cases is an API response, and it is the type the whole feature uses.

| Step | Who does it | Rule |
|---|---|---|
| 1. Call the service | The repository. Nothing else may use a service or its types. | [layer-service-types-stay](#layer-service-types-stay) |
| 2. Give raw data a type | A model, for JSON, stored data or bytes. Skip this step if the service already returns a typed value. | [data-model-for-raw](data.md#data-model-for-raw) |
| 3. Clean it | The model's `fromJson`, once. Required fields fail there, and later code trusts them. | [data-clean-once](data.md#data-clean-once) [data-no-impossible-guards](data.md#data-no-impossible-guards) |
| 4. Join several sources | The repository gets them, and one model builds itself from them | [data-one-owner](data.md#data-one-owner) |
| 5. Return | The model, inside a `Result`. Service types stay behind. | [layer-service-types-stay](#layer-service-types-stay) |

<a id="layers-presentation"></a>
## Presentation: what a provider returns

Start at the top and stop at the first line that fits.

| The screen | The provider returns |
|---|---|
| Only reads, and draws one good result | `AsyncValue<OrderModel>`, or `AsyncValue<List<OrderModel>>` |
| Sends something, with one good result | `AsyncValue<void>` |
| Has several good results, stages of loading, or refusals it draws as content | `AsyncValue<CheckoutState>`, where `CheckoutState` is [a sealed class with only those cases](state.md#state-class-for-variations) |
| Has state that never waits, such as the picked tool | The value or state class alone |

The state class never has a loading or error case, because `AsyncValue` has both.

<a id="layers-shared"></a>
## When two screens need the same data

A repository stream is the right answer in one case, and it is the case that causes bugs: both screens are open, and the data changes under one of them. In every other case, use something smaller.

Ask two questions. Can the data change while both screens are open? Do they show the same value, or different parts of it?

| Answer | Use | Why |
|---|---|---|
| It cannot change while both are open | **Load it again** in each screen. If the request is slow, let the repository cache the answer. | Feature providers go when their screen closes, so a new screen loads new data anyway. No stream to look after. |
| It can, and both show the same value: profile, settings, the number on the cart icon | **A stream of the value** from the repository | One copy, sent to all. Each new listener gets the value at once. |
| It can, and they show different parts: a list and its details page | **A stream that only says "changed"**. Each screen then loads its own part with its own repository call. | A list with pages and filters is not the value the details page needs. Failures still come back as a `Result`, which a stream of values cannot do as simply. |
| The whole app depends on it, with or without a screen | **Application state**, which listens to the repository | The router and theme need it when no screen is open. |

**What a stream costs.** The repository now holds data that can grow old, so it must be cleared at sign-out. A stream that starts listening late misses a change, as the bad sample in [layer-share-through-repository](#layer-share-through-repository) does. And a reader must look in two places to see why a screen changed. That is why it is not the default.

| Also considered | Why not |
|---|---|
| One notifier that both screens watch | It ties the screens together, and breaks [the rule on notifiers](#layer-notifiers-apart) |
| `ref.invalidate` on the other screen's provider | The writer must know every reader. It is fine for application state, which every feature may see. |
| Passing the data in the route | It is a copy, and goes stale. A link from outside the app has no copy to pass. |
| Moving it to application state because two screens use it | It then lives for the whole session, and the folder fills with data that is not about the app |

Flutter's own [architecture guide](https://docs.flutter.dev/app-architecture/guide) also makes the repository the one source of truth, shared by several view models through streams.

<a id="layer-service-types-stay"></a>
### DON'T let a service's types leave the data layer.

Status: adopted · Checked by: `flutter_fast/invalid_layer_import` (partly)

**A service type must never leave the data layer, and only a repository may use one.** A service speaks the language of its package or API. A repository turns that into models. If a service type reaches a notifier, changing the package means changing screens. Pass models and plain values up, and nothing else. A service should not show its own client even to the data layer.

**Good**

```dart
// features/orders/data/repositories/orders_repository.dart
Future<Result<OrderModel, BusinessFailure>> order(String id);
```

**Bad**

```dart
// features/shipping/data/repositories/shipping_repository.dart
import '../services/location/location_service.dart';

Future<DevicePosition> currentPosition(); // a service type leaves the data layer
```

**Exceptions:** `core/di` names every type, because it joins the layers. Start-up may wait for a storage package to open.

<a id="layer-services-apart"></a>
### DON'T let one service call another.

Status: adopted · Checked by: `flutter_fast/cross_service_import`

Each service wraps one outside thing. Keep them apart and you can read, test and replace each one alone. When a job needs two, the repository calls both.

**Good**

```dart
final class ProfileRepositoryImpl extends Repository
    implements ProfileRepository {
  ProfileRepositoryImpl({required this.remote, required this.files});

  final RestClient remote;
  final FileService files;
}
```

**See it in flutter_template:** [the lint that checks this](https://github.com/SIRAHIN/flutter_fast/blob/main/packages/flutter_fast/lib/rules/cross_service_import_rule.dart)

<a id="layer-repositories-apart"></a>
### DON'T let one repository call another.

Status: adopted · Checked by: `review`

Each repository owns one set of data. If one calls another, a change to the second can break the first, and two that call each other can go round in a circle. When a job needs both, the notifier calls both and joins the answers. When two repositories need the same stored value or the same request, both use the service that holds it.

**Good**

```dart
// features/checkout/presentation/checkout/riverpod/checkout_provider.dart
Future<void> place() async {
  final cart = await ref.read(cartRepositoryProvider).cart();
  await ref.read(ordersRepositoryProvider).place(cart);
}
```

**Bad**

```dart
final class OrdersRepositoryImpl extends Repository
    implements OrdersRepository {
  OrdersRepositoryImpl({required this.remote, required this.cart});

  final RestClient remote;
  final CartRepository cart;
}
```

<a id="layer-notifiers-apart"></a>
### DON'T let one feature's notifiers read or call each other.

Status: adopted · Checked by: `review`

Two notifiers that talk are one notifier in two files. You cannot test one alone, and the order they run in matters. If they always change together, make them one. If one needs a value from the other, the widget passes it in the call. If both show the same fact, the fact belongs in a repository.

**Good**

```dart
// One notifier holds the whole draft of the order.
ref.read(orderDraftProvider.notifier).selectAddress(address);
ref.read(orderDraftProvider.notifier).place();
```

**Bad**

```dart
final addressId = ref.read(selectedAddressProvider)!.id!;
final itemIds = ref.read(cartSelectionProvider.notifier).selectedIds();
final method = ref.read(orderSummaryProvider).value!.paymentMethod;
```

**Exceptions:** A notifier may watch application state.

**Trade-off:** The hard case is a page whose tools all work on one thing, such as an editor. Move the shared values into a repository first. Do not merge the notifiers into one large one.

<a id="layer-app-state-outlives-screen"></a>
### DO put a provider in `application_state` only if the app needs it when no screen is watching.

Status: adopted · Checked by: `review`

Session, router, theme and language are the clear cases. They change the whole app. Keep them alive, and never let them read a feature's provider. Being used by two screens is not enough: that is shared data, and it has its own answer below.

**Good**

```dart
// core/presentation/application_state/
@Riverpod(keepAlive: true)
Future<SessionStatus> sessionStatus(Ref ref) async { ... }
```

**Bad**

```dart
// application_state, but it stops when its one screen closes
@riverpod
Stream<List<StoreModel>> nearbyStores(Ref ref) { ... }
```

**See it in flutter_template:** [`sessionStatus`](https://github.com/momshaddinury/flutter_template/blob/81c818860cd3744fd1d81de941c3e87e855b9d10/lib/src/presentation/core/application_state/session_status_provider/session_status_provider.dart)

<a id="layer-feature-provider-one-screen"></a>
### DO give each screen its own provider, and let it go when the screen closes.

Status: adopted · Checked by: `review`

A feature provider serves one screen. When two screens share one, each can change what the other shows, and neither can be deleted alone.

**Good**

```text
features/orders/presentation/order_list/riverpod/order_list_provider.dart
features/orders/presentation/order_details/riverpod/order_details_provider.dart
```

**Exceptions:** A form of several steps with one submit at the end counts as one screen, and has one notifier.

<a id="layer-share-through-repository"></a>
### DO share data between screens through the repository.

Status: proposed · Checked by: `review`

The repository owns the data, so it knows when the data changes. It announces the change, and each screen hears it through its notifier. The screen that made the change does not need to know who else is showing it. A screen in another feature reads the same repository through its provider, and imports nothing else of that feature. [Which way to share](#layers-shared) says when you need this and when you do not.

**Good**

```dart
// features/profile/data/repositories: send the value now, and again on each change
final _changes = StreamController<void>.broadcast();

@override
Stream<ProfileModel> watchProfile() => Stream.multi((listener) {
  listener.add(_profile);
  final changed = _changes.stream.listen((_) => listener.add(_profile));
  listener.onCancel = changed.cancel;
});
```

**Bad**

```dart
// A change that lands during the first read is lost.
Stream<List<OrderModel>> watchOrders() async* {
  yield await getOrders();

  await for (final _ in _changes.stream) {
    yield await getOrders();
  }
}
```
