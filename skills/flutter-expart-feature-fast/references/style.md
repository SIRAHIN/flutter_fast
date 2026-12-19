# Comments and imports

Say only what the code cannot.

<a id="style-comment-why"></a>
### DO write a comment only for what the code cannot say.

Status: proposed · Checked by: `review`

The code already says what it does. A comment that repeats it must be kept in step, and will not be. Write down the reason, the limit or the odd case. Leave history to git.

**Good**

```dart
// WHY: top level, not under the Account tab. Home and Account both open it,
// and a route inside one tab's branch would switch the shell to that tab.
```

**Bad**

```dart
// Add the item to the cart
cart.add(item);

// Changed in v2.3 to fix the crash
```

**Trade-off:** A sweep that strips every inline comment also strips the reasons. Keep the `// WHY:` notes.

<a id="style-delete-unused"></a>
### DO delete unused code in the same change that makes it unused.

Status: adopted · Checked by: `review`

Dead code looks alive. People read it, fix it and copy it. Git keeps it if you want it back.

**Bad**

```dart
// final oldPaymentService = ...  (kept just in case)
```

<a id="style-relative-imports"></a>
### DO use relative imports inside `src`.

Status: adopted · Checked by: `dart/prefer_relative_imports`

Dart treats a package import and a relative import of the same file as one library, so this is about order and not safety. One form keeps the import list short and survives a package rename.

**Good**

```dart
import '../../data/models/order_model.dart';
```

**Bad**

```dart
import 'package:my_app/src/features/orders/data/models/order_model.dart';
```

<a id="style-part-generated-only"></a>
### DON'T use `part` for code you write.

Status: proposed · Checked by: `review`

A part file has no imports of its own, and it shares every private name with the file that owns it. So you cannot read it where it stands: you must open the owner to learn what it depends on, and `_private` no longer means "this file only". The Dart team [does not recommend part files](https://dart.dev/tools/pub/create-packages) and says to create small libraries. Give each class a file with its own imports.

**Good**

```dart
// order_summary.dart
import 'order_line_tile.dart';

class OrderSummary extends StatelessWidget { ... }

// order_line_tile.dart
import 'package:flutter/widgets.dart';

class OrderLineTile extends StatelessWidget { ... }
```

**Bad**

```dart
// order_page.dart
part 'order_line_tile.dart';

// order_line_tile.dart
part of 'order_page.dart';

class _OrderLineTile extends StatelessWidget { ... }
```

**Exceptions:** Files that a tool writes, such as `*.g.dart` and `*.freezed.dart`. Generated code must reach private names, and nobody reads it.

**Trade-off:** A widget that was private to one page becomes a class that the whole feature can see. The folder already says whose it is.

<a id="style-private-globals"></a>
### AVOID private global variables.

Status: proposed · Checked by: `review`

A global has no clear owner and no clear end. Tests share it without meaning to. Put the value on the class that uses it.

**Good**

```dart
class _CartBadgeState extends State<CartBadge> {
  static const _margin = 12.0;
}
```

**Bad**

```dart
var _lastPosition = Offset.zero;
```
