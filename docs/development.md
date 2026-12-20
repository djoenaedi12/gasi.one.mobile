# Pengembangan mobile

## Setup dan pemeriksaan

Pakai versi Flutter yang dipin di [CI](../.github/workflows/quality.yml) dan
SDK yang ditetapkan di [pubspec workspace](../pubspec.yaml). Android memerlukan
Android SDK dan JDK 17. Build iOS berjalan di macOS dengan Xcode dan CocoaPods.
Gunakan `flutter doctor` dan `flutter devices` untuk memeriksa lingkungan lokal.

Ikuti [README](../README.md) untuk menjalankan aplikasi. Jalankan perintah
verifikasi dari root workspace.

```bash
bash tool/verify.sh
(cd plugins/time_attendance && flutter test)
(cd core-ui && flutter test test/requests)
```

CI memakai `tool/verify.sh` untuk memeriksa format, arsitektur, analyzer, dan tes
per package, termasuk tes integrasi EPC. Gunakan `--format` untuk memformat
file yang diperiksa skrip atau `--apk` untuk menambahkan build Android debug.

## Menambah fitur

Pilih lokasi berdasarkan pemilik alur bisnis.

| Yang ditambahkan | Letak kode dan cara menghubungkannya |
| --- | --- |
| Feature dalam plugin yang sudah ada | Buat `lib/src/features/<fitur>/` di plugin pemilik. Untuk entry point dari luar fitur, tambahkan route pada modul plugin yang sama. Contohnya Flex Hour di `time_attendance`. |
| Kode yang dipakai beberapa feature dalam satu plugin | Simpan di `lib/src/shared/`. Contohnya `time_attendance/lib/src/shared/requests/` untuk form dan card pengajuan attendance. |
| Plugin baru | Buat package `plugins/<nama>` dengan `name: gasione_plugin_<nama>` dan `resolution: workspace`. Daftarkan di pubspec root dan dependency host, lalu ekspor API publik melalui `lib/gasione_plugin_<nama>.dart`. Host merakit dependency plugin. |

Plugin yang menyediakan halaman menyumbangkan route melalui `AppFeatureModule`.
Plugin layanan juga dapat memakai `lib/src/application/`, `domain/`, dan
`data/` langsung. Contohnya [business_context](../plugins/business_context/README.md)
yang dibuat oleh host untuk menyediakan konteks sesi.

### Struktur folder dan file

Berikut sebagian isi plugin `time_attendance`. Gunakan feature
`work_from_home` sebagai contoh saat menambahkan fitur pengajuan sejenis.

```text
plugins/time_attendance/
├── pubspec.yaml
├── lib/
│   ├── gasione_plugin_time_attendance.dart
│   └── src/
│       ├── time_attendance_routes.dart
│       ├── time_attendance_feature_module.dart
│       ├── localization/l10n/
│       ├── shared/requests/
│       └── features/work_from_home/
│           ├── domain/
│           │   ├── entities/work_from_home.dart
│           │   └── repositories/work_from_home_repository.dart
│           ├── data/
│           │   ├── models/work_from_home_model.dart
│           │   └── repositories/work_from_home_repository_impl.dart
│           └── presentation/
│               ├── pages/work_from_home_form_page.dart
│               ├── cubits/work_from_home_form_cubit.dart
│               └── widgets/work_from_home_card.dart
└── test/
    ├── time_attendance_feature_module_test.dart
    └── features/work_from_home/work_from_home_flow_test.dart
```

Untuk perubahan pada payload API, mulai dari `data/models/`. Jika operasi
repository berubah, definisikan kontraknya di `domain/repositories/` dan
implementasinya di `data/repositories/`. Untuk perubahan form, letakkan
layout di `presentation/pages/` dan transisi state di `presentation/cubits/`.
Widget khusus satu feature, seperti kartu WFH, berada di
`presentation/widgets/`. Untuk tombol, input, dan komponen UI umum,
gunakan komponen bersama dari [core-ui](../core-ui/README.md).

