# Flutter Package Upgrade Assistant

A Dart script that raises the dependency versions in a Flutter or Dart `pubspec.yaml` to the latest
on pub.dev. It keeps comments, quotes and `^` as they are, and has no dependencies of its own.

## Built-in alternative

Since Dart 2.12 (Flutter 2.0) you can run:

`flutter pub upgrade --major-versions`

(or `dart pub upgrade --major-versions` in a pure Dart project). It rewrites the constraints in
`pubspec.yaml` to the latest versions that resolve together with your other dependencies and your SDK
constraint, so a version blocked by another package is not picked even if pub.dev has a newer one.

This script does not resolve anything: it shows the newest version on pub.dev for each dependency
and writes it into the file. Use `--dry-run` to preview first, and `flutter pub get` afterwards to
see whether the result resolves.

## Use

```
git clone https://github.com/sharmadhiraj/flutter-package-upgrade-assistant.git
dart flutter-package-upgrade-assistant/main.dart [--dry-run] [path/to/pubspec.yaml or project folder]
```

Without a path it uses `pubspec.yaml` in the current directory.

| Option | Effect |
|---|---|
| `--dry-run` | Lists the available updates and leaves the file unchanged |
| `-h`, `--help` | Shows usage |

Only hosted dependencies in `dependencies` and `dev_dependencies` written as `1.2.3` or `^1.2.3`
are updated. Ranges, `any`, `path`, `git`, `sdk` dependencies and `dependency_overrides` are left
alone, and the skipped ones are listed in the output.

## Develop

```
dart pub get
dart analyze --fatal-infos
dart test
```
