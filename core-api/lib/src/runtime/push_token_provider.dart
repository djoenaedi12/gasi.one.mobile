/// The small push capability needed by features that register device tokens.
/// Shared push token contract used by feature services.
abstract interface class PushTokenProvider {
  Future<String?> getToken();
  Stream<String> get tokenRefreshes;
}