Tambahkan folder ketika ada kode yang memerlukannya. Misalnya, feature
`company` di plugin auth memisahkan akses lokal dan remote di
`data/datasources/`, sedangkan feature `help` cukup memiliki
`presentation/pages/`.

Gunakan Cubit dengan state immutable untuk alur fitur. `BlocBuilder` merender
state, sedangkan `BlocListener` menangani efek seperti navigasi atau pesan.
`TextEditingController` dan `TabController` tetap berada di widget. Berikan
dependency melalui constructor dan tutup Cubit saat pemilik lifecycle
dilepas. Gunakan hasil bertipe `Result<T>` untuk operasi yang dapat gagal.

Pisahkan file saat tanggung jawabnya mulai berkembang sendiri, seperti state
form dan layout. Gunakan `snake_case` dan nama yang menunjukkan peran file.
[Contoh form WFH](../plugins/time_attendance/lib/src/features/work_from_home/presentation/cubits/work_from_home_form_cubit.dart)

Dari root mobile, jalankan `dart run tool/check_architecture.dart` untuk
memeriksa batas import dan konvensi plugin. Pemeriksaan mencakup entry point
publik, nama file di folder seperti `presentation/pages/` dan
`data/repositories/`, serta dependensi antar-layer. CI menjalankan pemeriksaan
yang sama. Registrasi route diperiksa terpisah lewat tes modul.
[Aturan arsitektur](../tool/architecture_rules.dart) ·
[Contoh tes route plugin](../plugins/time_attendance/test/time_attendance_feature_module_test.dart)

## Menghubungkan halaman

Buka halaman internal fitur dengan `Navigator.push` dan `MaterialPageRoute`.
Gunakan named route untuk entry point yang dipanggil berdasarkan nama dari host,
menu, link, atau notifikasi. Host memeriksa akses pada jalur named route.

1. Simpan path di `lib/src/<plugin>_routes.dart` dengan namespace plugin,
   misalnya `/time-attendance/work-from-home`.
2. Pasangkan path dengan builder halaman di `routes` milik
   `lib/src/<plugin>_feature_module.dart`. Modul juga dapat menyediakan
   picker, resolver notifikasi, delegate, dan daftar locale.
3. Untuk plugin UI baru, ekspor modul dan konstanta route dari barrel package,
   lalu tambahkan instance modul ke `AppFeatureRegistry` di
   `AppShell._configureNavigation`. Untuk plugin yang sudah terdaftar, host
   mengambil tambahan route dari modul yang sama.

Gunakan `publicRoutes` hanya untuk entry point yang perlu dibuka sebelum
login, seperti reset password. Daftarkan path tanpa query atau fragment.
Halaman dapat membaca arguments dan query dari `ModalRoute.settings`.
[Contoh modul Time & Attendance](../plugins/time_attendance/lib/src/time_attendance_feature_module.dart) ·
[Perakitan host](../platform-app/lib/app/app_shell.dart)

## Lokalisasi

Simpan pesan bersama di `core-ui` dan pesan fitur di package pemiliknya. Edit
ARB Indonesia dan Inggris, lalu jalankan `flutter gen-l10n` dari package yang
memiliki `l10n.yaml`. Contoh dari root workspace.

```bash
(cd core-ui && flutter gen-l10n)
(cd plugins/auth && flutter gen-l10n)
(cd plugins/time_attendance && flutter gen-l10n)
```

## Build dan rilis

Jalankan build dari `platform-app`. Application ID, bundle ID, versi Store,
konfigurasi Firebase, dan native permissions dimiliki package ini.

```bash
flutter build apk --debug
flutter build appbundle --release
flutter build ipa --release
```

Android release membaca `android/key.properties` dan keystore yang dirujuknya.
Cocokkan sertifikat distribusi dengan pemeriksaan integritas di `MainActivity`.
Di iOS, validasi signing, entitlements, dan push pada build yang akan
didistribusikan. Simpan kredensial signing di luar Git.
[Checklist perangkat dan cutover](migration-cleanup.md#verifikasi-sebelum-rilis)
