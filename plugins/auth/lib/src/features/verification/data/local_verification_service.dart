// ignore_for_file: prefer_initializing_formals

import 'package:flutter/services.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:gasione_core_starter/gasione_core_starter.dart';
import 'package:local_auth/local_auth.dart';

import '../../accounts/domain/account_key.dart';
import '../domain/local_verification_method.dart';
import '../domain/local_verification_repository.dart';

/// COMPAT[INSTALLED-DATA]: reads and writes the verification keys used by
/// installed EPC versions so upgrades keep their PIN/biometric choice.
final class LocalVerificationService implements LocalVerificationRepository {
  LocalVerificationService(
    this._preferences, {
    LocalAuthentication? localAuthentication,
    FlutterSecureStorage? secureStorage,
    Future<bool> Function()? checkBiometrics,
    Future<bool> Function()? checkFace,
    Future<bool> Function(String reason)? authenticate,
  }) : _secure = secureStorage ?? const FlutterSecureStorage(),
       _legacyOwner =
           '${_preferences.getString('code') ?? ''};${_preferences.getString('username') ?? ''}',
       _localAuthentication = localAuthentication ?? LocalAuthentication(),
       _checkBiometrics = checkBiometrics,
       _checkFace = checkFace,
       _authenticate = authenticate;

  final SecurePreferences _preferences;
  final FlutterSecureStorage _secure;
  final String _legacyOwner;
  String get _account =>
      '${_preferences.getString('code') ?? ''};${_preferences.getString('username') ?? ''}';
  String get _methodKey => 'auth.verification.$_account';
  bool get _canMigrateLegacy =>
      _account == _legacyOwner &&
      !_preferences.containsKey(_methodKey) &&
      _preferences.getBool('auth.legacyVerificationMigrated') != true;
  String? get _storedMethod =>
      _preferences.getString(_methodKey) ??
      (_canMigrateLegacy ? _preferences.getString('verificationType') : null);
  @override
  bool get skipped => _preferences.getBool('auth.skipped.$_account') == true;

  Future<void> _saveMethod(String method) async {
    if (!await _preferences.setString(_methodKey, method)) {
      throw StateError('Could not save verification.');
    }
    if (!await _preferences.setString('verificationType', method)) {
      throw StateError('Could not save installed verification.');
    }
    await _preferences.remove('auth.skipped.$_account');
  }

  @override
  Future<void> skip() async {
    await _secure.delete(key: 'auth.pin.$_account');
    await _preferences.remove(_methodKey);
    await _preferences.remove('verificationType');
    await _preferences.remove('pin');
    if (!await _preferences.setBool('auth.skipped.$_account', true)) {
      throw StateError('Could not save verification choice.');
    }
    await _preferences.setBool('auth.legacyVerificationMigrated', true);
  }

  @override
  Future<void> removePin() async {
    await _secure.delete(key: 'auth.pin.$_account');
    await _preferences.remove(_methodKey);
    await _preferences.remove('verificationType');
    await _preferences.remove('pin');
    await _preferences.remove('auth.skipped.$_account');
    await _preferences.setBool('auth.legacyVerificationMigrated', true);
  }

  Future<void> removeAccount(AccountKey key) =>
      _secure.delete(key: 'auth.pin.${key.installedPrefix}');

  Future<void> migrateInstalledVerification() async {
    if (!_canMigrateLegacy || _legacyOwner == ';') return;
    final existing = _preferences.getString('verificationType');
    if (existing == 'PIN') {
      final pin = _preferences.getString('pin');
      if (pin == null || !RegExp(r'^\d{6}$').hasMatch(pin)) return;
      await savePin(pin);
    } else if (existing == 'FINGERPRINT' || existing == 'FACE') {
      await _saveMethod(existing!);
      await _preferences.setBool('auth.legacyVerificationMigrated', true);
    }
  }

  Future<void> synchronizeInstalledMethod() async {
    await migrateInstalledVerification();
    final current = _storedMethod;
    if (current == null) {
      await _preferences.remove('verificationType');
    } else if (!await _preferences.setString('verificationType', current)) {
      throw StateError('Could not synchronize verification.');
    }
  }

  Future<void> inheritTo(AccountKey target) async {
    await migrateInstalledVerification();
    final source = _account;
    final targetKey = target.installedPrefix;
    if (source == targetKey ||
        _preferences.containsKey('auth.verification.$targetKey') ||
        _preferences.getBool('auth.skipped.$targetKey') == true) {
      return;
    }
    final current = method;
    if (current == LocalVerificationMethod.pin) {
      final pin =
          await _secure.read(key: 'auth.pin.$source') ??
          (_canMigrateLegacy ? _preferences.getString('pin') : null);
      if (pin == null) throw StateError('No PIN available to inherit.');
      await _secure.write(key: 'auth.pin.$targetKey', value: pin);
      await _preferences.setString('auth.verification.$targetKey', 'PIN');
    } else if (current == LocalVerificationMethod.biometric) {
      await _preferences.setString(
        'auth.verification.$targetKey',
        'FINGERPRINT',
      );
    } else if (skipped) {
      await _preferences.setBool('auth.skipped.$targetKey', true);
    }
  }

  final LocalAuthentication _localAuthentication;
  final Future<bool> Function()? _checkBiometrics;
  final Future<bool> Function()? _checkFace;
  final Future<bool> Function(String reason)? _authenticate;

  @override
  LocalVerificationMethod? get method => switch (_storedMethod) {
    'PIN' => LocalVerificationMethod.pin,
    'FINGERPRINT' || 'FACE' => LocalVerificationMethod.biometric,
    _ => null,
  };

  @override
  Future<bool> verifyPin(String value) async {
    if (!RegExp(r'^\d{6}$').hasMatch(value) ||
        method != LocalVerificationMethod.pin) {
      return false;
    }
    final account = _account;
    final saved = await _secure.read(key: 'auth.pin.$account');
    if (account != _account) return false;
    if (saved != null) return value == saved;
    if (_canMigrateLegacy && value == _preferences.getString('pin')) {
      await savePin(value);
      return true;
    }
    return false;
  }

  @override
  Future<void> savePin(String value) async {
    if (!RegExp(r'^\d{6}$').hasMatch(value)) {
      throw StateError('PIN must contain six digits.');
    }
    final account = _account;
    await _secure.write(key: 'auth.pin.$account', value: value);
    if (_account != account) throw StateError('The active account changed.');
    await _saveMethod('PIN');
    await _preferences.remove('pin');
    await _preferences.setBool('auth.legacyVerificationMigrated', true);
  }

  @override
  Future<void> saveBiometric() async {
    await _saveMethod('FINGERPRINT');
    await _secure.delete(key: 'auth.pin.$_account');
    await _preferences.remove('pin');
    await _preferences.setBool('auth.legacyVerificationMigrated', true);
  }

  @override
  Future<bool> get biometricsAvailable async {
    if (_checkBiometrics != null) return _checkBiometrics();
    try {
      return await _localAuthentication.canCheckBiometrics;
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> get faceAvailable async {
    if (_checkFace != null) return _checkFace();
    try {
      return (await _localAuthentication.getAvailableBiometrics()).contains(
        BiometricType.face,
      );
    } on PlatformException {
      return false;
    }
  }

  @override
  Future<bool> authenticate(String reason) async {
    final account = _account;
    if (_authenticate != null) {
      final result = await _authenticate(reason);
      return result && account == _account;
    }
    try {
      final result = await _localAuthentication.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
          useErrorDialogs: true,
        ),
      );
      return result && account == _account;
    } on Object {
      return false;
    }
  }
}
