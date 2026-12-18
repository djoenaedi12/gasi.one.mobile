# auth

Company selection, kredensial, MFA, recovery, akun, dan verifikasi lokal. Host
mengimpor public API dari [gasione_plugin_auth.dart](lib/gasione_plugin_auth.dart).

- [AuthSession](lib/src/application/auth_session.dart) merakit repository dan
  mengimplementasi kontrak auth.
- [AccountSessionManager](lib/src/features/accounts/application/account_session_manager.dart)
  mengelola transaksi tambah/pindah akun dan rollback.
- [AuthPage](lib/src/presentation/pages/auth_page.dart) mengatur alur sebelum
  Home. [AuthFeatureModule](lib/src/auth_feature_module.dart) menyumbangkan route
  dan lokalisasi ke host.

[Alur auth dan business context](../../docs/startup-flow.md#auth-dan-business-context)
