# legacy_epc

Halaman EPC yang belum dimigrasikan, beserta seluruh penyesuaian yang dibutuhkannya.
Host hanya mengimpor `lib/legacy_epc.dart`.

Baseline sinkronisasi legacy menggunakan source `mobile/epc.client.mobile` versi **4.15.0**.
Indikasi commit sumber `6bb3a810c8` (14 Agustus 2026, Upgrade GPC Mobile Target SDK 36).
Timestamp file cocok dengan waktu commit dan `targetSdk` bernilai 36; hash belum
dapat diverifikasi langsung karena folder source tidak memiliki metadata Git.
Snapshot sumber masih menyimpan sesi dan PIN di `SharedPreferences`, sebelum
perubahan secure storage pada legacy upstream yang lebih baru.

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
Preferences, credential, dan data user tetap memakai key existing.

Jalankan tes dari direktori ini dengan `flutter test`. Script root
`bash tool/verify.sh` juga menjalankannya. Test mencakup binding auth/PIN, handoff
context ke Home, penolakan sesi yang tidak cocok, pembatalan handoff saat
clear/restart, serta tema lama.

Perubahan ini merapikan integrasi, bukan memindahkan seluruh fitur lama.
Attendance beserta request-nya masih memakai route existing sampai halaman baru
siap menggantikannya. Home dan check-in/out tetap existing; check-in/out tidak
diubah pada perapian ini. Fitur lain dapat tetap dibuka dari Home melalui named
route tanpa registrasi plugin tambahan di host.
