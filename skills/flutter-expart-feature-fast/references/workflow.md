# Workflow

Commits, lints and generated files. For tests, see [Testing](testing.md).

<a id="flow-small-prs"></a>
### DO keep each commit and PR to one purpose.

Status: adopted · Checked by: `review`

A reviewer can hold one idea at a time. A change with one purpose can also be undone without losing something else.

**Good**

```text
fix: refuse a duplicate address label
```

**Bad**

```text
fix address label, update theme, bump packages
```

<a id="flow-lint-over-prose"></a>
### DO turn a rule into a lint once a machine can check it.

Status: adopted · Checked by: `review`

People forget, and reviewers get tired. A lint says the same thing every time, and it saves the review for questions that need thought.

**Good**

```yaml
# analysis_options.yaml
plugins:
  flutter_fast:
    git:
      url: https://github.com/SIRAHIN/flutter_fast.git
      ref: v0.1.0 # the guide version this project follows
      path: packages/flutter_fast
```

**Trade-off:** A lint that does not run is worse than none, because you think you are covered. Test each lint against a file that breaks it.

<a id="flow-generated-out-of-git"></a>
### PREFER keeping generated files out of git.

Status: proposed · Checked by: `.gitignore`

Generated code has an owner already: the source it came from. A committed copy brings merge conflicts and can be out of date.

**Good**

```text
# .gitignore
*.g.dart
*.freezed.dart
```

**Exceptions:** Files a fresh checkout cannot make with one command, such as Pigeon output in a plugin.
