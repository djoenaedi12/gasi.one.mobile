import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_starter/gasione_core_starter.dart';
import 'package:shared_preferences/shared_preferences.dart';

class _FailingStorage extends FlutterSecureStorage {
  bool fail = true;

  @override
  Future<void> write({
    required String key,
    required String? value,
    AppleOptions? iOptions,
    AndroidOptions? aOptions,
    LinuxOptions? lOptions,
    WebOptions? webOptions,
    AppleOptions? mOptions,
    WindowsOptions? wOptions,
  }) async {
    if (fail && key == 'gasi.preferences.value.access_token') {
      throw StateError('Simulated secure storage write failure');
    }
    await super.write(
      key: key,
      value: value,
      iOptions: iOptions,
      aOptions: aOptions,
      lOptions: lOptions,
      webOptions: webOptions,
      mOptions: mOptions,
      wOptions: wOptions,
    );
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  const storage = FlutterSecureStorage();

  setUp(() {
    FlutterSecureStorage.setMockInitialValues({});
    SharedPreferences.setMockInitialValues({});
  });

  test('migrates every installed preference and preserves its type', () async {
    final installed = <String, Object>{
      'deviceId': 'existing-device',
      'language': 'id',
      'isLogin': '1',
      'access_token': 'fixture-token',
      'accounts': ['ACME;employee', 'OTHER;employee'],
      'ACME;employeeaccess_token': 'fixture-acme-token',
      'OTHER;employeeaccess_token': 'fixture-other-token',
      'license': 'fixture-license',
      'id': 7,
      'dark_mode': false,
      'custom_value': 1.5,
    };
    SharedPreferences.setMockInitialValues(installed);
    FlutterSecureStorage.setMockInitialValues({
      'auth.pin.ACME;employee': '123456',
    });

    final preferences = await SecurePreferences.open();
    expect(preferences.getKeys(), installed.keys.toSet());
    for (final entry in installed.entries) {
      expect(preferences.get(entry.key), entry.value);
    }
    expect((await SharedPreferences.getInstance()).getKeys(), isEmpty);
    expect(await storage.read(key: 'auth.pin.ACME;employee'), '123456');

    await preferences.remove('access_token');
    await preferences.setString('language', 'en');
    final reopened = await SecurePreferences.open();
    expect(reopened.getString('access_token'), isNull);
    expect(reopened.getString('language'), 'en');
    expect(reopened.getStringList('accounts'), installed['accounts']);
    expect(reopened.getInt('id'), 7);
    expect(reopened.getBool('dark_mode'), false);
    expect(reopened.getDouble('custom_value'), 1.5);
  });

  test('imports secure values already migrated by the latest EPC', () async {
    FlutterSecureStorage.setMockInitialValues({
      'migrated_to_secure_storage': 'true',
      'code': 'ACME',
      'isClient': '1',
      'isLogin': 'true',
      'id': '7',
      'ACMEid': '7',
      'ACMEversion': '2',
      'accounts': '["ACME;employee"]',
      'ACME;employeeaccess_token': 'fixture-token',
      'dark_mode': '0',
      'auth.pin.ACME;employee': '123456',
      'auth.access_token': 'other-secure-token',
    });
    final preferences = await SecurePreferences.open();
    expect(preferences.getInt('id'), 7);
    expect(preferences.getInt('ACMEversion'), 2);
    expect(preferences.getString('isLogin'), '1');
    expect(preferences.getStringList('accounts'), ['ACME;employee']);
    expect(preferences.getBool('dark_mode'), false);
    expect(preferences.getString('ACME;employeeaccess_token'), 'fixture-token');
    expect(await storage.read(key: 'ACME;employeeaccess_token'), isNull);
    expect(await storage.read(key: 'auth.pin.ACME;employee'), '123456');
    expect(await storage.read(key: 'auth.access_token'), 'other-secure-token');
  });

  test('a failed copy retains the original data and can be retried', () async {
    SharedPreferences.setMockInitialValues({
      'language': 'id',
      'access_token': 'fixture-token',
    });
    final failing = _FailingStorage();
    await expectLater(
      SecurePreferences.open(storage: failing),
      throwsStateError,
    );
    final installed = await SharedPreferences.getInstance();
    expect(installed.getString('access_token'), 'fixture-token');
    expect(installed.getString('language'), 'id');
    expect(await storage.read(key: 'gasi.preferences.migration'), isNull);

    failing.fail = false;
    final preferences = await SecurePreferences.open(storage: failing);
    expect(preferences.getString('access_token'), 'fixture-token');
    expect(preferences.getString('language'), 'id');
    expect(installed.getKeys(), isEmpty);
  });

  test('retry removes staged keys that are no longer in the source', () async {
    SharedPreferences.setMockInitialValues({'language': 'id'});
    FlutterSecureStorage.setMockInitialValues({
      'gasi.preferences.value.access_token': '"obsolete-token"',
    });
    final preferences = await SecurePreferences.open();
    expect(preferences.getString('access_token'), isNull);
    expect(preferences.getString('language'), 'id');
  });

  test(
    'resumes cleanup after a committed copy without restoring stale data',
    () async {
      SharedPreferences.setMockInitialValues({'access_token': 'old-token'});
      FlutterSecureStorage.setMockInitialValues({
        'gasi.preferences.migration': '[]',
        'gasi.preferences.value.access_token': '"copied-token"',
      });
      final preferences = await SecurePreferences.open();
      expect(preferences.getString('access_token'), 'copied-token');
      expect((await SharedPreferences.getInstance()).getKeys(), isEmpty);
      expect(await storage.read(key: 'gasi.preferences.migration'), 'complete');
    },
  );

  test(
    'writes in order and protects cached lists from external mutation',
    () async {
      final preferences = await SecurePreferences.open();
      final list = ['ACME;employee'];
      final saved = preferences.setStringList('accounts', list);
      list.clear();
      await saved;
      preferences.getStringList('accounts')!.clear();
      await Future.wait([
        preferences.setString('language', 'id'),
        preferences.setString('language', 'en'),
      ]);
      final reopened = await SecurePreferences.open();
      expect(reopened.getStringList('accounts'), ['ACME;employee']);
      expect(reopened.getString('language'), 'en');
    },
  );
}
