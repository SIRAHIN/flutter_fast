# First principles

What the rules rest on. When no rule fits, work from these. The classic principles come first, each with a page of its own. The seven ideas follow.

<a id="root-principles"></a>
## The base

Learn these three first. Most of the others follow from them.

- [**Separation of concerns**](separation-of-concerns.md): Think about one thing at a time, and give each thing its own home.
- [**Information hiding**](information-hiding.md): Put each decision that may change behind a door, and let one module hold the key.
- [**Cohesion and coupling**](cohesion-and-coupling.md): Keep together what changes together, and let the rest know little of each other.

<a id="built-principles"></a>
## Built on the base

Each page says which of the three it builds on. One stands apart: [YAGNI](yagni.md) keeps the rest from being used too much. The grouping is for learning. It is not the order in which people found them.

- [**Structured programming**](structured-programming.md): You should be able to understand a piece of code by reading it, top to bottom, where it stands.
- [**Liskov substitution**](liskov-substitution.md): If code works with a type, it must work with anything that claims to be that type.
- [**Class modifiers**](class-modifiers.md): Say who may extend, implement or add to a class, and let the compiler hold them to it.
- [**Open-closed for widgets**](open-closed.md): Let a screen add to a widget without anyone editing the widget.
- [**Interface segregation**](interface-segregation.md): Nobody should have to depend on methods they do not use.
- [**Dependency inversion**](dependency-inversion.md): The rule says what it needs, and the detail does the fitting in.
- [**Law of Demeter**](law-of-demeter.md): Ask the thing you hold. Do not reach through it to the things it holds.
- [**Tell, do not ask**](tell-dont-ask.md): Tell an object what you want done. Do not fetch its data and decide for it.
- [**Do not repeat yourself**](dry.md): Keep each piece of knowledge in one place. Code that only looks the same is not knowledge.
- [**You are not going to need it**](yagni.md): Build for the need you have. The one you imagine is usually wrong.
- [**Command-query separation**](command-query-separation.md): A method does something, or it answers something. Not both.
- [**Names**](names.md): Code is read far more than it is written, and it is read by its names.

<a id="principle-change"></a>
## 1. Put things that change for different reasons in different places

Most of the cost of software is changing it. A change is cheap when it stays in one place.

What follows from it:

