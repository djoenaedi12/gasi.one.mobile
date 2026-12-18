abstract interface class PushRegistrationService {
  Future<void> register(
    String token, {
    required String baseUrl,
    required int sessionVersion,
  });
}
