# Do not repeat yourself

Keep each piece of knowledge in one place. Code that only looks the same is not knowledge.

_Builds on [Cohesion and coupling](cohesion-and-coupling.md)._

<a id="dry-idea"></a>
## The idea

The rule is about facts and decisions, not about lines. If the minimum age changes, how many places must you edit? More than one is a fault, even if the lines look nothing alike. Two blocks that match by chance are not a fault, and joining them ties together things that will part.

<a id="dry-origin"></a>
## Where it comes from

Andy Hunt and Dave Thomas, *The Pragmatic Programmer*, 1999 ([summary](https://en.wikipedia.org/wiki/Don%27t_repeat_yourself)). The rule of three is Don Roberts's, from Martin Fowler's *Refactoring*. Sandi Metz added [the warning](https://sandimetz.com/blog/2016/1/20/the-wrong-abstraction): the wrong shared code costs more than the copy.

<a id="dry-picture"></a>
## A way to picture it

> Two lockers happen to have the code 4412. Wire them so that they always change together, and one day somebody is locked out.

<a id="dry-stack"></a>
## In your Flutter stack

- **Facts and rules:** one place from the start. A password length, a limit or a price rule never gets a second copy.
- **The same widget:** when a second feature needs that very widget, move it to core.
- **Code that is only alike:** leave two copies. At the third, look again, and share it if all three change for the same reason.
- **Agents:** an agent does not remember what exists. It writes a new one unless it is told to search first. This is the most common way a repo gains copies.

**Good**

```dart
// One fact, one place.
abstract final class PasswordPolicy {
  static const minimumLength = 8;
}
```

**Bad**

```dart
// Three forms, each with its own 8.
if (password.length < 8) return 'Use 8 characters or more';
```

<a id="dry-rules"></a>
## Do and don't

- [DO search before you create.](#dry-search-first)
- [DO merge code only when it changes for the same reason.](#dry-same-reason)
- [DO give each fact one owner.](data.md#data-one-owner)
- [PREFER moving a widget to core when a second feature needs it.](ui.md#ui-share-on-second-use)
- [DON'T extend a class to borrow a helper method.](composition.md#comp-no-helper-parent)

<a id="dry-limit"></a>
## Where it stops

Tests may repeat themselves. A test that can be read alone is worth a few extra lines.

<a id="dry-search-first"></a>
### DO search before you create.

Status: adopted · Checked by: `review`

Look for the idea, not only for the name you have in mind. For a widget, read the list in `core/presentation/widgets`. For a rule, search the models and repositories of every feature. Say in the PR what you found. If something is close, extend it or say why not.

**Good**

```sh
rg -i "panel|bordered" lib/src/core/presentation/widgets
rg "class .*Repository" lib/src -g '**/data/repositories/*'
```

**Bad**

```dart
// core/presentation/widgets/bordered_panel.dart, written new,
// while core/widgets/outline_panel.dart exists.
```

<a id="dry-same-reason"></a>
### DO merge code only when it changes for the same reason.

Status: proposed · Checked by: `review`

Ask who would request a change to each copy. If it is the same person for the same reason, merge them. If not, the merged version will collect flags until nobody dares to touch it. When shared code has reached that point, copy it back into its callers, delete what each one does not use, and start again.

**Good**

```dart
// Alike today, but they answer to different people.
class OrderSummaryCard extends StatelessWidget { ... }
class RefundSummaryCard extends StatelessWidget { ... }
```

**Bad**

```dart
SummaryCard(
  isRefund: true,
  hideTotal: true,
  showReason: true,
)
```

**Exceptions:** A business rule or a fixed fact is never only alike. Give it one home the first time.
