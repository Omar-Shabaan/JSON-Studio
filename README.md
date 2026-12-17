# JSON → Dart Studio

A Flutter **web** app for developers: upload any JSON file, explore it as a
readable collapsible tree, and generate clean Dart model classes with
`fromJson` / `toJson` — ready to copy or export as a `.dart` file.

## Features

- **Upload JSON file** — pick a `.json` file with the file picker, or drag &
  drop it anywhere on the upload area. Files are processed locally in the
  browser; nothing is uploaded to a server.
- **JSON tree** — keys and values with colour-coded type badges (string,
  number, bool, null, object, array), expand/collapse any object or array by
  clicking, plus Expand all / Collapse all.
- **Clear errors** — invalid JSON shows an "Invalid JSON" banner with a
  friendly message and the line and column of the problem.
- **Dart model generation** — one class per object, named after its key;
  `String`, `int`, `double`, `bool`, `List<...>` and nested classes;
  `fromJson` and `toJson` on every class; array elements merged into one
  class; missing / `null` fields become nullable; mixed types fall back to
  `dynamic`; keys are sanitised and reserved words avoided.
- **Copy code** — one click copies the generated Dart to the clipboard.
- **Export .dart** — downloads the generated code as `<file>_models.dart`.
- **Modern UI** — English-only, LTR, responsive (side-by-side panels on wide
  screens, tabs on narrow ones), light and dark themes following the system.
- **Web only** — the project contains only the `web` platform.

## Requirements

- Flutter **3.38** or newer (tested with Flutter 3.38.5 / Dart 3.10.4).
- A Chrome/Chromium browser for `flutter run -d chrome`.

## Run

```bash
cd json_dart_studio
flutter pub get
flutter run -d chrome
```

Build a release web bundle:

```bash
flutter build web --release
# output in build/web — serve it with any static web server
```

## Checks

```bash
flutter analyze
flutter test
```

## Project structure

```
lib/
  main.dart                        # entry point, MaterialApp, LTR
  models/json_node.dart            # JSON tree model (object/array/string/number/bool/null)
  services/
    dart_model_generator.dart      # Dart class generator from the tree
    json_error.dart                # FormatException -> friendly message with line/column
    file_download.dart             # conditional export (web / stub)
    file_download_web.dart         # browser download via Blob + anchor
    file_download_stub.dart        # VM fallback (throws UnsupportedError)
  theme/app_theme.dart             # light/dark themes and type colours
  widgets/
    json_tree_view.dart            # collapsible tree view
    type_badge.dart                # value type pill
  screens/home_screen.dart         # upload / drag & drop, tree panel, code panel
test/
  dart_model_generator_test.dart   # generator tests
  json_error_test.dart             # error message tests
  file_download_test.dart          # download stub test
  widget_test.dart                 # UI tests
web/
  index.html, manifest.json, icons/
```

## Dependencies

- `file_picker` — open the file picker for `.json` files.
- `desktop_drop` — drag & drop files onto the page.
- `web` — browser download (`Blob`, `URL.createObjectURL`, anchor click).

## Notes

- Type inference follows the actual JSON values: `1` → `int`, `1.5` →
  `double`. A field that is only ever `null` becomes `dynamic`.
- Keys with spaces or symbols are converted to English identifiers while the
  original key is kept in `fromJson` / `toJson`.
- The app works fully offline after loading; no data leaves the browser.
