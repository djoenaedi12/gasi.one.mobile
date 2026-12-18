# Arsitektur dan startup

## Batas package

```text
platform-app → package fitur, core-api, core-starter, core-ui
package fitur → core-api, core-starter, core-ui
core-starter → core-api
core-ui → core-api
```

Panggil package lain melalui barrel publik. Fitur berkomunikasi lewat kontrak
bersama dan dependency yang diberikan host. Core dan fitur baru bebas dari
dependency EPC. Host mengakses EPC lewat `package:epeoplecare/legacy_epc.dart`.
[EPC dan batas kompatibilitas](migration-cleanup.md)

## Startup

Satu `MaterialApp` dan satu Navigator dipasang oleh `AppShell`. `StartupGate`
menampilkan splash minimal dua detik sambil menjalankan persiapan dan restore.
Retry memakai layanan platform yang sudah berhasil dibuat. `AppRestart`
membuat ulang shell dengan layanan platform yang sama.

1. `AppDependencies` menyiapkan preferences, runtime perangkat, locale, CA,
   dan notifikasi.
2. Shell memeriksa integritas perangkat dan versi minimum sebelum membuat
   layanan auth.
3. Shell membuat `SessionCoordinator` dan merakit kontribusi fitur, kemudian
   memulihkan sesi.
4. Hasil restore membuka company selection, login, verifikasi, atau Home sesuai
   kesiapan sesi dan EPC.

Update wajib membaca `GASIONE_MINIMUM_SUPPORTED_VERSION` dari konfigurasi build,
misalnya `--dart-define=GASIONE_MINIMUM_SUPPORTED_VERSION=4.15.0`.
`GASIONE_FORCE_UPDATE_VERSION` tetap diterima sebagai fallback. Build tanpa
konfigurasi minimum melanjutkan startup.

[AppShell](../platform-app/lib/app/app_shell.dart) ·
[StartupGate](../platform-app/lib/app/startup/startup_gate.dart)

## Auth dan business context

`AuthSession` memiliki alur kredensial, MFA, dan verifikasi. `AccountSessionManager`
mengelola tambah dan pindah akun beserta rollback. `SessionCoordinator`
menghubungkan hasil auth dengan `BusinessContextService` dan navigasi.
Pembuatan API client, token refresh, dan penyimpanan sesi memakai infrastruktur
bersama di `core-starter`.

`BusinessContextService` menerbitkan satu snapshot company, user, employee, dan
permission setelah memvalidasi identitas sesi. Fitur membaca snapshot tersebut
melalui `BusinessContextProvider.activeContext` dan dapat berlangganan
`contextChanges`. Registrasi push dikerjakan setelah snapshot aktif. Saat sesi
diganti, context lama dibersihkan dan hasil yang tertunda digugurkan.

Home dan route EPC menunggu handoff snapshot ke `LegacyEpcModule`. Handoff
berjalan di latar. Kegagalan bridge menampilkan Retry untuk halaman EPC,
sementara fitur baru dapat memakai sesi utama dan business context yang siap.

[AuthSession](../plugins/auth/lib/src/application/auth_session.dart) ·
[SessionCoordinator](../platform-app/lib/app/session/session_coordinator.dart) ·
[BusinessContextService](../plugins/business_context/lib/src/application/business_context_service.dart)

## Navigasi

`AppFeatureRegistry` menggabungkan route, picker, resolver notifikasi, dan
lokalisasi yang disumbangkan modul. Shell memeriksa akses ke route fitur.
Route terlindungi memerlukan sesi dan business context yang siap. Route EPC
memakai fallback `buildLegacyRoute` dan memerlukan bridge yang siap.
`NotificationNavigationCoordinator` memeriksa kesiapan sesi, company, dan
tujuan route sebelum navigasi.

[Panduan integrasi fitur](development.md#menghubungkan-halaman)
