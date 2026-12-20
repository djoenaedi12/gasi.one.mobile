# business_context

`BusinessContextService` memakai tenant API yang diberikan host untuk memuat
current user dari `/oauth/user`, permission, license, parameter perusahaan,
dan registrasi push. Fitur membaca context aktif dari `BusinessContextProvider`.

`TIMEZONE`, `SHOW_DISABLED_MENU`, dan `SWITCH_ACCOUNT` di-cache per company
dan base URL. Login memperbarui nilai dari API, restore dan switch account
menggunakan cache dengan fallback API jika kosong. Kegagalan API memakai
cache atau default; `isManager` selalu diperiksa melalui API dengan fallback
`false`.

Host membuat layanan ini di [SessionCoordinator](../../platform-app/lib/app/session/session_coordinator.dart)
dan memberikan `BusinessContextProvider` kepada fitur yang memerlukannya.
Plugin ini berisi `application/`, `domain/` dan `data/`. Integrasinya
mengikuti lifecycle sesi sehingga tidak memerlukan modul navigasi.

Telusuri [BusinessContextService](lib/src/application/business_context_service.dart)
dan [BusinessContextLoader](lib/src/application/business_context_loader.dart).
Gunakan [gasione_plugin_business_context.dart](lib/gasione_plugin_business_context.dart)
sebagai entry point. [Alur auth dan business context](../../docs/startup-flow.md#auth-dan-business-context)
