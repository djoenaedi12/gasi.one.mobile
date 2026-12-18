/// Returns a violation for a forbidden package or layer dependency.
String? dependencyViolation({
  required String sourcePath,
  required String sourcePackage,
  required String targetPackage,
  required String targetPath,
}) {
  // TRANSITION[LEGACY-LOADING]: existing EPC callers migrate with their pages.
  if (targetPackage == 'flutter_easyloading' &&
      sourcePackage != 'epeoplecare' &&
      (sourcePackage != 'gasione_core_ui' ||
          !sourcePath.endsWith(
            '/src/design_system/components/feedback/app_loading.dart',
          ))) {
    return 'Use AppLoading from core-ui instead of importing flutter_easyloading.';
  }
  final isCore = sourcePackage.startsWith('gasione_core_');
  final isPlugin = sourcePackage.startsWith('gasione_plugin_');
  final targetIsPlugin = targetPackage.startsWith('gasione_plugin_');
  final targetIsWorkspacePackage =
      targetPackage == 'gasione' ||
      targetPackage == 'epeoplecare' ||
      targetPackage.startsWith('gasione_');
  if (targetPackage != sourcePackage &&
      targetIsWorkspacePackage &&
      targetPath.startsWith('lib/src/')) {
    return 'Workspace packages must use another package public entry point.';
  }
  // TRANSITION[LEGACY-EPC]: these two guards retire with the epeoplecare package;
  // general core/plugin boundary rules below remain permanent.
  if ((isCore || isPlugin) && targetPackage == 'epeoplecare') {
    return 'Core and new plugins cannot depend on legacy implementations.';
  }
  if (sourcePackage == 'gasione' &&
      targetPackage == 'epeoplecare' &&
      targetPath != 'lib/legacy_epc.dart') {
    return 'The host must use the legacy public integration surface.';
  }
  if (isCore && (targetIsPlugin || targetPackage == 'gasione')) {
    return 'Core packages cannot depend on business plugins or the app.';
  }
  if (isPlugin &&
      (targetPackage == 'gasione' ||
          (targetIsPlugin && targetPackage != sourcePackage))) {
    return 'Plugins cannot depend on the app or another plugin.';
  }
  if (sourcePackage == 'gasione_core_api' &&
      {'gasione_core_starter', 'gasione_core_ui'}.contains(targetPackage)) {
    return 'core-api cannot depend on implementation packages.';
  }
  if (sourcePackage == 'gasione_core_api' && targetPackage == 'flutter') {
    return 'core-api contracts must remain independent of Flutter UI types.';
  }
  if (sourcePackage == 'gasione_core_starter' &&
          targetPackage == 'gasione_core_ui' ||
      sourcePackage == 'gasione_core_ui' &&
          targetPackage == 'gasione_core_starter') {
    return 'core-starter and core-ui must remain independent.';
  }
  if (sourcePath.contains('/domain/')) {
    if (targetPackage != sourcePackage &&
        targetPackage != 'gasione_core_api' &&
        targetPackage != 'dart') {
      return 'Domain code can only import domain contracts and pure Dart libraries.';
    }
    if (targetPackage == sourcePackage && !targetPath.contains('/domain/')) {
      return 'Domain code cannot depend on data or presentation.';
    }
    if (targetPackage == 'dart' &&
        {'io', 'ui', 'html', 'js_interop'}.contains(targetPath)) {
      return 'Domain code cannot depend on platform libraries.';
    }
  }
  if (sourcePath.contains('/presentation/') &&
      targetPackage == sourcePackage &&
      targetPath.contains('/data/')) {
    return 'Presentation must depend on repository contracts, not data implementations.';
  }
  return null;
}

/// Validates the shared folder and file-name convention for business plugins.
List<String> pluginStructureViolations({
  required String packageName,
  required Iterable<String> packageFiles,
}) {
  if (!packageName.startsWith('gasione_plugin_')) return const [];

  final pluginName = packageName.substring('gasione_plugin_'.length);
  final files = packageFiles.map((path) => path.replaceAll('\\', '/')).toSet();
  final violations = <String>[];
  final barrel = 'lib/gasione_plugin_$pluginName.dart';
  if (!files.contains(barrel)) {
    violations.add('Missing public plugin barrel: $barrel');
  }

  for (final path in files.where((path) => path.endsWith('.dart'))) {
    if (path.startsWith('lib/src/') &&
        !path.substring('lib/src/'.length).contains('/')) {
      final fileName = path.split('/').last;
      final allowedRootFiles = {
        '${pluginName}_feature_module.dart',
        '${pluginName}_routes.dart',
      };
      if (!allowedRootFiles.contains(fileName)) {
        violations.add(
          '$path: plugin src root is reserved for feature module and routes.',
        );
      }
    }
    _requireFileSuffix(
      path: path,
      folder: '/presentation/pages/',
      suffix: '_page.dart',
      violations: violations,
    );
    _requireFileSuffix(
      path: path,
      folder: '/presentation/sheets/',
      suffix: '_sheet.dart',
      violations: violations,
    );
    _requireFileSuffix(
      path: path,
      folder: '/presentation/cubits/',
      suffix: '_cubit.dart',
      violations: violations,
    );
    _requireFileSuffix(
      path: path,
      folder: '/data/datasources/',
      suffix: '_data_source.dart',
      violations: violations,
    );
    _requireFileSuffix(
      path: path,
      folder: '/data/repositories/',
      suffix: '_repository_impl.dart',
      violations: violations,
    );
    _requireFileSuffix(
      path: path,
      folder: '/domain/repositories/',
      suffix: '_repository.dart',
      violations: violations,
    );
  }
  return violations;
}

void _requireFileSuffix({
  required String path,
  required String folder,
  required String suffix,
  required List<String> violations,
}) {
  if (path.contains(folder) && !path.endsWith(suffix)) {
    violations.add('$path: files in $folder must end with $suffix.');
  }
}
