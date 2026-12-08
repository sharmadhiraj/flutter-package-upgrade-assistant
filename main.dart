import "dart:io";

import "lib/dependency.dart";
import "lib/pub_dev_client.dart";
import "lib/pubspec_reader.dart";

const _usage = """
Usage: dart main.dart [--dry-run] [path/to/pubspec.yaml or project folder]

Raises hosted dependency versions in pubspec.yaml to the latest on pub.dev.
  --dry-run   Show the available updates without changing the file.
  -h, --help  Show this message.""";

Future<void> main(List<String> args) async {
  if (args.contains("-h") || args.contains("--help")) {
    print(_usage);
    return;
  }
  final dryRun = args.contains("--dry-run");
  final pubspecFile = _resolvePubspecFile(
    args.where((arg) => !arg.startsWith("-")).firstOrNull,
  );
  if (pubspecFile == null) {
    stderr.writeln("pubspec.yaml not found.\n\n$_usage");
    exit(1);
  }

  final lines = pubspecFile.readAsLinesSync();
  final readResult = readDependencies(lines);
  print(
    "Checking ${readResult.dependencies.length} dependencies in "
    "${pubspecFile.path}",
  );

  final client = PubDevClient();
  final checked = await Future.wait(
    readResult.dependencies.map(
      (dependency) async => dependency.withLatestVersion(
        await client.fetchLatestVersion(dependency.name),
      ),
    ),
  );
  client.close();

  final updates = checked.where((dependency) => dependency.hasUpdate).toList();
  _printReport(updates, readResult.skipped);
  if (updates.isEmpty || dryRun) return;

  final newline = pubspecFile.readAsStringSync().contains("\r\n")
      ? "\r\n"
      : "\n";
  pubspecFile.writeAsStringSync(
    "${applyUpdates(lines, updates).join(newline)}$newline",
  );
  print(
    "\nUpdated ${updates.length} dependencies. Run `flutter pub get` next.",
  );
}

File? _resolvePubspecFile(String? path) {
  final target = path == null
      ? "pubspec.yaml"
      : path.endsWith(".yaml")
      ? path
      : "$path/pubspec.yaml";
  final file = File(target);
  return file.existsSync() ? file : null;
}

void _printReport(List<Dependency> updates, List<String> skipped) {
  if (updates.isEmpty) {
    print("Everything is up to date.");
  } else {
    print("\nAvailable updates:");
    for (final update in updates) {
      print(
        "  ${update.name}: ${update.constraint} -> ${update.updatedConstraint}",
      );
    }
  }
  if (skipped.isNotEmpty) {
    print("\nSkipped (not a plain version): ${skipped.join(", ")}");
  }
}
