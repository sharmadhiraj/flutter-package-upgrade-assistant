# Flutter Package Upgrade Assistant

Dart script (`main.dart`, logic in `lib/`) that raises hosted dependency versions in a `pubspec.yaml` to the latest on pub.dev. Not a published package.

## Commands

- `dart main.dart [--dry-run] [path]`: run the script
- `dart analyze --fatal-infos`, `dart test`, `dart format .`

## Layout

- `main.dart`: entry, arguments, report, file write
- `lib/pubspec_reader.dart`: line based reading and rewriting of dependency lines
- `lib/pub_dev_client.dart`: latest version from the pub.dev API
- `lib/dependency.dart`: model and version comparison

## Rules

- No runtime dependencies, so `dart main.dart` works without `pub get`.
- Edit lines in place so comments and formatting survive.
