# time_attendance

Vertical slice Work From Home, Flex Hour, dan Attendance Correction mencakup submission/approval,
summary, detail, form, lampiran, custom field, dan aksi workflow.

| Fitur | Route |
| --- | --- |
| Work From Home | `/time-attendance/work-from-home` |
| Flex Hour (Flexi Time) | `/time-attendance/flex-hour` |
| Attendance Correction | `/time-attendance/correction` |
| Form Correction | `/time-attendance/correction/form?date=2026-12-18` |

Correction mengirim `correction_type` (`CHECK_IN`, `CHECK_OUT`, `BOTH`)
dan nilai `null` untuk waktu yang tidak dikoreksi. API perlu mendukung kontrak ini.
Filter Correction type menggunakan parameter `correctionType.in` dengan nilai enum berulang.
Calendar dapat membuka form langsung menggunakan `TimeAttendanceRoutes.correctionFormFor(date)`.
Parameter `date` mengisi tanggal absensi, dan form mengambil check-in serta check-out aktual untuk karyawan yang dipilih.

## Pengembangan fitur request

Gunakan komponen di `shared/requests/` untuk fitur pengajuan attendance berikutnya.

- `AttendanceRequestWorkspacePage` mengatur submission, approval, filter, badge, pagination,
  navigasi summary dan detail, serta bulk action. Fitur menyediakan field dan filter khusus.
- `AttendanceRequestFormPage` dan `AttendanceFormCubit` mengatur create/edit, assignment,
  attachment, custom field, perubahan form, draft, submit, serta approval flow.
  Fitur menyediakan nilai input, validasi, dan mapping draft khusus.
- `AttendanceRequestCard`, `AttendanceRequestCardSkeleton`, dan `AttendanceRequestDetailFields`
  mengatur tampilan bersama. Fitur menyediakan konten yang spesifik.
- Gunakan `AppDateRangeFormField`, `showRequestChoiceDialog`, dan
  `RequestFilterDefinition.choice/multiSelectReference` dari core-ui untuk input serta filter.
  `RequestListCard` dan `RequestDetailValue` dapat digunakan lintas plugin.

[TimeAttendanceFeatureModule](lib/src/time_attendance_feature_module.dart) mendaftarkan route
dan lokalisasi. Lihat [status cutover EPC](../../docs/migration-cleanup.md#pemilik-alur-saat-ini).
