# GASI:One mobile

Aplikasi Flutter untuk Android dan iOS. `platform-app` adalah aplikasi yang
dibuild. Workspace ini memuat alur company, login, MFA, akun, recovery, dan
verifikasi lokal. Attendance (Me dan My Team), Work From Remote, Flexi Time,
dan Attendance Correction tersedia sebagai route fitur. Home, Settings, dan
menu bisnis yang masih aktif memakai EPC selama migrasi.

## Jalankan aplikasi

Gunakan versi Flutter yang dipakai [CI](.github/workflows/quality.yml). Jalankan
perintah berikut dari root repository.

```bash
flutter pub get
cd platform-app
flutter run
```

Untuk memakai simulasi perangkat saat development, buka folder
`gasi.one.mobile` di VS Code atau Android Studio lalu pilih **Debug Lokal**.
Dari terminal, jalankan `flutter run --dart-define=DEV_MOCK_DEVICE_SECURITY=true`
di `platform-app`. Debug tanpa flag, profile, dan release memakai inspeksi
perangkat asli.

Untuk menguji layar wajib update dengan simulasi perangkat, jalankan dari
`platform-app`. Pilih versi minimum yang lebih tinggi dari versi aplikasi,
misalnya `4.17.1` saat menguji versi `4.17.0`.

```bash
flutter run \
  --dart-define=DEV_MOCK_DEVICE_SECURITY=true \
  --dart-define=GASIONE_MINIMUM_SUPPORTED_VERSION=4.17.1
```

Dua flag ini dapat dipakai terpisah. [Alur pemeriksaan saat startup](docs/startup-flow.md#startup)

Dari root, jalankan `bash tool/verify.sh` untuk memeriksa format, batas package,
analyzer, dan tes.

## Peta workspace

| Package | Tanggung jawab |
| --- | --- |
| `platform-app` | Startup, lifecycle sesi, registrasi fitur, dan konfigurasi native |
| `core-api` | Kontrak dan tipe bersama seperti `AuthProvider`, `Result`, dan query request |
| `core-starter` | HTTP, token, storage, layanan perangkat, dan adapter data |
| `core-ui` | Design system, lokalisasi bersama, picker, dan Cubit untuk workspace request |
| `plugins/auth` | Company selection, kredensial, MFA, akun, recovery, dan verifikasi |
| `plugins/business_context` | Snapshot user/perusahaan, permission, timezone, dan registrasi push |
| `plugins/time_attendance` | Halaman Attendance serta alur pengajuan Work From Remote, Flexi Time, dan Attendance Correction |
| `plugins/legacy_epc` | Home, Settings, route bisnis lama, dan adapter kompatibilitas EPC |

## Panduan

- **Mengembangkan fitur** — setup, Cubit, integrasi route, lokalisasi, tes, dan build. [Panduan pengembangan](docs/development.md)
- **Menelusuri alur aplikasi** — startup, autentikasi, business context, dan navigasi. [Arsitektur dan startup](docs/startup-flow.md)
- **Membuat UI** — token, komponen, picker, dan feedback. [Design system](docs/design-system.md)
- **Memindahkan fitur EPC** — status route, kompatibilitas, cutover, dan verifikasi rilis. [Migrasi EPC](docs/migration-cleanup.md)
