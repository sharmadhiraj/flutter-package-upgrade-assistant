import "package:test/test.dart";

import "package:flutter_package_upgrade_assistant/dependency.dart";
import "package:flutter_package_upgrade_assistant/pubspec_reader.dart";

const _pubspec = """
name: sample
environment:
  sdk: ^3.0.0

dependencies:
  flutter:
    sdk: flutter
  http: ^0.13.0 # network
  intl: 0.18.0
  quoted: "^1.0.0"
  local_pkg:
    path: ../local_pkg
  ranged: ">=1.0.0 <2.0.0"
  any_pkg: any

dev_dependencies:
  flutter_test:
    sdk: flutter
  lints: ^2.0.0

dependency_overrides:
  http: ^0.12.0
""";

void main() {
  final lines = _pubspec.split("\n");

  group("readDependencies", () {
    final result = readDependencies(lines);

    test("reads plain versions from dependencies and dev_dependencies", () {
      expect(result.dependencies.map((item) => item.name), [
        "http",
        "intl",
        "quoted",
        "lints",
      ]);
    });

    test("ignores overrides, maps, ranges and any", () {
      expect(result.skipped, ["ranged: \">=1.0.0 <2.0.0\"", "any_pkg: any"]);
    });

    test("remembers caret and version", () {
      final http = result.dependencies.first;
      expect(http.version, "0.13.0");
      expect(http.hasCaret, isTrue);
      expect(result.dependencies[1].hasCaret, isFalse);
    });
  });

  group("applyUpdates", () {
    test(
      "rewrites only the matching line and keeps comment, quotes and caret",
      () {
        final dependencies = readDependencies(lines).dependencies
            .map((item) => item.withLatestVersion("9.9.9"))
            .toList();
        final updated = applyUpdates(lines, dependencies);
        expect(updated.contains("  http: ^9.9.9 # network"), isTrue);
        expect(updated.contains("  intl: 9.9.9"), isTrue);
        expect(updated.contains("  quoted: \"^9.9.9\""), isTrue);
        expect(updated.contains("  http: ^0.12.0"), isTrue);
      },
    );

    test("leaves lines alone when nothing is newer", () {
      final dependencies = readDependencies(lines).dependencies
          .map((item) => item.withLatestVersion(item.version))
          .toList();
      expect(applyUpdates(lines, dependencies), lines);
    });
  });

  group("isNewerVersion", () {
    test("compares numerically", () {
      expect(isNewerVersion("1.10.0", "1.9.0"), isTrue);
      expect(isNewerVersion("1.0.0", "1.0.0"), isFalse);
      expect(isNewerVersion("0.9.0", "1.0.0"), isFalse);
    });

    test("treats a release as newer than its prerelease", () {
      expect(isNewerVersion("1.0.0", "1.0.0-beta.1"), isTrue);
      expect(isNewerVersion("1.0.0-beta.1", "1.0.0"), isFalse);
    });
  });
}
