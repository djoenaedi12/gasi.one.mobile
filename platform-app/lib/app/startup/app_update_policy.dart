import 'package:flutter/foundation.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

@immutable
final class AppUpdateRequirement {
  const AppUpdateRequirement({
    required this.installedVersion,
    required this.minimumVersion,
  });

  final String installedVersion;
  final String minimumVersion;
}

final class AppUpdatePolicy {
  const AppUpdatePolicy();

  AppUpdateRequirement? evaluate({
    required AppInfo installed,
    required String minimumVersion,
  }) {
    final installedParts = _parse(installed.version);
    final minimumParts = _parse(minimumVersion);
    if (installedParts == null || minimumParts == null) return null;

    for (var index = 0; index < installedParts.length; index++) {
      if (minimumParts[index] > installedParts[index]) {
        final build = installed.buildNumber.trim();
        return AppUpdateRequirement(
          installedVersion: build.isEmpty
              ? installed.version
              : '${installed.version} ($build)',
          minimumVersion: minimumVersion.trim(),
        );
      }
      if (minimumParts[index] < installedParts[index]) return null;
    }
    return null;
  }

  List<int>? _parse(String version) {
    final parts = version.trim().split('.');
    if (parts.length != 3) return null;
    final parsed = parts.map(int.tryParse).toList();
    return parsed.contains(null) ? null : parsed.cast<int>();
  }
}
