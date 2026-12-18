import 'package:flutter_test/flutter_test.dart';
import 'package:gasione/app/startup/app_update_policy.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

void main() {
  const installed = AppInfo(
    appName: 'GASI:One',
    packageName: 'com.gasi.ewf',
    version: '4.14.1',
    buildNumber: '128',
  );

  test(
    'requires an update only when installed is below the supported minimum',
    () {
      const policy = AppUpdatePolicy();
      final update = policy.evaluate(
        installed: installed,
        minimumVersion: '4.15.0',
      );

      expect(update, isNotNull);
      expect(update!.installedVersion, '4.14.1 (128)');
      expect(update.minimumVersion, '4.15.0');
      expect(
        policy.evaluate(installed: installed, minimumVersion: '4.14.1'),
        isNull,
      );
      expect(
        policy.evaluate(installed: installed, minimumVersion: '4.13.9'),
        isNull,
      );
    },
  );

  test('ignores malformed versions instead of blocking startup', () {
    expect(
      const AppUpdatePolicy().evaluate(
        installed: installed,
        minimumVersion: 'latest',
      ),
      isNull,
    );
  });

  test('an unset minimum allows startup', () {
    expect(
      const AppUpdatePolicy().evaluate(
        installed: installed,
        minimumVersion: '',
      ),
      isNull,
    );
  });
}
