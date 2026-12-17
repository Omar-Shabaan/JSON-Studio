# JSON Studio

A Flutter **web** app for developers: upload any JSON file, explore it as a readable collapsible tree, and generate clean model classes for **Dart**, **Python**, **Java**, and **Script** — ready to copy or download.

## Features

- **Upload JSON** — load a `.json` file locally in the browser; nothing is uploaded to a server.
- **JSON Tree View** — explore keys and values as an interactive, collapsible tree (`json_tree.dart` / `tree_row.dart`).
- **Multi-language Code Generation**:
  - **Dart** (`dart_generator.dart`)
  - **Python** (`python_generator.dart`)
  - **Java** (`java_generator.dart`)
  - **Script** (`script_generator.dart`)
- **Code View & Download** — formatted output panel with copy and direct browser file download (`services/download.dart`).

## Project Structure

```text
json_to_dart/
├── .github/workflows/
│   └── deploy.yml                # GitHub Pages auto-deploy workflow
├── lib/
│   ├── core/
│   │   └── theme.dart            # App colors & theme
│   ├── generator/
│   │   ├── dart_generator.dart   # Dart model generator
│   │   ├── decode.dart           # JSON decoding helpers
│   │   ├── java_generator.dart   # Java model generator
│   │   ├── model_generator.dart  # Base model generator
│   │   ├── python_generator.dart # Python model generator
│   │   ├── schema.dart           # Schema representation
│   │   └── script_generator.dart # Script model generator
│   ├── services/
│   │   └── download.dart         # Browser download service
│   ├── state/
│   │   └── converter_controller.dart # App state management
│   ├── ui/
│   │   ├── widgets/
│   │   │   ├── code_view.dart
│   │   │   ├── input_panel.dart
│   │   │   ├── json_tree.dart
│   │   │   ├── output_panel.dart
│   │   │   ├── panel.dart
│   │   │   ├── tree_row.dart
│   │   │   └── upload_hero.dart
│   │   └── home_page.dart
│   └── main.dart
├── web/
│   └── index.html
└── pubspec.yaml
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
