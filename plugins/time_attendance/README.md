# time_attendance

Vertical slice Work From Home, Flex Hour, dan Attendance Correction mencakup submission/approval,
summary, detail, form, lampiran, custom field, dan aksi workflow.

| Fitur | Route |
| --- | --- |
| Attendance | `/time-attendance/attendance` |
| Work From Home | `/time-attendance/work-from-home` |
| Flex Hour (Flexi Time) | `/time-attendance/flex-hour` |
| Attendance Correction | `/time-attendance/correction` |
| Form Correction | `/time-attendance/correction/form?date=2026-12-18` |

Correction mengirim `correction_type` (`CHECK_IN`, `CHECK_OUT`, `BOTH`)
dan nilai `null` untuk waktu yang tidak dikoreksi. API perlu mendukung kontrak ini.
Filter Correction type menggunakan parameter `correctionType.in` dengan nilai enum berulang.
Calendar dapat membuka form langsung menggunakan `TimeAttendanceRoutes.correctionFormFor(date)`.
Parameter `date` mengisi tanggal absensi, dan form mengambil check-in serta check-out aktual untuk karyawan yang dipilih.

## Attendance My Team

Today's roster menggunakan subordinate level 1 dan transaksi attendance
dengan filter beberapa `employee.id`. Sementara endpoint schedule bulk belum
tersedia, `generateShiftWithSchedule` dipanggil berurutan per employee untuk
tanggal hari ini, dengan jeda 200 ms (rate limit server 10 request/detik).
Flex Hour dan Correction approved diambil berdasarkan tanggal, kemudian
dicocokkan dengan `assignee.id` bila assignment aktif atau `employee.id`
untuk pengajuan sendiri. Public holiday diambil sekali, dengan memperhatikan
`override_public_holiday` masing-masing schedule.

## Pengembangan fitur request

Gunakan `RequestWorkspacePage`, `RequestFormPage`, `RequestDetailFields`, dan
`ApiWorkflowRequestRepository` dari core packages untuk alur pengajuan bersama.
Folder `shared/requests/` menyediakan model tanggal, mapping tanggal API,
`AttendanceFormCubit`, dan card khusus attendance. Fitur mendefinisikan nilai
input, validasi bisnis, endpoint, filter tambahan, dan tampilan yang spesifik.
Lihat [core-ui](../../core-ui/README.md) untuk alur request lintas plugin.

[TimeAttendanceFeatureModule](lib/src/time_attendance_feature_module.dart) mendaftarkan route
dan lokalisasi. Lihat [status cutover EPC](../../docs/migration-cleanup.md#pemilik-alur-saat-ini).
