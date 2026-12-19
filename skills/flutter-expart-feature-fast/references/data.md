# Data and models

Turning what the server sends into facts the app can trust.

<a id="data-model-for-raw"></a>
### DO write a model only for raw data: JSON, stored data or bytes.

Status: adopted · Checked by: `review`

Raw data has no type, so something must give it one, and that is the model. In most cases it is an API response. The model is the type the whole feature uses: the repository returns it, the notifier holds it and the widget draws it. A location or Bluetooth service already returns a typed value. A model there would repeat the same fields and add a step that does nothing, so return that value as it is.

**Good**

```dart
// Raw: JSON becomes a model, and the repository returns the model.
return OrderModel.fromJson(response.data);

// Already typed: the service's value goes up as it is.
return position;
```

**Bad**

```dart
// Repeats DevicePosition field by field, and is used once.
class PositionModel {
  final double latitude;
  final double longitude;
}
```

**Exceptions:** A repository may also keep a model in memory or on the device, such as a saved session.

**Trade-off:** The model follows the server's shape, so a field renamed on the server reaches the screens that read it. Rename it inside `fromJson` and the screens never see it. Add an entity layer only if the server's shape and the app's differ so much that this stops working: see [arch-unneeded-options](architecture.md#arch-unneeded-options).

<a id="data-one-owner"></a>
### DO give each fact one owner.

Status: adopted · Checked by: `review`

Two copies of a fact agree until the day one is updated without the other. Keep one, and work the rest out from it.

**Good**

```dart
int get itemCount => items.length;
```

**Bad**

```dart
final List<CartItem> items;
final int itemCount; // must be kept in step by hand
```

**Exceptions:** A value that is slow to work out may be cached, next to its owner and cleared by its owner.

<a id="data-sealed-outcomes"></a>
### DO model separate outcomes with a sealed type or an enum.

Status: adopted · Checked by: `review`

Two bools make four states, and often only three are real. A sealed type lists only the real ones. When you add a case, the compiler shows you every `switch` that must change.

**Good**

```dart
sealed class ReceiptDownload {}
final class ReceiptSaved extends ReceiptDownload { ... }
final class ReceiptNotSaved extends ReceiptDownload { ... }
```

**Bad**

```dart
class ReceiptDownload {
  final bool isSuccess;
  final String? path;   // null when it failed?
  final String? error;  // null when it worked?
}
```

<a id="data-raw-values"></a>
### DO store raw values and format them only for display.

Status: adopted · Checked by: `review`

You can make text from a date. You cannot safely make a date from text. Once formatted, a value cannot be sorted, added up or shown in another language.

**Good**

```dart
final DateTime createdAt;

// In the widget
Text(order.createdAt.toShortDate(context))
```

**Bad**

```dart
final String createdAt; // "2 Oct, 4:15 PM"
```

<a id="data-no-impossible-guards"></a>
### DON'T guard against a value that cannot occur.

Status: adopted · Checked by: `review`

A needless `?? ''` turns missing data into a blank line on the screen, and nobody hears of it. If the field is required, let `fromJson` fail. After the model, trust the type.

**Good**

```dart
// Model: the one place that checks
if (json['id'] == null) throw const FormatException('product id missing');

// Everywhere else
Text(product.name)
```

**Bad**

```dart
Text(product?.name ?? '')
```

**Trade-off:** "Cannot occur" must come from a contract, not from hope. If the server has sent a null before, it can occur.

<a id="data-clean-once"></a>
### DO clean server data once, in the model's factory.

Status: proposed · Checked by: `review`

If each screen trims, filters and drops blanks for itself, two screens will show different lists. Do it where the data enters, and everything after can rely on it.

**Good**

```dart
// OrderModel.fromJson
addresses: [
  for (final address in json['addresses'])
    if (address['street'].isNotEmpty) AddressModel.fromJson(address),
],
```

**Bad**

```dart
// Repeated in three widgets
addresses.where((a) => a.street.trim().isNotEmpty)
```

<a id="data-unknown-enum"></a>
### PREFER failing on an unknown enum value, unless you can name a safe one.

Status: proposed · Checked by: `review`

A new server value reaches old apps, so this will happen. Ask what a wrong guess costs. For access, "least access" is safe, so fall back to it. For a payment status no guess is safe, so fail and report it.

**Good**

```dart
UserRole toRole(String raw) => switch (raw) {
  'admin' => UserRole.admin,
  'editor' => UserRole.editor,
  _ => UserRole.viewer, // least access: safe
};
```

**Bad**

```dart
PaymentStatus toStatus(String raw) => switch (raw) {
  'paid' => PaymentStatus.paid,
  _ => PaymentStatus.pending, // a guess about money
};
```

<a id="data-trust-server"></a>
### DO trust the server for facts it owns.

Status: proposed · Checked by: `review`

Only the server knows whether the money arrived or the cart is valid. If the app works it out, it will sometimes be wrong, and the user will believe it.

**Good**

```dart
final order = await ref.watch(ordersRepositoryProvider).order(orderId);
// Show order.paymentStatus as the server states it.
```

**Bad**

```dart
// The deep link says success=true, so mark it paid.
if (uri.queryParameters['success'] == 'true') markPaid();
```
