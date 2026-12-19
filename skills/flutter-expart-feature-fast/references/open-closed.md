# Open-closed for widgets

Let a screen add to a widget without anyone editing the widget.

_Builds on [Information hiding](information-hiding.md) and [Cohesion and coupling](cohesion-and-coupling.md)._

<a id="open-closed-idea"></a>
## The idea

A module is closed when others can rely on it as it is. It is open when they can still add to it. A widget manages both when it fixes its frame and takes its content from outside.

Nothing is closed against every change, so choose. Close it against the change you have seen or can name, and leave the rest alone. Robert Martin calls this strategic closure.

<a id="open-closed-origin"></a>
## Where it comes from

Bertrand Meyer named it in *Object-Oriented Software Construction*, 1988. Robert Martin's [1996 article](https://www.cs.utexas.edu/~downing/papers/OCP-1996.pdf) moved it from inheritance towards abstract types, which is how we use it here.

<a id="open-closed-picture"></a>
## A way to picture it

> A notice board has a glass front and a space for paper. New notices go up each week and nobody rebuilds the board.

<a id="open-closed-stack"></a>
## In your Flutter stack

- **Slots:** take a `Widget`, a `List<Widget>` or a builder where the content differs.
- **Named looks:** take an enum or a named constructor where the choices are fixed.
- **Optional parameters:** one with a sound default is fine. Old callers do not change, and that is the point.
- **The warning sign:** a new screen makes you add a flag to a shared widget. The second time, make it a slot.

**Good**

```dart
ProductBar(
  title: product.name,
  actions: [FavoriteButton(product), ShareButton(product)],
)
```

**Bad**

```dart
ProductBar(
  title: product.name,
  showCatalogActions: true,
  showWishlistActions: false, // the next screen adds one more
)
```

<a id="open-closed-rules"></a>
## Do and don't

- [PREFER a slot over a flag when the content differs.](composition.md#comp-slots)
- [DO give each look a name, not a set of flags.](composition.md#comp-name-the-looks)
- [PREFER design system widgets that know nothing of Riverpod.](ui.md#ui-plain-design-system)
- [AVOID adding a layer, option or parameter that nobody needs yet.](architecture.md#arch-unneeded-options)

<a id="open-closed-limit"></a>
## Where it stops

An open widget costs consistency. If every screen fills every slot its own way, the design drifts. Keep fixed what should look the same everywhere.
