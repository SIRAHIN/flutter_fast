# Flutter rules

Rules for coding agents and people in this repo. Flutter, Riverpod 3 with code
generation, go_router, feature-first clean architecture.

The ids in brackets point to the Flutter Engineering Guide, which gives the
reason for each rule, with good and bad samples. If the
`flutter-expart-feature-fast` skill is installed, search its `references` folder
for the id. If not, read https://github.com/SIRAHIN/flutter_fast.

If this file and the code disagree, follow this file in new code and say so in
the PR. Do not rewrite old code that your task does not touch.

## Before you act

Do what these rules make clear. Flag what they do not, and wait for a person to
decide. A rule covers the case it describes, not a case that only looks like it.
Never pick the likely answer and carry on.

Stop and ask before you:

- add a model that overlaps one that exists, or merge two
- start a new feature, split one, or move code between a feature and `core`
- add a layer, base class, mixin, generic or package
- break a rule, or use an exception the rule does not list
- choose between two rules, or between a rule and the code around it
- decide how two screens share data, or add to `application_state/`
- guess what the server sends, or what null means
- write a business rule that is not in the task, the design or `CONTEXT.md`
- name a thing the business has no word for yet, or whose only name is a Figma
  layer
- change code outside the task, delete something you did not add, or change a
  public contract

Do not ask when a rule, the code, the API contract, a document or the design
answers it, when it is in `agent/state/decisions.md`, or when it is small and
easy to undo.

State the result of a test, a lint or a build only with who ran it, on which
commit, and when. Run a single failure once more before you report it.

To review or refactor code that exists, follow the guide's page on reviewing
an existing app: facts before code, shared code first, one row for every rule.

Ask everything in one message, before you write code if you can. For each:

1. **Question:** one sentence.
2. **What I found:** the files and rule ids that bear on it.
3. **Options:** two or three, each with its cost.
4. **I recommend:** one, with the reason.

Say which work waits on the answer, and carry on with the rest. No answer is
not a yes: leave that part undone and say so. Write each decision in
`agent/state/decisions.md`, with the date and reason. When you finish, list the
close calls you made and what is still open.

## Lessons for the guide

When a person corrects your work, or a rule fits badly, note it in
`.flutter-guide/lessons.md`, which git must ignore. At the end of a task, at most
once a week, offer the person to contribute one to the guide as an issue. Follow
`references/contribute.md` in the skill: write it new with a made-up shop
example, run its check, and let the person read and submit it. Never submit it
yourself. Never share the project's names, code, data or business rules. If the
skill is not installed, or this file says `Guide lessons: off`, do none of this.

## Commands

```sh
dart run build_runner build --delete-conflicting-outputs
dart format .
flutter analyze
flutter test
```

Run all four before you call a task done. Report any that fail.

## Layout

```
lib/src/
  core/
    di/            wiring: names every type
    base/          logging, Result, base types
    data/          Repository base class, failures, services that several features use
    presentation/  design system, router, application_state, shared widgets
  features/<feature>/
    data/          models, repositories (contract and Impl), services
    presentation/  one folder per screen: riverpod/, view/, widgets/
```

A feature has two layers, `data` and `presentation`. There is no `domain`, no
entity, no mapper and no use case.

## Architecture

- Split by feature first, and by layer inside each feature. Code that serves
  one feature lives in that feature. [arch-layers]
- Send each request one way: widget, notifier, repository, service. A widget
  never calls a repository or service. A notifier never calls a service.
  [arch-one-path]
- Another feature's repository contract and models may be used. Never import
  another feature's presentation code. [arch-no-cross-feature]
- Move a service or base class to `core` when a second feature needs it, not
  before. [arch-core-on-second-use]
- Put business rules on the model or in the repository, not in widgets or
  notifiers. If a rule would still hold with a different screen, it is a
  business rule. [arch-rules-on-model]
- Check the shape of input (required, email format, matching passwords) in a
  form validator that extends `Validation<T>`. Keep business facts such as a
  minimum age, an order limit or a refund window on the model or in the
  repository. The validator reads them and the repository enforces them. A login
  form checks only that fields are filled. [arch-validate-in-ui]
- Pass named plain values to a repository, not request models.
  [arch-plain-values]
- Hide each package behind a service in `features/<f>/data/services/` (or
  `core/data/` when several features use it). Exception: a package that is a
  widget with its own controller. [arch-wrap-packages]
