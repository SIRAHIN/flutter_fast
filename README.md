# Flutter Engineering Guide

101 rules for building Flutter apps with Riverpod, go_router and feature-first
clean architecture. Each rule has an id, a reason, and nearly all have good and
bad samples. People and coding agents read the same text.

This guide is based on the
[Flutter Engineering Guide](https://github.com/momshaddinury/flutter-engineering-guide)
by Momshad Dinury (MIT). It keeps that guide's rules, ids, format, tools and
lints. It changes one thing: how the folders are laid out.

## The architecture: feature-first

The original splits `lib/src` by layer first (`domain`, `data`, `presentation`)
and by feature only inside presentation. This guide splits by feature first, and
keeps it simple: a feature has two layers and no `domain`.

```text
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

- A request goes widget, notifier, repository, service. There is no use case,
  entity or mapper. A model is the one type a feature uses for a thing.
- Business rules go on the model or in the repository. A job that needs two
  repositories runs in the notifier.
- Another feature's repository contract and models are open to use. Its
  presentation code is closed.
- A service moves to `core/data` when a second feature needs it.

The cost of dropping the use case layer is written down in
[why this guide has no use case layer](skills/flutter-expart-feature-fast/references/yagni.md#yagni-no-use-cases).
Fifteen rules about entities, mappers and use cases are removed, and two are
added: `arch-core-on-second-use` and `arch-rules-on-model`. All other ids are
unchanged. [CHANGELOG.md](CHANGELOG.md) lists each one.

## See the rules in code

The lints in this repo ([flutter_fast](packages/flutter_fast)) check the
rules a machine can check, against the feature-first paths.

Some rules end with a **See it in flutter_template** link. That is the
[original author's reference app](https://github.com/momshaddinury/flutter_template).
It is layer-first and uses use cases, so read those links for the code of a rule
and not for the folders.

## Add it to your project

**As a skill.** An agent then opens the page it needs, when it needs it. This
works in Claude Code, Cursor, Codex, GitHub Copilot, Gemini CLI and
[others](https://github.com/vercel-labs/skills/blob/main/docs/agents.md).

```sh
npx skills add SIRAHIN/flutter_fast
```

**As a skill, with the short rules in `AGENTS.md`.** An agent reads `AGENTS.md`
at the start of every session, so it knows the rules before it looks anything up.
Run this from the root of your project:

```sh
curl -fsSL https://raw.githubusercontent.com/SIRAHIN/flutter_fast/main/install.sh | bash
```

Run it again to update. It writes between two marker lines in `AGENTS.md` and
leaves the rest of the file alone.

**As a Claude Code plugin.** In a session, run:

```text
/plugin install flutter-expart-feature-fast --marketplace SIRAHIN/flutter_fast
```

**As a Gemini CLI extension.**

```sh
gemini extensions install https://github.com/SIRAHIN/flutter_fast
```

**By hand.** Copy
[AGENTS.md](skills/flutter-expart-feature-fast/assets/AGENTS.md) to the root of
your project. Claude Code reads it when the project has no `CLAUDE.md`. If it has
one, add the line `@AGENTS.md` to it.

### Pin a version

The commands above install the latest rules. To stay on one version until you
choose to move, name its tag:

```sh
npx skills add SIRAHIN/flutter_fast@v0.1.0
```

```sh
curl -fsSL https://raw.githubusercontent.com/SIRAHIN/flutter_fast/v0.1.0/install.sh | bash -s -- . v0.1.0
```

[CHANGELOG.md](CHANGELOG.md) lists what each version changed.

## Read it

Start with [first principles](skills/flutter-expart-feature-fast/references/principles.md)
for the reasons, or go to the page you need:

| Page | What it covers |
|---|---|
| [For agents](skills/flutter-expart-feature-fast/references/agents.md) | When to follow a rule, and when to stop and ask |
| [Reviewing an existing app](skills/flutter-expart-feature-fast/references/review.md) | How to review or refactor code that exists: facts first, then every rule |
| [Contribute a lesson](skills/flutter-expart-feature-fast/references/contribute.md) | How to share what a project taught you, and keep the project out of it |
| [Architecture](skills/flutter-expart-feature-fast/references/architecture.md) | Where code lives, and which way it may call |
| [Layers](skills/flutter-expart-feature-fast/references/layers.md) | Who may call whom, and what may cross each border |
| [Composition](skills/flutter-expart-feature-fast/references/composition.md) | Inheritance, mixins, slots and class modifiers |
| [State](skills/flutter-expart-feature-fast/references/state.md) | Riverpod providers, lifetimes and notifiers |
| [Errors](skills/flutter-expart-feature-fast/references/errors.md) | `Result`, refusals, and bugs |
| [Data](skills/flutter-expart-feature-fast/references/data.md) | Models, parsing and outcomes |
| [Navigation](skills/flutter-expart-feature-fast/references/navigation.md) | Routes, sign-in and start-up |
| [Widgets](skills/flutter-expart-feature-fast/references/ui.md) | Screens and the design system |
| [Naming](skills/flutter-expart-feature-fast/references/naming.md) | Suffixes, verbs, and Figma names to refuse |
| [Style](skills/flutter-expart-feature-fast/references/style.md) | Comments and imports |
| [Testing](skills/flutter-expart-feature-fast/references/testing.md) | Which test to write, and what makes one worth keeping |
| [Workflow](skills/flutter-expart-feature-fast/references/workflow.md) | Commits, lints and generated files |

The site has the same text with search. To build it, you need Dart:

```sh
dart run tool/guide.dart
```

Then open `build/site/index.html`. The build also writes `llms.txt` and
`llms-full.txt`, for agents that read the site.

## Contribute from your project

You can improve this guide without opening a pull request. When a project
teaches you something, [fill in an issue](https://github.com/SIRAHIN/flutter_fast/issues/new?template=share-a-lesson.yml).
If it holds up, the author commits it in your name, which makes you a
contributor.

Your coding agent can help. With the skill installed, it notes lessons in
`.flutter-guide/`, a folder that git ignores, and offers to share one at most
once a week. It writes the lesson new, with a made-up shop example. A script on
your computer looks for names and data from your project. You read the text and
submit it yourself. To stop the offers, add the line `Guide lessons: off` to your
`AGENTS.md`. [Contribute a lesson](skills/flutter-expart-feature-fast/references/contribute.md)
has the details, and says what the script cannot catch.

## Change it

[CONTRIBUTING.md](CONTRIBUTING.md) says how to question a rule, propose one or fix
one.

Edit the Markdown in `skills/flutter-expart-feature-fast/references/`. There is no
second copy. [AGENTS.md](AGENTS.md) has the format of a rule. The command above
also checks the guide: it fails on a broken link, a repeated id, or an id in the
short rules that the guide does not have.

## Credit and licence

Based on the [Flutter Engineering Guide](https://github.com/momshaddinury/flutter-engineering-guide)
by Momshad Dinury. MIT licence: see [LICENSE](LICENSE), which keeps the original
copyright notice. Add your own copyright line under it.
