# Naming

A name is the first thing a reader sees, and often the only thing.

<a id="name-steps"></a>
## Before you name something

Agents should follow these steps too. They read names as their main clue, and copy the ones they see.

- Look in `CONTEXT.md` for the word. If it is there, use it, and do not use a word it tells you to avoid.
- Search the repo for the idea. If it has a name already, use that one.
- If it is new, take the word from the client, or from the text a user reads on the screen. Never take it from [a Figma layer name](#name-not-from-figma). Add it to `CONTEXT.md` if it could be mistaken for something else.
- Say what the thing does in one sentence. If the sentence needs "and", split the thing first.
- Do not copy an odd name because it is nearby.

<a id="name-figma"></a>
## Figma names to refuse

These say how a thing was drawn. If a layer has one of them, treat it as having no name. Numbers at the end are the surest sign.

| Kind | Never use | Use instead |
|---|---|---|
| Names Figma gives by itself | `Frame 12`, `Group 4`, `Rectangle 7`, `Ellipse 2`, `Vector`, `Line 3`, `Union`, `Subtract`, `Mask group`, `Image 5` | What the user sees there: `SalesChart` |
| Names for a layout | `Row`, `Rows`, `Column`, `Data column`, `Stack`, `Auto layout`, `Container`, `Wrapper`, `Content`, `Left`, `Right`, `Top`, `Bottom` | Its role: `OrderList`, `OrderTotals` |
| Names for a component setting | `Component 1`, `Variant 2`, `Property 1`, `Default`, `State=Active`, `Type=Primary`, `Instance` | An enum in your own words: `ButtonEmphasis.high` |
| Names for a draft | `Copy`, `Final`, `New`, `v2`, `Screen 3`, `Home 1` | The page's purpose: `HomePage` |
| Sample text | `John Doe`, `Lorem ipsum`, `Title`, `Label`, a sample price | The field it stands for: `customerName` |

Words such as `Frame`, `Group` and `Line` are fine when the business uses them. In a video app a frame is a picture, and in a chat app a group is a set of people. Check `CONTEXT.md` first. Flutter already has a `DataColumn` and a `Container`, so those two would clash as well as mislead.

<a id="name-suffix-table"></a>
## Suffixes by layer

| What it is | Name it | Example |
|---|---|---|
| A thing the app knows, in the shape the server sends it | `…Model` | `DeliveryAddressModel` |
| A whole request or reply | `…RequestModel`, `…ResponseModel` | `LoginResponseModel` |
| Repository | `…Repository`, `…RepositoryImpl` | `OrdersRepository` |
| Wrapper around a package or device | `…Service`, `…ServiceImpl` | `PermissionService` |
| What a route builds | `…Page`, never `…Screen` | `OrdersPage` |
| One tab of a page | `…Tab` | `ProfileTab` |
| Notifier | The state it holds, with no suffix | `Orders`, which gives `ordersProvider` |
| A case of a sealed family | What happened, with no suffix | `PaymentRefused` |

<a id="name-verb-table"></a>
## One verb for each act

Two verbs for one act make a reader look for a difference. Pick from this list.

| Verb | Use it when | Not |
|---|---|---|
| `Get` | You read a value once, from anywhere | `Fetch`, `Load`, `Retrieve` |
| `Watch` | You return a `Stream` | `Listen`, `Subscribe` |
| `Search` | The user typed a query | `Query`, `Lookup` |
| `Create`, `Update`, `Delete` | A record on the server begins, changes or ends | `Make`, `Edit`, `Destroy` |
| `Add`, `Remove` | Something joins or leaves a list | `Insert`, `Drop` |
| `Save` | You store something on the device | `Store`, `Persist`, `Cache` |
| `Set` | You change one setting | `Change` |
| `Clear` | You empty something and keep the container | `Reset`, unless it goes back to a first value |
| `Is`, `Has`, `Can` | You return a bool | `Check` |
| `Request` | You ask the user or the system for a permission | `Ask` |

<a id="name-for-meaning"></a>
### DO name a thing for what it holds, does or returns.

Status: adopted · Checked by: `review`

A good name saves the reader from opening the file. A poor one sends them in, or worse, lets them guess. Try reading the call aloud. If you have to add "which means", put that part in the name.

**Good**

```dart
class DeliveryAddressesRepository { ... }  // what it holds
class SelectedProductView { ... }          // what it shows
void clearSelectedFilters() { ... }        // what it clears
```

**Bad**

```dart
class DeliveryRepository { ... }           // a delivery what?
class ShopProduct { ... }                  // which product?
void clearWork() { ... }                   // what is work?
```

<a id="name-domain-words"></a>
### DO use the business's own words, and one word for each idea.

Status: adopted · Checked by: `review`

Call a thing what the client and the users call it, and talk and code stay in step. Two words for one idea make a reader look for a difference that is not there. One word for two ideas hides a difference that is. Keep the words in `CONTEXT.md`, each with one meaning and the words to avoid.

**Good**

```dart
// CONTEXT.md
// **Cart**: the items a customer has picked and not yet paid for.
// _Avoid_: basket, bag.

final cartTotal = ref.watch(cartTotalProvider);
```

**Bad**

```dart
// Three words for one thing.
final cartTotal = ref.watch(basketTotalProvider);
final basketTotal = ref.watch(bagTotalProvider);
```

**Exceptions:** If the server uses another word, keep it in `fromJson` and name the field in your own word.

<a id="name-not-from-figma"></a>
### DON'T take a name from a Figma layer.

Status: adopted · Checked by: `review`

A designer names a layer to find it in a list, or does not name it at all. So the layer name tells you about the drawing and not about the business. Use Figma for how a thing looks and for the words the user reads on the screen. Take the name from `CONTEXT.md`, then from the code you have, then from the client. If a layer name is the only clue, [flag it and ask](agents.md).

**Good**

```dart
// Figma layer: "Data column 2". On screen: "Sales this month".
class MonthlySales extends StatelessWidget { ... }
```

**Bad**

```dart
class DataColumn2 extends StatelessWidget { ... }
class Frame12 extends StatelessWidget { ... }
final group4Rows = ref.watch(rowsProvider);
```

**Exceptions:** Design tokens and text styles that the designer named on purpose. A colour role may take the name of its Figma variable, so the two can be matched. If even that name means nothing in code, change it.

<a id="name-no-filler"></a>
### DON'T use filler words: `Data`, `Info`, `Manager`, `Helper`, `Util`, `Common`, `Custom`.

Status: adopted · Checked by: `review`

These words fit anything, so they say nothing. A vague name also invites more in: every stray function looks at home in a `Helper`. If you cannot find a better word, the class may be doing two jobs. Split it, and each half will have a name.

**Good**

```dart
class DeliveryAddressModel { ... }
extension DisplayDate on DateTime { ... }
abstract interface class ReceiptService {
  Future<Uint8List> download(String orderId);
}
```

**Bad**

```dart
class DeliveryInfoDataModel { ... }
class DateUtil { ... }
abstract class ReceiptManager {
  Future<Uint8List> getData(String id); // which data, whose id?
}
```

**Exceptions:** A word is not filler when it has one known meaning here, such as `ThemeData` in Flutter or "app info" for the version and build number.

<a id="name-layer-suffix"></a>
### DO end a class with the suffix for its layer.

Status: adopted · Checked by: `flutter_fast/invalid_repository_name` (partly), `flutter_fast/invalid_service_name` (partly)

The suffix tells you the layer, what the class may import, and which file it lives in. It lets an `OrdersRepository` and an `OrdersService` sit side by side with no doubt about which one talks to the server. [The table above](#name-suffix-table) has them all.

**Good**

```dart
OrderModel, OrdersService, OrdersServiceImpl,
OrdersRepository, OrdersRepositoryImpl, OrdersPage
```

**Bad**

```dart
Order, OrderDto, OrderFetcher,
IOrdersRepository, OrdersRepo, OrdersScreen
```

**Exceptions:** The cases of a sealed family take plain names, such as `PaymentRefused`.

<a id="name-verb-first"></a>
### DO start a repository method with a verb, and use one verb for one act.

Status: proposed · Checked by: `review`

A method does something, so its name is an order: `getStores()`, not `storeList()`. If `Get` and `Fetch` mean the same, a reader wonders what the second one adds. [The verb table](#name-verb-table) gives one verb for each act.

**Good**

```dart
getStores()
watchCart()              // returns a Stream
getCachedUser()
```

**Bad**

```dart
storeList()
fetchOrders()            // next to getStores()
cachedUserInfo()
```

**Exceptions:** When the business has its own verb, use it: `redeemCoupon()`.

<a id="name-true-or-false"></a>
### DO name a bool so it reads as true or false, and nothing else that way.

Status: adopted · Checked by: `review`

Start it with `is`, `has`, `can` or `should`, and an `if` reads as a sentence. State it in the positive, since `!isNotReady` takes two steps to read. The reverse matters as much: a name that sounds like a bool should be one.

**Good**

```dart
final bool isSelected;
final bool canSave;
final PriceChangeModel? pendingChange;
```

**Bad**

```dart
final bool selection;
final bool notReady;
final PriceChangeModel? wouldChange; // sounds like a bool
```

**Exceptions:** Match Flutter in a widget's parameters: `enabled`, `readOnly`, `autofocus`.

<a id="name-variables"></a>
### DO name a variable for the value in it.

Status: adopted · Checked by: `review`

Use the singular for one thing and the plural for many. In a loop, name the item for what it is, not for one of its fields. Name a callback for what happened, with `on`: `onSaved`, `onItemTap`. Do not use `item`, `data`, `result` or `temp` when a real word is at hand.

**Good**

```dart
for (final payment in monthlyPayments) {
  total += payment.amount;
}
final visibleDays = days.take(30);
```

**Bad**

```dart
for (final month in monthlyPayments) {
  total += month.amount;
}
final strippedDays = days.take(30); // days that were removed?
```

<a id="style-names"></a>
### DO write names in full words.

Status: adopted · Checked by: `review`

You write a name once and read it for years. A short form saves a second and costs every reader a guess. Treat `url`, `id` and `otp` as words: `imageUrl`, not `imageURL`. Check the spelling too, because a misspelt name cannot be found by search.

**Good**

```dart
final ordersRepository = ref.watch(ordersRepositoryProvider);
final String imageUrl;
```

**Bad**

```dart
final oRepo = ref.watch(ordersRepositoryProvider);
final String imageURL;
Future<bool> isConected();
```

**Exceptions:** Short names everyone knows, such as `i` for an index or `ref` in Riverpod.

<a id="name-widget-role"></a>
### DO name a widget for its role, not its layout.

Status: proposed · Checked by: `review`

A layout changes with the next design; the role stays. `_OrderSummary` is still right when the row becomes a card. See also [name-not-from-figma](#name-not-from-figma).

**Good**

```dart
class _OrderSummary extends StatelessWidget { ... }
class _OrderFilters extends StatelessWidget { ... }
```

**Bad**

```dart
class _TotalRow extends StatelessWidget { ... }
class _OrderFilterColumn extends StatelessWidget { ... }
```

**Exceptions:** A widget whose only job is layout, such as a grid that other screens fill.

<a id="name-no-prefix"></a>
### PREFER widget names without an app prefix.

Status: proposed · Checked by: `review`

Every class in the app belongs to the app, so `App` or the app's initials in front add nothing and push the useful word to the right. Search and code completion work better on `Button` than on a hundred names that start the same way.

**Good**

```dart
PrimaryButton, LabeledTextField, ProductCard
```

**Bad**

```dart
AppButton, MyShopInputField, MSCard
```

**Exceptions:** When the plain name clashes with a Flutter class, pick a role name. If a repo already uses a prefix throughout, keep it: one pattern in a repo beats two.

<a id="name-files-folders"></a>
### DO name a file for its class, and use the same folder names in every feature.

Status: adopted · Checked by: `review`

You should be able to guess the path from the class name. An agent does just that. When one feature uses `view` and the next uses `views`, both you and the agent will add to the wrong one.

**Good**

```text
features/orders/
  riverpod/orders_provider.dart
  view/orders_page.dart        // class OrdersPage
  widgets/order_card.dart      // class OrderCard
```

**Bad**

```text
features/orders/
  riverpods/provider.dart
  views/orders_screen.dart     // class OrdersPage
  widget/card.dart             // class OrderCard
```

**Exceptions:** A provider file takes the provider's name: `Orders` goes in `orders_provider.dart`.
