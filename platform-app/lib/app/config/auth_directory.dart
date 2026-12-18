import 'dart:convert';

import 'package:gasione_plugin_auth/gasione_plugin_auth.dart';

/// Host-owned deployment settings, preserved from the installed application.
/// Base64 is compatibility encoding, not a secret-storage mechanism.
AuthDirectoryConfiguration productionAuthDirectory() {
  String decode(String value) => utf8.decode(base64.decode(value));
  return AuthDirectoryConfiguration(
    baseUrl:
        'https://${decode('YmFzZS1hcGkucGVvcGxlY2FyZS5pZC9ld2YtYmFzZQ==')}',
    clientId: decode('RVdGLU1vYmlsZQ=='),
    clientSecret: decode('Y2FiN2M2OTlhNDM1NGJkYzQyOWRiNDc1'),
    username: decode('bW9iaWxl'),
    password: decode('ZTJkMWQ1ZDg0YTMzNGQ0N2Y2YTFlZGU3'),
  );
}
