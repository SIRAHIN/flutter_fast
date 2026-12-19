# Widgets and design system

Building screens from small parts with one look.

<a id="ui-widget-classes"></a>
### DO build a screen from small widget classes.

Status: adopted · Checked by: `flutter_fast/widget_returning_helper`

A method that returns a widget runs again each time its parent builds. A `const` widget class does not. A class also has a name, its own inputs, and can be tested alone.

**Good**

```dart
class _OrderHeader extends StatelessWidget {
  const _OrderHeader({required this.order});
  final OrderModel order;
  ...
}
```

**Bad**

```dart
Widget _buildHeader(OrderModel order) { ... }
```

<a id="ui-name-before-tree"></a>
### DO name a value before the widget tree when it takes more than one step to work out.

Status: proposed · Checked by: `review`

A reader of the tree should see the layout, not stop to work out a value. A name also says what the value is, and the tree stays less deep.

**Good**

```dart
final summary = [
  locale.itemCount(count),
  if (saved > 0) locale.savedAmount(saved),
].join('\n');

return Column(
  children: [
    TitleText(locale.basket),
    BodyText(summary),
  ],
);
```

**Bad**

```dart
return Column(
  children: [
    TitleText(locale.basket),
    BodyText(
      [
        locale.itemCount(count),
        if (saved > 0) locale.savedAmount(saved),
      ].join('\n'),
    ),
  ],
);
```

**Exceptions:** a single call, such as `locale.itemCount(count)`, can stay in the tree.

<a id="ui-tokens"></a>
### DO take each colour, size and text style from the design system.

Status: adopted · Checked by: `flutter_fast/hardcoded_design_value` (partly), `flutter_fast/text_style_outside_typography` (partly)

When the design changes, you change one token. A value typed into a widget has to be found first, and dark mode will miss it.

**Good**

```dart
Padding(
  padding: EdgeInsets.all(context.dimensions.space.s16),
  child: HeadingLevel1Text(context.locale.orders),
)
```

**Bad**

```dart
Padding(
  padding: const EdgeInsets.all(16),
  child: Text('Orders', style: TextStyle(fontSize: 18)),
)
```

<a id="ui-plain-design-system"></a>
### PREFER design system widgets that know nothing of Riverpod.

Status: proposed · Checked by: `review`

A button needs a label and a callback. If it reads a provider, you cannot use it, show it or test it without that provider. The design system should also outlive the choice of state package.

**Good**

```dart
ProductCard(name: product.name, onTap: () => select(product))
```

**Bad**

```dart
class ProductCard extends ConsumerWidget {
  Widget build(context, ref) {
    final product = ref.watch(selectedProductProvider);
    ...
```

<a id="ui-share-on-second-use"></a>
### PREFER moving a widget to core when a second feature needs it.

Status: proposed · Checked by: `review`

Before the second use you are guessing what is shared. After it, two copies begin to drift.

**Good**

```text
core/presentation/widgets/status_badge.dart
```

**Bad**

```text
features/orders/presentation/widgets/status_badge.dart
features/refunds/presentation/widgets/status_badge.dart // a copy
```

**Trade-off:** Looking alike is not the same as being alike. If the two will change for different reasons, keep both copies.
