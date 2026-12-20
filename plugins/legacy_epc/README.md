# legacy_epc

Halaman EPC yang belum dimigrasikan, beserta seluruh penyesuaian yang dibutuhkannya.
Host hanya mengimpor `lib/legacy_epc.dart`.

## Baseline sinkronisasi upstream

| Tahap | Versi EPC | Commit upstream | Tanggal commit |
| --- | --- | --- | --- |
| Snapshot awal (`epc.client.mobile`) | 4.15.0+134 | `6bb3a810c8` | 14 Agustus 2026 |
| Sinkronisasi terakhir (`epc.client.mobile-main`) | 4.17.0+146 | `e28225630b1f2d686bcde2c972e58d96860ed89d` | 10 Desember 2026 |

Commit terakhir berjudul `feat: Flexy Benefit (#81)`. Sinkronisasi mencakup fitur
bisnis, shared component, i18n, platform, auth, business context, dan Secure Storage.
Integrasi auth dan storage mengikuti arsitektur GASI One. Versi `pdfx` yang
digunakan tetap 2.11.0 sesuai keputusan integrasi.

Status per 19 Desember 2026, penyesuaian yang disepakati telah selesai. Pengujian
migrasi dan integrasi storage lulus 92 test, dengan analyzer bersih. Pengujian
upgrade pada real device dan native build masih belum dilakukan.

Untuk sinkronisasi berikutnya, gunakan commit upstream terakhir di atas sebagai
acuan perbandingan agar perubahan baru dapat ditinjau bersama penyesuaian lokal.

## Integrasi GASI One

- `src/legacy_epc_module.dart`: menerima layanan auth/runtime/notifikasi dari host,
  memasang callback settings/PIN/account, membuka Home, menjalankan update check,
  dan menyiapkan Config dari BusinessContext baru.
- `src/legacy_theme.dart`: typography dan default widget lama, terpisah dari AppTheme.
- `src/legacy_routes.dart`: route fitur bisnis yang masih EPC.
- `assets/img`, `assets/i18n`: asset lama, diakses melalui `packages/epeoplecare/`.

Lokalisasi didaftarkan langsung oleh platform-app selama pemanggil .tr() masih
ada. Restart diterima melalui callback host; legacy tidak membuat shell aplikasi.
Tema lama dipasang pada Home, named route EPC, dan dialog AlertProvider di dalam
package ini. Host tidak memasang tema EPC untuk seluruh aplikasi; halaman auth
dan fitur baru memakai AppTheme serta style komponennya sendiri.

Tidak ada import platform-app. Package ini boleh memakai API publik fitur baru
untuk menghubungkan halaman lama; fitur baru dan core tidak mengimpor EPC.
Penanda TRANSITION menunjukkan bagian yang dihapus bersama pemanggil lamanya.
Pre-home tetap memakai AuthSession dan BusinessContextService. Satu handoff,
`installBusinessContext`, menyiapkan company/session/model Config untuk Home dan
fitur existing. Legacy tidak mengulang restore auth, user lookup, device binding,
atau registrasi push. Home, Settings, dan route fitur lain tetap memakai UI lama.

Bridge context, transport auth tambahan, dan adapter token tanpa pemanggil sudah
dihapus. Repair URL installed tetap ditangani AuthSession sebelum handoff.
Preferences, credential, dan data user memakai key aplikasi existing melalui
SecurePreferences dari core-starter. Host menyelesaikan migrasi saat startup
dan memasang instance yang sama untuk provider legacy.

Jalankan tes dari direktori ini dengan `flutter test`. Script root
`bash tool/verify.sh` juga menjalankannya. Test mencakup binding auth/PIN, handoff
context ke Home, penolakan sesi yang tidak cocok, pembatalan handoff saat
clear/restart, serta tema lama.

Perubahan ini merapikan integrasi, bukan memindahkan seluruh fitur lama.
Attendance beserta request-nya masih memakai route existing sampai halaman baru
siap menggantikannya. Home dan check-in/out tetap existing; check-in/out tidak
diubah pada perapian ini. Fitur lain dapat tetap dibuka dari Home melalui named
route tanpa registrasi plugin tambahan di host.
