# flutter_fast

The lints that check the [Flutter Engineering Guide](https://sirahin.github.io/flutter_fast/).
It is a native Dart analyzer plugin, so the warnings show in the editor and in
`dart analyze`.

The package ships from the guide's repository under the guide's version. A rule
and its lint change in one pull request, and a test fails when they disagree.

## Use it

You need Dart 3.10 or later. Add the plugin to `analysis_options.yaml`, not to
`pubspec.yaml`, and pin the guide version your project follows:

```yaml
plugins:
  flutter_fast:
    git:
      url: https://github.com/SIRAHIN/flutter_fast.git
      ref: v0.1.0
      path: packages/flutter_fast
```

Then restart the analysis server and run:

```sh
dart analyze
```

The lints find each layer by its path, so the project must use the guide's
feature-first layout under `lib/src/`: `features/<feature>/{data,presentation}/`
and `core/{di,base,data,presentation}/`.

## Which lint checks which rule

[`lib/src/guide_rules.dart`](lib/src/guide_rules.dart) is the one list. `partly`
means the lint catches some breaks of the rule and review must find the rest.

| Lint | Guide rule |
|---|---|
| `invalid_layer_import` | `arch-layers` (partly), `layer-service-types-stay` (partly) |
| `cross_feature_import` | `arch-no-cross-feature` |
| `cross_service_import` | `layer-services-apart` |
| `invalid_di_lifetime` | `state-lifetime-follows-owner` |
| `invalid_repository_name`, `invalid_service_name` | `name-layer-suffix` (partly) |
| `hardcoded_route` | `nav-route-enum` |
| `direct_dio_call` | `arch-wrap-packages` (partly: Dio only) |
| `widget_returning_helper` | `ui-widget-classes` |
| `hardcoded_design_value`, `text_style_outside_typography` | `ui-tokens` (partly) |
| `hardcoded_text` | None. Text comes from the localisation files. |
| `svg_outside_svg_icon` | None. SVG files render through one widget. |

## Change a lint

1. Change the lint and its test in `test/rules/`.
2. Change `lib/src/guide_rules.dart` and the rule's `Checked by` line together.
3. Run the checks:

   ```sh
   dart pub get
   dart format .
   dart analyze --fatal-infos
   dart test
   ```

Don't silence a lint to make a build pass. If a lint is wrong for your case,
[question the rule](https://github.com/SIRAHIN/flutter_fast/issues/new/choose).
