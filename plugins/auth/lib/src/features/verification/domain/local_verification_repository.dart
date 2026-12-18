import 'local_verification_method.dart';

abstract interface class LocalVerificationRepository {
  LocalVerificationMethod? get method;

  Future<bool> verifyPin(String value);

  bool get skipped;

  Future<void> skip();

  Future<void> removePin();

  Future<void> savePin(String value);

  Future<void> saveBiometric();

  Future<bool> get biometricsAvailable;

  Future<bool> get faceAvailable;

  Future<bool> authenticate(String reason);
}
