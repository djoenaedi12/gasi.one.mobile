import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import '../../tool/architecture_rules.dart';

void main() {
  test(
    'workspace check rejects a relative import crossing a package boundary',
    () async {
      final fixture = Directory.systemTemp.createTempSync('gasi-architecture-');
      addTearDown(() => fixture.deleteSync(recursive: true));
      for (final package in ['api', 'starter']) {
        Directory('${fixture.path}/$package/lib/src/domain')
            .createSync(recursive: true);
        File('${fixture.path}/$package/pubspec.yaml').writeAsStringSync(
          'name: gasione_core_${package == 'api' ? 'api' : 'starter'}\n',
        );
      }
      File(
        '${fixture.path}/api/lib/src/domain/bad.dart',
      ).writeAsStringSync("import '../../../../starter/lib/runtime.dart';\n");
      File('${fixture.path}/starter/lib/runtime.dart')
          .writeAsStringSync('class Runtime {}\n');
      final script =
          (File('tool/check_architecture.dart').existsSync()
                  ? File('tool/check_architecture.dart')
                  : File('../tool/check_architecture.dart'))
              .absolute
              .path;
      final result = await Process.run('dart', [
        'run',
        script,
        '${fixture.path}/.',
      ]);
      expect(result.exitCode, 1);
      expect(
        result.stderr.toString(),
        contains('core-api cannot depend on implementation packages'),
      );
    },
  );
  String? check(
    String source,
    String target, {
    String path = 'lib/public.dart',
    String layer = 'domain',
  }) => dependencyViolation(
    sourcePath: 'lib/src/$layer/example.dart',
    sourcePackage: source,
    targetPackage: target,
    targetPath: path,
  );

  test('domain accepts contracts and rejects infrastructure and widgets', () {
    expect(check('gasione_plugin_catalog', 'gasione_core_api'), isNull);
    expect(check('gasione_plugin_catalog', 'gasione_core_starter'), isNotNull);
    expect(check('gasione_plugin_catalog', 'flutter'), isNotNull);
    expect(
      check(
        'gasione_plugin_catalog',
        'gasione_plugin_catalog',
        path: 'lib/src/data/model.dart',
      ),
      isNotNull,
    );
  });
  test('core-api remains independent of Flutter UI types', () {
    expect(
      check('gasione_core_api', 'flutter', layer: 'picker'),
      contains('independent of Flutter'),
    );
  });
  test('loading vendor access is confined to the core-ui bridge', () {
    for (final package in [
      'gasione',
      'gasione_plugin_auth',
      'gasione_core_starter',
      'gasione_core_ui',
    ]) {
      expect(
        check(package, 'flutter_easyloading', layer: 'presentation'),
        contains('Use AppLoading from core-ui'),
      );
    }
    expect(
      check('epeoplecare', 'flutter_easyloading', layer: 'presentation'),
      isNull,
    );
    expect(
      dependencyViolation(
        sourcePath:
            'lib/src/design_system/components/feedback/app_loading.dart',
        sourcePackage: 'gasione_core_ui',
        targetPackage: 'flutter_easyloading',
        targetPath: 'lib/flutter_easyloading.dart',
      ),
      isNull,
    );
  });
  test('core and plugins cannot depend on app or other business plugins', () {
    expect(
      check('gasione_core_ui', 'gasione_plugin_auth', layer: 'widgets'),
      isNotNull,
    );
    expect(
      check('gasione_plugin_catalog', 'gasione_plugin_auth', layer: 'data'),
      isNotNull,
    );
    expect(
      check('gasione_plugin_catalog', 'gasione', layer: 'data'),
      isNotNull,
    );
    expect(
      check('gasione_plugin_catalog', 'gasione_core_starter', layer: 'data'),
      isNull,
    );
  });
  test('workspace packages cannot import another package internals', () {
    expect(
      check(
        'gasione',
        'gasione_plugin_auth',
        layer: 'app',
        path: 'lib/src/auth_session.dart',
      ),
      contains('public entry point'),
    );
    expect(
      check(
        'gasione_plugin_auth',
        'gasione_plugin_auth',
        layer: 'data',
        path: 'lib/src/domain/session.dart',
      ),
      isNull,
    );
  });
  test('presentation cannot bypass domain repository contracts', () {
    expect(
      check(
        'gasione_plugin_catalog',
        'gasione_plugin_catalog',
        layer: 'presentation',
        path: 'lib/src/data/repository.dart',
      ),
      isNotNull,
    );
    expect(
      check(
        'gasione_plugin_catalog',
        'gasione_plugin_catalog',
        layer: 'presentation',
        path: 'lib/src/domain/repository.dart',
      ),
      isNull,
    );
  });
  test('plugins use the shared integration and presentation structure', () {
    expect(
      pluginStructureViolations(
        packageName: 'gasione_plugin_orders',
        packageFiles: const [
          'lib/gasione_plugin_orders.dart',
          'lib/src/orders_feature_module.dart',
          'lib/src/orders_routes.dart',
          'lib/src/presentation/pages/orders_page.dart',
          'lib/src/presentation/sheets/order_filter_sheet.dart',
          'lib/src/presentation/cubits/orders_cubit.dart',
          'lib/src/data/datasources/orders_remote_data_source.dart',
          'lib/src/data/repositories/orders_repository_impl.dart',
          'lib/src/domain/repositories/orders_repository.dart',
        ],
      ),
      isEmpty,
    );
    final violations = pluginStructureViolations(
      packageName: 'gasione_plugin_orders',
      packageFiles: const [
        'lib/src/orders_page.dart',
        'lib/src/presentation/pages/orders.dart',
      ],
    );
    expect(violations, hasLength(3));
    expect(violations.join('\n'), contains('Missing public plugin barrel'));
    expect(violations.join('\n'), contains('plugin src root is reserved'));
    expect(violations.join('\n'), contains('must end with _page.dart'));
  });
  // TRANSITION[LEGACY-EPC]: retire these EPC-specific assertions with the package;
  // keep all general core/plugin dependency tests above.
  test('legacy implementation stays behind its public integration surface', () {
    expect(
      check('gasione_core_starter', 'epeoplecare', layer: 'services'),
      isNotNull,
    );
    expect(
      check('gasione_plugin_auth', 'epeoplecare', layer: 'data'),
      isNotNull,
    );
    expect(
      check('gasione', 'epeoplecare', path: 'lib/config.dart', layer: 'app'),
      isNotNull,
    );
    expect(
      check(
        'gasione',
        'epeoplecare',
        path: 'lib/legacy_epc.dart',
        layer: 'app',
      ),
      isNull,
    );
  });
}
