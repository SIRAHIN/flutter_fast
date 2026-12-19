# Changelog

Projects cite rules by id, so the version number says what may happen to an id.

Until 1.0, a new minor version (0.1 to 0.2) may remove a rule or change what it asks. A patch version (0.1.0 to 0.1.1) only fixes words, samples or tools. From 1.0 on, removing a rule or reversing it needs a new major version, and a new rule needs a minor one.

List each change under Added, Changed, Removed or Adopted (a proposed rule that the owner has accepted), and name the rule id.

## 0.1.0 - 2026-12-19

First version of this feature-first edition. It is based on upstream version 0.5.0 of the Flutter Engineering Guide by Momshad Dinury (MIT). The version number starts again here.

### Added

- `arch-core-on-second-use` (proposed): move a service or a base class to `core` when a second feature needs it.
- `arch-rules-on-model` (adopted): put business rules on the model or in the repository, not in a widget.
- `yagni-no-use-cases`, a section that says why this guide has no use case layer and when to add one.
- The layout of a project is now `lib/src/core/{di,base,data,presentation}` and `lib/src/features/<feature>/{data,presentation}`. There is no `domain` folder, entity, mapper or use case.

### Changed

- The project is named `flutter-expart-feature-fast`, and the lint package `flutter_guardian` is now `flutter_fast`. Rule ids do not change, but the cites in `Checked by` read `flutter_fast/<lint>`.
- `arch-layers`: split by feature first, and by layer inside each feature.
- `arch-no-cross-feature`: another feature's repository contract and models may be used. Its presentation code may not.
- `arch-plain-values`: plain values when calling a repository, not a use case.
- `arch-validate-in-ui`: business rules stay on the model or in the repository.
- `data-model-for-raw`, `data-clean-once`, `data-no-impossible-guards`: a model is the one type a feature uses, and it is built with `fromJson`.
- `layer-repositories-apart`: when a job needs two repositories, the notifier calls both.
- `layers-imports`: a new table of what a file may import.
- `flutter_fast`: `invalid_layer_import` now forbids data importing presentation, and presentation importing a service. `cross_feature_import` forbids importing another feature's presentation layer. `cross_service_import` tells services apart by their feature. The path-based lints follow the new folders. Their paths changed from `presentation/core/...` to `core/presentation/...`.
- The short `AGENTS.md`, the samples on every page and the naming table follow the new layout.

### Removed

- `arch-domain-owns-contract`, `arch-always-use-case`, `arch-rules-in-domain`, `arch-one-class-per-use-case`.
- `entity-shape-from-business`, `entity-search-first`, `entity-own-file`, `entity-merge-same-thing`.
- `data-separate-models`, `data-mapper-builds-entity`, `data-mapper-combines`.
- `state-use-case-auto-dispose`, `layer-models-stay-in-data`, `layer-use-cases-apart`, `layer-ui-model-in-provider`.
- The `invalid_use_case_name` lint.

### Kept as it was

The 99 other upstream rules keep their ids. The history of upstream versions 0.1.0 to 0.5.0 is in the [original repository](https://github.com/momshaddinury/flutter-engineering-guide/blob/main/CHANGELOG.md).

