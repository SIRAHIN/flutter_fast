---
name: flutter-expart-feature-fast
description: Architecture and code rules for Flutter apps that use Riverpod, go_router and feature-first clean architecture. Use when writing, reviewing or refactoring Dart code in such an app, when adding a feature, repository, service, model, provider, route or widget, when naming something, when deciding where code belongs or how two screens share data, or when a comment or AGENTS.md cites a rule id such as arch-one-path.
license: MIT
---

# Flutter Engineering Guide

101 rules, each with an id, a reason, and good and bad samples.

## How to use it

1. Read [references/agents.md](references/agents.md) once per task. It says when
   to follow a rule and when to stop and ask.
2. If the project has its own `AGENTS.md`, `CLAUDE.md` or `CONTEXT.md`, read
   that too. Where it differs from this guide, the project wins.
3. Open only the pages your task needs, from the table below. A review or a
   refactor of code that exists needs every page: start with
   [references/review.md](references/review.md).
4. Cite the rule id when you follow a rule that a reader may question, and in
   each review comment.

To find a rule by its id, search for the id in `references/`:

```sh
grep -rn -A 40 'id="arch-one-path"' references/
```

## Which page to open

| You are | Read |
|---|---|
| Reviewing or refactoring code that exists | [review.md](references/review.md), then every page |
| Deciding where code goes, or starting a feature | [architecture.md](references/architecture.md) |
| Calling one class from another, returning data from a provider, or sharing data between screens | [layers.md](references/layers.md) |
| Adding a model, or parsing server data | [data.md](references/data.md) |
| Writing a provider or a notifier | [state.md](references/state.md) |
| Handling a failure or a refusal | [errors.md](references/errors.md) |
| Building a widget, or using colours, sizes and text styles | [ui.md](references/ui.md) |
| Adding a route, or changing sign-in or start-up | [navigation.md](references/navigation.md) |
| Naming anything, or working from a Figma file | [naming.md](references/naming.md) |
| Reaching for a base class, a mixin, a flag or a generic | [composition.md](references/composition.md) |
| Writing comments or imports | [style.md](references/style.md) |
| Writing or changing a test, or fixing a bug | [testing.md](references/testing.md) |
| Writing commits or a pull request | [workflow.md](references/workflow.md) |
| Facing a case that no rule covers | [principles.md](references/principles.md) |

`principles.md` links to a page for each principle, such as separation of
concerns and information hiding. Open those only to explain or weigh a choice.

## What a status means

- **adopted**: follow it.
- **proposed**: follow it for small choices. Ask first if it changes the design.

`Checked by` names the lint that catches a break. Those lints are in
[flutter_fast](https://github.com/SIRAHIN/flutter_fast/tree/main/packages/flutter_fast),
which ships from the guide's repository under the same version. `(partly)` after
a lint means it catches some breaks and you must check for the rest. `review`
means that no lint does, so check it yourself.

## Contribute what you learn

When a person corrects your work, or a rule fits badly, note it as
[references/contribute.md](references/contribute.md) says. At most once a week,
offer the person to contribute a lesson to the guide. Read that page before you
write anything to share: nothing about the project's business or data may get
out, and only the person submits.

## Setting up a project

When the user asks to add these rules to a project, use
[assets/AGENTS.md](assets/AGENTS.md), the short form of the guide. If the project
has no `AGENTS.md`, copy it to the root. If it has one, show the user what you
would add and keep their text.
