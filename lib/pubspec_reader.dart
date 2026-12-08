import "dependency.dart";

const _upgradableSections = {"dependencies", "dev_dependencies"};
final _sectionLine = RegExp(r"^([a-z_]+):\s*(#.*)?$");
final _dependencyLine = RegExp(r"^  ([a-z0-9_]+):\s+(.+?)\s*$");
final _plainVersion = RegExp(r"^(\^?)(\d+\.\d+\.\d+(?:[-+][\w.+-]+)?)$");

class PubspecReadResult {
  final List<Dependency> dependencies;
  final List<String> skipped;

  const PubspecReadResult(this.dependencies, this.skipped);
}

PubspecReadResult readDependencies(List<String> lines) {
  final dependencies = <Dependency>[];
  final skipped = <String>[];
  String? section;
  for (var index = 0; index < lines.length; index++) {
    final line = lines[index];
    final sectionMatch = _sectionLine.firstMatch(line);
    if (sectionMatch != null) {
      section = sectionMatch.group(1);
      continue;
    }
    if (!_upgradableSections.contains(section)) continue;
    final dependencyMatch = _dependencyLine.firstMatch(line);
    if (dependencyMatch == null) continue;
    final name = dependencyMatch.group(1)!;
    final value = _withoutComment(dependencyMatch.group(2)!);
    final versionMatch = _plainVersion.firstMatch(_withoutQuotes(value));
    if (versionMatch == null) {
      skipped.add("$name: $value");
      continue;
    }
    dependencies.add(
      Dependency(
        name: name,
        lineIndex: index,
        version: versionMatch.group(2)!,
        hasCaret: versionMatch.group(1) == "^",
      ),
    );
  }
  return PubspecReadResult(dependencies, skipped);
}

List<String> applyUpdates(List<String> lines, List<Dependency> dependencies) {
  final updatedLines = List<String>.of(lines);
  for (final dependency in dependencies.where((item) => item.hasUpdate)) {
    final line = lines[dependency.lineIndex];
    final valueStart = line.indexOf(":") + 1;
    final versionStart = line.indexOf(dependency.version, valueStart);
    final caretStart = dependency.hasCaret ? versionStart - 1 : versionStart;
    updatedLines[dependency.lineIndex] =
        line.substring(0, caretStart) +
        dependency.updatedConstraint +
        line.substring(versionStart + dependency.version.length);
  }
  return updatedLines;
}

String _withoutComment(String value) {
  final commentStart = value.indexOf(" #");
  return (commentStart == -1 ? value : value.substring(0, commentStart)).trim();
}

String _withoutQuotes(String value) {
  final isQuoted =
      value.length >= 2 &&
      (value.startsWith("\"") || value.startsWith("'")) &&
      value.endsWith(value[0]);
  return isQuoted ? value.substring(1, value.length - 1) : value;
}
