class Dependency {
  final String name;
  final int lineIndex;
  final String version;
  final bool hasCaret;
  final String? latestVersion;

  const Dependency({
    required this.name,
    required this.lineIndex,
    required this.version,
    required this.hasCaret,
    this.latestVersion,
  });

  Dependency withLatestVersion(String? latestVersion) => Dependency(
    name: name,
    lineIndex: lineIndex,
    version: version,
    hasCaret: hasCaret,
    latestVersion: latestVersion,
  );

  bool get hasUpdate {
    final latest = latestVersion;
    return latest != null && isNewerVersion(latest, version);
  }

  String get constraint => "${hasCaret ? "^" : ""}$version";

  String get updatedConstraint => "${hasCaret ? "^" : ""}$latestVersion";
}

bool isNewerVersion(String candidate, String current) {
  final candidateParts = _VersionParts.parse(candidate);
  final currentParts = _VersionParts.parse(current);
  if (candidateParts == null || currentParts == null) return false;
  return candidateParts.compareTo(currentParts) > 0;
}

class _VersionParts implements Comparable<_VersionParts> {
  final List<int> numbers;
  final bool isPrerelease;

  const _VersionParts(this.numbers, this.isPrerelease);

  static _VersionParts? parse(String version) {
    final match = RegExp(r"^(\d+)\.(\d+)\.(\d+)(-[\w.+-]+)?(\+[\w.+-]+)?$")
        .firstMatch(version);
    if (match == null) return null;
    return _VersionParts([
      for (var group = 1; group <= 3; group++) int.parse(match.group(group)!),
    ], match.group(4) != null);
  }

  @override
  int compareTo(_VersionParts other) {
    for (var index = 0; index < 3; index++) {
      final difference = numbers[index].compareTo(other.numbers[index]);
      if (difference != 0) return difference;
    }
    if (isPrerelease == other.isPrerelease) return 0;
    return isPrerelease ? -1 : 1;
  }
}