- [DO split by feature first, and by layer inside each feature.](architecture.md#arch-layers)
- [DON'T import another feature's presentation code.](architecture.md#arch-no-cross-feature)
- [PREFER moving a service or a base class to `core` when a second feature needs it.](architecture.md#arch-core-on-second-use)
- [DO put business rules on the model or in the repository, not in a widget.](architecture.md#arch-rules-on-model)
- [DO check the shape of input in the form, and keep business rules on the model or in the repository.](architecture.md#arch-validate-in-ui)
- [PREFER plain values over request objects when calling a repository.](architecture.md#arch-plain-values)
- [PREFER passing a class its parts over extending one.](composition.md#comp-pass-parts)
- [DO split a repository by the data it owns, not by its size.](composition.md#comp-split-by-data)
- [DO keep logic out of services.](testing.md#test-thin-services)
- [PREFER a slot over a flag when the content differs.](composition.md#comp-slots)
- [PREFER design system widgets that know nothing of Riverpod.](ui.md#ui-plain-design-system)

<a id="principle-owner"></a>
## 2. Give each fact one owner

Two copies of a fact are a promise to keep them the same by hand. Sooner or later someone breaks it.

What follows from it:

- [DO give each fact one owner.](data.md#data-one-owner)
- [DO clean server data once, in the model's factory.](data.md#data-clean-once)
- [DO trust the server for facts it owns.](data.md#data-trust-server)
- [DO store raw values and format them only for display.](data.md#data-raw-values)
- [DO let navigation follow state at sign-in, sign-out and onboarding.](navigation.md#nav-follow-state)
- [DO take each colour, size and text style from the design system.](ui.md#ui-tokens)

<a id="principle-visible-failure"></a>
## 3. Show a failure to whoever can act on it

The user can act on "no connection". Only you can act on a null that should not be there. Hiding either one helps nobody.

What follows from it:

- [DO return a `Result` from every repository call that can fail.](errors.md#err-return-result)
- [DO give each expected refusal a case of its own.](errors.md#err-named-refusal)
- [DON'T turn a bug into an error message.](errors.md#err-bugs-are-not-failures)
- [DO keep `try`/`catch` in one guard.](errors.md#err-one-guard)
- [DON'T guard against a value that cannot occur.](data.md#data-no-impossible-guards)

<a id="principle-wrong-states"></a>
## 4. Make wrong states impossible to write

The compiler reads every line each time. No reviewer does.

What follows from it:

- [DO model separate outcomes with a sealed type or an enum.](data.md#data-sealed-outcomes)
- [DO let `AsyncValue` carry loading, data and error.](state.md#state-async-value)
- [DO say how a class may be used, with a class modifier.](composition.md#comp-class-modifiers)
- [DON'T override a method to throw "not supported".](composition.md#comp-no-unsupported)
- [DO give each look a name, not a set of flags.](composition.md#comp-name-the-looks)
- [DO take every route path and name from the `Routes` enum.](navigation.md#nav-route-enum)
- [DO turn a rule into a lint once a machine can check it.](workflow.md#flow-lint-over-prose)
- [DO write tests that fail when the code breaks.](testing.md#test-can-fail)

<a id="principle-lifetime"></a>
## 5. Let a thing live as long as its owner, and no longer

Too short, and someone holds an object that has been let go. Too long, and old state leaks into the next screen or the next user.

What follows from it:

- [DO keep a provider alive for as long as something holds its object.](state.md#state-lifetime-follows-owner)
- [DO keep form values, controllers and drags in the widget.](state.md#state-local-in-widget)
- [DO check `ref.mounted` after each `await` in a notifier.](state.md#state-check-mounted)
- [AVOID private global variables.](style.md#style-private-globals)

<a id="principle-pay"></a>
## 6. Make every extra part pay for itself

Each layer, option, guard and comment costs every later reader some time. Keep it when it saves more than that.

What follows from it:
- [AVOID adding a layer, option or parameter that nobody needs yet.](architecture.md#arch-unneeded-options)
- [DO keep a base class to one job that every child uses.](composition.md#comp-tiny-base)
- [DON'T extend a class to borrow a helper method.](composition.md#comp-no-helper-parent)
- [DO delete unused code in the same change that makes it unused.](style.md#style-delete-unused)
- [DO write a comment only for what the code cannot say.](style.md#style-comment-why)
- [PREFER hiding a package behind a service of your own.](architecture.md#arch-wrap-packages)
- [PREFER moving a widget to core when a second feature needs it.](ui.md#ui-share-on-second-use)

<a id="principle-names"></a>
## 7. Let the name tell the reader what is there

People and agents both choose which file to open by its name, and both copy the names they find. A clear name saves a trip. A vague one spreads.

What follows from it:

- [DO name a thing for what it holds, does or returns.](naming.md#name-for-meaning)
- [DO use the business's own words, and one word for each idea.](naming.md#name-domain-words)
- [DON'T use filler words: `Data`, `Info`, `Manager`, `Helper`, `Util`, `Common`, `Custom`.](naming.md#name-no-filler)
- [DO end a class with the suffix for its layer.](naming.md#name-layer-suffix)
- [DO name a bool so it reads as true or false, and nothing else that way.](naming.md#name-true-or-false)
- [DO name a file for its class, and use the same folder names in every feature.](naming.md#name-files-folders)

<a id="principle-conflicts"></a>
## When two principles pull apart

Principles 1 and 6 often disagree. Separation adds parts, and every part must pay. To settle it, ask what change you expect, and how much each choice would cost on the day it comes. If you cannot name the change, take the choice with fewer parts.

The clearest case is the use case that only forwards. By principle 6 alone it should go, and [Flutter's guide](https://docs.flutter.dev/app-architecture/recommendations) says use cases "add unnecessary overhead" in most apps. This guide agrees and leaves out the use case, the entity and the mapper. A rule goes on the model or in the repository, and a job that needs two repositories runs in a notifier. See [why this guide has no use case layer](yagni.md#yagni-no-use-cases).
