# Migrasi EPC

## Pemilik alur saat ini

| Alur | Implementasi yang dipakai |
| --- | --- |
| Company selection, login, MFA, recovery, akun, dan verifikasi lokal | `plugins/auth` |
| User aktif, permission, timezone, dan registrasi push | `plugins/business_context` |
| Home, Settings, check-in/out, dan menu bisnis existing | `plugins/legacy_epc` |
| Attendance (Me dan My Team) | `plugins/time_attendance` menyediakan `/time-attendance/attendance` untuk ringkasan, log, dan roster tim. |
| Work From Home baru | `plugins/time_attendance` menyediakan `/time-attendance/work-from-home`. Route `/module/attendance/wfh` masih membuka EPC. |
| Flex Hour baru | `plugins/time_attendance` menyediakan `/time-attendance/flex-hour`. Route `/module/attendance/flex-hour` masih membuka EPC. |
| Attendance Correction baru | `plugins/time_attendance` menyediakan `/time-attendance/correction`. Route `/module/attendance/correction` masih membuka EPC. |

Host meneruskan data sesi ke satu adapter `LegacyEpcModule`. Adapter memiliki
callback Settings, tema EPC, dan pemetaan ke `Config`. Aset serta terjemahan
lama memakai prefix `packages/epeoplecare/`.
[Entry point EPC](../plugins/legacy_epc/lib/legacy_epc.dart) ·
[Referensi Pre-Home](pre-home-references/README.md)

## Cutover per fitur

1. Catat route yang dipanggil menu server, link, dan notifikasi. Cakup list,
   detail, form, approval, serta permission yang berlaku.
2. Hubungkan entry point ke modul baru melalui host. Catat keputusan route
   dan cara rollback dalam perubahan cutover.
3. Uji alur lama dan baru dengan akun serta data yang sama, termasuk pergantian
   perusahaan, kegagalan request, dan buka ulang aplikasi.
4. Hapus fallback dan adapter sementara setelah konsumen terakhir pindah dan
   rilis yang membawa pengganti stabil. Rollback memakai kontrak penyimpanan
   sesi yang sama.

Penanda `TRANSITION[LEGACY-*]` melacak adapter, route, tema, lokalisasi, loading,
dan integrasi auth/context EPC. Hapus penanda beserta kodenya setelah pemanggil
lamanya pindah. Penanda `COMPAT[*]` melindungi data instalasi dan konfigurasi
perangkat. Perubahan pada key company/account/token/PIN, URL tenant terpasang,
trust CA, atau channel notifikasi perlu rencana migrasi tersendiri.

## Kontrak yang perlu dikonfirmasi

| Area | Validasi yang masih diperlukan |
| --- | --- |
| Update wajib | Sumber angka minimum dan distribusi release. Versi minimum saat ini berasal dari konfigurasi build. |
| Aktivasi dan reset password | Alur undangan, aktivasi, dan verifikasi email. Konfirmasi expiry/resend dan rotasi token reset pada deployment. |
| Deep link native | Android App Links, iOS Associated Domains, dan delivery link ketika aplikasi ditutup atau aktif. |
| Sesi dan verifikasi | Batas sesi bisnis, aturan dan persistensi percobaan PIN, serta perubahan enrollment biometrik. |
| Notifikasi dan bantuan | Routing Tracker My Approval lintas akun, deregistrasi push, kontak HR, dan metadata jeda login. |
| Work From Home, Flex Hour, dan Attendance Correction | Cutover menu dan notifikasi ke route baru setelah alur pengguna tervalidasi. |

## Verifikasi sebelum rilis

- Jalankan `bash tool/verify.sh` dan build artefak release dari `platform-app`.
  Cocokkan sertifikat Play App Signing dengan pemeriksaan integritas Android.
- Di perangkat Android dan iOS, uji cold/warm start, restore, MFA/resend/reset,
  PIN dan biometrik, tambah/pindah akun, logout, expiry, dan bahasa ID/EN.
- Uji izin notifikasi, registrasi FCM, dan tap notifikasi saat aplikasi aktif
  maupun ditutup. Pada iOS, periksa signed entitlements, provisioning, APNs,
  Push Notifications, dan Background Modes untuk konfigurasi rilis.
- Uji alur yang memakai lokasi, kamera, lampiran, dan PDF. Uji check-in/out dan
  route EPC yang terdampak saat melakukan cutover.
- Cocokkan perilaku dengan backend deployment menggunakan akun uji. Simpan
  bukti pengujian dan status rollback pada perubahan cutover.