- Do not add options, parameters or layers for a need that does not exist yet.
  [arch-unneeded-options]

## Who may call whom

1. **A component may depend only on the layer directly below its own**, and may
   combine several components of that layer. It must not skip a layer.
2. **A component must not depend on another component of its own layer.** This
   covers services, repositories and feature providers. When two must be
   combined, the layer above combines them.

One exception: any provider may watch application state (session, router, theme,
language). Application state must not watch a feature provider.

| Caller | May call |
|---|---|
| Widget | its own screen's notifier, application state |
| Feature notifier | repositories (several, any feature's), application state |
| Application state | repositories (several), other application state one way |
| Repository | services (several) |
| Service | nothing in the app |

- Anything not in the table is forbidden. `core/di` and the router may name
  every type and import any feature.
- A service type or package type must never leave the data layer. Only a
  repository may use a service. Models may go up to a widget, and data never
  imports presentation. [layer-service-types-stay]
- Services never call services. When a job needs two, the repository calls both.
  [layer-services-apart]
- Repositories never call repositories. When a job needs two, the notifier calls
  both. [layer-repositories-apart]
- A feature notifier never reads, watches or calls another feature notifier,
  even in the same feature. Merge them, pass the value in from the widget, or
  keep the fact in a repository. [layer-notifiers-apart]
- `application_state/` holds only what the app needs with no screen watching:
  session, router, theme, language. Keep it alive. It never reads a feature's
  provider. [layer-app-state-outlives-screen]
- A feature provider serves one screen and auto-disposes. A form of several
  steps with one submit counts as one screen. [layer-feature-provider-one-screen]
- When two screens need the same data, do not share a notifier. If the data
  cannot change while both are open, each screen loads it. If it can, the
  repository has a stream: a stream of the value when
  both show the same value, or a stream that only signals a change when they
  show different parts. Start listening before you send the first value.
  [layer-share-through-repository]

## Principles

When no rule here fits, use these. The guide has a page on each. The first three
are the base, and most of the others follow from them.

- Give each concern its own home: looks, screen state, rules, storage. Changing
  how something looks must not touch how it is saved. [arch-layers]
- Hide each decision that may change inside one module.
- Keep together what changes together. Pass only what is needed.
- Write code that can be read top to bottom on its own. Return early for the odd
  cases. Do not rely on an earlier call the reader cannot see.
  [read-odd-cases-first] [read-no-hidden-order]
- Whatever extends or implements a type keeps its promises. If it can fail, the
  interface says so. [sub-keep-promises]
- Let a screen add to a widget without editing the widget.
- Give a screen flat values. Walk nested models once, in the provider's
  `build`, and do not store the result twice. [state-flat-for-screen]
- Tell the object that owns the data what you want, and let it decide. Do not
  read its fields, decide, and write back. Reading to show is fine.
  [tell-the-owner]
- Search before you create: look for the idea in `core/presentation/widgets` and
  in the models and repositories, and say in the PR what you found. [dry-search-first]
- Build only what a caller needs today. For each new option, interface or flag,
  name that caller in the PR. [yagni-wait-for-need]
- A method does something or answers something, not both. Getters, `build` and
  anything named `get`, `is`, `has` or `can` change nothing.
  [cqs-no-hidden-write]
- A business fact has one home from the start. For code that is only alike, wait
  for the third copy, and merge only if all of them change for the same reason.
  [dry-same-reason]

## Inheritance, mixins and composition

To share code, take the first row that fits and stop. Inheritance is last on
purpose.

| You need | Use |
|---|---|
| A sum or check that needs only its inputs | A method on the model, or a small value class |
| Another object to do some work | A constructor parameter |
| One widget frame, different content | A slot: `Widget`, `List<Widget>` or a builder |
| One widget, a few fixed looks | Named constructors or an enum |
| A fixed set of cases | `sealed` class, or an enum if no case holds data |
| A contract another layer fulfils | `abstract interface class`, no code in it |
| The same start-up and clean-up in several `State` classes | `mixin ... on State` |
| The same guarded steps in every child, all of them used | A small `abstract base class` |

If no row fits, write the code twice and wait for the third case.

- Never extend a class to borrow a helper or share fields. [comp-no-helper-parent]
- Keep a base class to one job, one level deep. If one child does not use a
  member, move that member out. [comp-tiny-base]
- A repository contract does not extend the base class that holds the guards.
  The implementation does. [comp-plain-contract]
- Never override a method to throw "not supported" or to do nothing. Split the
  interface. [comp-no-unsupported]
- A mixin adds one ability that needs the class's own state or lifecycle.
  [comp-mixin-ability]
- Pass content in through a slot, not a flag plus callbacks. Open only the part
  that changes. [comp-slots]
- One optional parameter with a default is fine. At the second flag that changes
  the look, use named constructors or an enum. [comp-name-the-looks]
- Mark leaves `final`, closed families `sealed`, contracts `abstract interface`.
  Leave a class open only if a test must replace it and it has no interface.
  [comp-class-modifiers]
- Split a repository when its methods do not share data, not when it is long.
  Do not add an interface for each caller. [comp-split-by-data]

## Names

Before you name something: look in `CONTEXT.md`, then search the repo for a name
it already has. Use that. If the idea is new, take the word from the
client, or from the text a user reads on the screen. If you need "and" to
describe it, split it first.

| What | Name |
|---|---|
| Thing the app knows | `OrderModel` |
| Whole request or reply | `LoginRequestModel`, `LoginResponseModel` |
| Repository, service | `OrdersRepository` and `OrdersRepositoryImpl`, `PermissionService` |
| Repository method | verb first: `getOrders()` |
| Route, tab | `OrdersPage` (never `Screen`), `ProfileTab` |
| Notifier | the state it holds: `Orders`, giving `ordersProvider` |
| Case of a sealed family | what happened: `PaymentRefused` |

- Verbs: `Get` reads once, `Watch` returns a stream, `Search` takes a query,
  `Create`/`Update`/`Delete` change a server record, `Add`/`Remove` change a
  list, `Save` stores on the device, `Set` changes one setting. Never `Fetch`.
  A verb the business uses, such as `Redeem`, wins. [name-verb-first]
- One word for each idea, and it is the business's word. [name-domain-words]
- Never take a name from a Figma layer or frame. Figma shows how a thing looks,
  not what it is called. Refuse `Frame 12`, `Group 4`, `Rectangle`, `Vector`,
  `Component 1`, `Variant`, `Property 1`, `Auto layout`, `Row`, `Rows`,
  `Data column`, `Container`, `Wrapper`, `Content`, `Copy`, `Final`, and sample
  text. Exception: design tokens and text styles the designer named on purpose.
  If a layer name is the only clue, ask. [name-not-from-figma]
- Say what the thing holds, does or returns. [name-for-meaning]
- No `Data`, `Info`, `Manager`, `Helper`, `Util`, `Common` or `Custom`.
  [name-no-filler]
- Bools start with `is`, `has`, `can` or `should`, in the positive. Nothing else
  may sound like a bool. [name-true-or-false]
- Singular for one, plural for many, `on...` for callbacks. [name-variables]
- Full words, spelt right: `repository`, not `repo`; `imageUrl`, not
  `imageURL`. [style-names]
- Name a widget for its role, never `Row`, `Column` or `Stack`.
  [name-widget-role]
- No `App` prefix, unless the repo already uses one throughout.
  [name-no-prefix]
- The file name matches the class. Feature folders are `riverpod`, `view` and
  `widgets`, unless the repo already uses another set throughout.
  [name-files-folders]
- Do not copy an odd name because it is nearby.

## State and wiring

- Write every provider with `@riverpod`. No manual providers, no service
  locator. [state-generated-providers]
- Lifetimes: services and repositories stay alive
  (`@Riverpod(keepAlive: true)`). Feature providers auto-dispose.
  [state-lifetime-follows-owner]
- Use `ref.watch` inside a provider or widget `build`, `ref.read` only in
  callbacks, and `ref.listen` for toasts and dialogs. [state-watch-to-wire]
- Use `AsyncValue` for loading, data and error. No status enums or
  `isLoading` fields. A plain read returns `AsyncValue` of a model.
  [state-async-value]
- When a screen has several good results, stages of loading, or refusals it
  draws as content, return `AsyncValue` of a sealed state class. Give the class
  only those cases, never a loading or error case. If no case holds data, use
  an enum. A failed request stays in `AsyncError`. [state-class-for-variations]
- Keep form values, controllers and drags in the widget. [state-local-in-widget]
- Never write data in a provider's `build`. [state-no-write-in-build]
- Check `ref.mounted` after each `await` in a notifier. [state-check-mounted]
- Reset repositories that hold a user's data when the session ends.

## Errors

- A repository call that can fail returns `Result<T, BusinessFailure>`. A call
  that cannot fail returns its plain value. [err-return-result]
- Only the `asyncGuard` and `syncGuard` helpers hold `try`/`catch`.
  [err-one-guard]
- Give an expected refusal its own sealed case. Do not throw it.
  [err-named-refusal]
- A Dart `Error` is a bug: report it, and rethrow it in debug. Never show it as
  a normal failure. [err-bugs-are-not-failures]
- A provider that only fetches throws the failure, so it reaches `AsyncError`.
  [err-throw-in-fetch-provider]

## Data

- A model is the one type a feature uses for a thing: the repository returns
  it, the notifier holds it and the widget draws it. Build it from raw data
  with `fromJson`. Before you add one, search by idea and by field name, and
  ask if yours would overlap. [data-model-for-raw]
- Write a model only for raw data: JSON, stored data or bytes. A typed service
  value is returned as it is. [data-model-for-raw]
- Clean server data once, in the model's factory. [data-clean-once]
- Give each fact one owner, and derive the rest. [data-one-owner]
- Use sealed types or enums for separate outcomes, and switch over every case.
  [data-sealed-outcomes]
- Store raw values (`DateTime`, `Duration`). Format them in the widget.
  [data-raw-values]
- Check required fields in `fromJson`, then trust them. No `?? ''` for a value
  that cannot be null. [data-no-impossible-guards]
- On an unknown enum value, fail, unless there is a safe choice such as least
  access. [data-unknown-enum]
- Let the server decide payment, access and cart state. [data-trust-server]

## Navigation and UI

- Sign-in, sign-out and onboarding change state; the redirect gate moves the
  user. Pages do not push routes for these. [nav-follow-state]
- Take paths and names from the `Routes` enum, and put ids in the path.
  [nav-route-enum] [nav-id-in-path]
- Do not make app start wait on the network. [nav-start-without-network]
- Write widget classes, not methods that return widgets. [ui-widget-classes]
- Name a value before the widget tree when it takes more than one step to work
  out. A single call can stay in the tree. [ui-name-before-tree]
- Take colours, sizes and text styles from the design system. No literals.
  [ui-tokens]
- Design system widgets take values and callbacks, and do not use Riverpod.
  [ui-plain-design-system]
- Move a widget to `core/presentation/widgets` when a second feature needs it.
  [ui-share-on-second-use]

## Tests

- Write the failing test first. For a bug, reproduce it in a test before you fix
  it. If you cannot, say so in the PR. [test-fail-first]
- Each test must be able to fail. Break the code once to check.
  [test-can-fail]
- Change the tests in the same PR as each repository, notifier or model you
  change. [test-with-the-change]
- Test what the code promises, not which methods it calls. Use a hand-written
  fake that keeps state, not a mock with `verify`. [test-fakes]
- Pass in the clock, new ids and random numbers. Never call `DateTime.now()` in a
  rule. [test-seams]
- Keep logic out of services. [test-thin-services]
- Use the cheapest test that can catch the bug: [test-cheapest]

| You changed | Test |
|---|---|
| Model | Unit, with no fakes |
| Provider, notifier | Loading, data and error, with a fake repository. Set `retry: (_, _) => null` to test a failure. [test-provider-states] |
| Repository | Rules, parsing and failures, with a fake service [test-repository] |
| Widget | Only if it has logic of its own. Do not check a position or a size unless the layout is the promise. [test-widget-logic] |
| Service | On recorded responses with no personal data, each with where and when it was recorded, or not at all [test-service-recorded] |
| Critical journey | End to end, only a handful [test-few-journeys] |

- Do not add a test to raise a coverage number. [test-coverage]

## Style and PRs

- Comment only on what the code cannot say: `// WHY: ...`. No history.
  [style-comment-why]
- Use relative imports inside `src`. [style-relative-imports]
- Use `part` only for generated files. Give each class you write a file with
  its own imports. [style-part-generated-only]
- Delete code your change leaves unused. [style-delete-unused]
- One purpose per commit and PR. [flow-small-prs]
- Do not commit `*.g.dart` or `*.freezed.dart`. [flow-generated-out-of-git]
- Never log or commit tokens, keys or push tokens.
