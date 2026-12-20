# Design system mobile

Gunakan API publik [core-ui](../core-ui/lib/gasione_core_ui.dart) untuk komponen
bersama. UI dan aturan domain spesifik tetap dimiliki package fitur.

## Tema dan token

Host memasang `AppTheme.light()`. `AppTheme.dark()` tersedia di core-ui untuk
komponen dan pengujian. Komponen mengambil warna dengan `context.appColors`,
tipografi dari `AppTypography.of(context)`, jarak dari `AppSpacing`, dan radius
dari `AppRadius`. Gunakan `AppSemanticColors` untuk status sukses, peringatan,
dan informasi.

Atur varian, state interaksi, dan ukuran di komponen pemiliknya. Input bersama
memakai `AppInputStyle`. Nilai token ada di [foundations](../core-ui/lib/src/design_system/foundations).
`LegacyTheme` diterapkan pada Home, route, dan dialog EPC.

## Pilihan komponen

| Kebutuhan | Gunakan |
| --- | --- |
| Tombol, teks, input | `AppButton`, `AppText`, `AppLabel`, dan `App*FormField` |
| Aksi teks ringkas pada header kartu, misalnya View All | `AppButton.link(compact: true, ...)` |
| Navigasi dan identitas | `AppTopBar`, `AppInitialAvatar`, `AppIconTile` |
| PIN dan OTP | `AppPinDots`, `AppNumericPinPad`, `AppOtpCodeField` |
| Loading konten atau daftar | `AppSkeleton` atau progress inline |
| Operasi yang perlu menahan interaksi | `AppLoading` |
| Feedback singkat | `AppSnackbar` |
| Peringatan inline | `AppWarningBanner` |
| Area kosong atau gagal dengan retry | `AppEmptyView` atau `AppErrorView` |
| Konfirmasi, hasil tindakan, atau modal | `AppConfirmDialog`, `AppResultContent`, `AppResultPage`, `AppResultDialog`, atau `AppResultSheet` |
| Startup, akses perangkat, update wajib | `AppSplashPage`, `AppDeviceAccessDeniedPage`, dan `AppUpdateRequiredPage` |
| Pemilihan data referensi | `AppPickerFormField` dan picker bertipe dari `PickerScope` |
| Pilihan single/multiple dan sort | `showAppChoiceDialog`, `showAppSortDialog`, `AppSortOption` |
| Section form dan nilai detail | `AppFormSection`, `AppDetailValue`, `AppSummaryFields`, `AppSummaryFieldRow` |
| Lampiran dan custom field | `AttachmentsField`, `AttachmentsView`, `showAttachmentDialog`, `CustomFieldsSection` |

Shell memasang `AppLoading.init()`. Saat membuka overlay dari aksi pengguna,
tutup di `finally` supaya layar bisa dipakai lagi setelah operasi gagal.

```dart
await AppLoading.show(status: AppLocalizations.of(context).loading);
try {
  await save();
} finally {
  await AppLoading.dismiss();
}
```

Petakan `Failure` ke pesan terlokalisasi lewat `localizedMessage`. Untuk error
validasi, tampilkan pesan dekat input terkait. Pesan bersama berada di ARB
core-ui, dan label bisnis berada di ARB fitur.

## Branding dan request workspace

`AppBrandMark` memakai `core-ui/assets/branding/logo.png` untuk splash dan
header auth. Splash hanya menampilkan status persiapan atau retry. Timer,
pemeriksaan perangkat, dan pemilihan halaman dimiliki host.
[Referensi layar Pre-Home](pre-home-references/README.md)

Untuk fitur pengajuan, gunakan `RequestWorkspacePage` dan pasok card,
filter, serta repository. Halaman ini merakit `RequestWorkspace`,
`RequestListCubit`, dan `RequestSelectionCubit` untuk daftar, filter,
pagination, dan aksi massal. Lihat [implementasi WFH](../plugins/time_attendance/lib/src/features/work_from_home/presentation/pages/work_from_home_page.dart).
