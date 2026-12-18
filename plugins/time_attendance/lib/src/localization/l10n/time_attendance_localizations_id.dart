// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'time_attendance_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class TimeAttendanceLocalizationsId extends TimeAttendanceLocalizations {
  TimeAttendanceLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get workFromHome => 'Kerja Jarak Jauh';

  @override
  String get flexHour => 'Jam Kerja Fleksibel';

  @override
  String get newFlexHour => 'Pengajuan Jam Kerja Fleksibel Baru';

  @override
  String get editFlexHour => 'Ubah Jam Kerja Fleksibel';

  @override
  String get searchFlexHourRequests => 'Cari pengajuan jam kerja fleksibel';

  @override
  String get workSchedule => 'Jadwal kerja';

  @override
  String get effectivePeriod => 'Periode berlaku';

  @override
  String get attendanceCorrection => 'Koreksi Kehadiran';

  @override
  String get newAttendanceCorrection => 'Pengajuan Koreksi Kehadiran Baru';

  @override
  String get editAttendanceCorrection => 'Ubah Koreksi Kehadiran';

  @override
  String get searchAttendanceCorrectionRequests =>
      'Cari pengajuan koreksi kehadiran';

  @override
  String get attendanceDate => 'Tanggal kehadiran';

  @override
  String get checkIn => 'Check-in';

  @override
  String get checkOut => 'Check-out';

  @override
  String get correctionType => 'Jenis koreksi';

  @override
  String get checkInAndCheckOut => 'Check-in dan check-out';

  @override
  String get attendanceDetails => 'Kehadiran';

  @override
  String get recordedAttendance => 'Kehadiran tercatat';

  @override
  String get recordedAttendanceUnavailable => 'Gagal memuat kehadiran tercatat';

  @override
  String get invalidCheckOut => 'Waktu check-out harus setelah check-in';

  @override
  String get shift => 'Shift';

  @override
  String get chooseShift => 'Pilih shift';

  @override
  String get submissions => 'Pengajuan';

  @override
  String get approvals => 'Persetujuan';

  @override
  String get newRequest => 'Pengajuan baru';

  @override
  String get newWorkFromHome => 'Pengajuan Kerja Jarak Jauh Baru';

  @override
  String get requestNumber => 'Nomor pengajuan';

  @override
  String get employee => 'Karyawan';

  @override
  String get assignment => 'Ajukan untuk karyawan lain';

  @override
  String get assignee => 'Karyawan yang ditugaskan';

  @override
  String get dateFrom => 'Tanggal mulai';

  @override
  String get dateTo => 'Tanggal selesai';

  @override
  String get duration => 'Durasi';

  @override
  String get days => 'hari';

  @override
  String get day => 'hari';

  @override
  String submittedAt(String date) {
    return 'Diajukan $date';
  }

  @override
  String waitingFor(String name) {
    return 'Menunggu $name';
  }

  @override
  String submittedBy(String name) {
    return 'Diajukan oleh $name';
  }

  @override
  String get workingLocation => 'Lokasi kerja';

  @override
  String get location => 'Lokasi';

  @override
  String get description => 'Deskripsi';

  @override
  String get requiredField => 'Wajib diisi';

  @override
  String get invalidDateRange =>
      'Tanggal selesai tidak boleh sebelum tanggal mulai';

  @override
  String get durationUnavailable => 'Durasi tidak dapat dihitung';

  @override
  String get filterStatus => 'Filter status';

  @override
  String get status => 'Status';

  @override
  String get period => 'Periode';

  @override
  String get allTime => 'Semua waktu';

  @override
  String get thisMonth => 'Bulan ini';

  @override
  String get last30Days => '30 hari terakhir';

  @override
  String get thisYear => 'Tahun ini';

  @override
  String get customRange => 'Rentang khusus';

  @override
  String get searchRequests => 'Cari pengajuan kerja jarak jauh';

  @override
  String get newestFirst => 'Terbaru';

  @override
  String get oldestFirst => 'Terlama';

  @override
  String get earliestWorkDate => 'Tanggal kerja terawal';

  @override
  String get latestWorkDate => 'Tanggal kerja terbaru';

  @override
  String get allStatuses => 'Semua status';

  @override
  String get pendingApproval => 'Menunggu persetujuan';

  @override
  String get applyFilter => 'Terapkan filter';

  @override
  String get edit => 'Ubah';

  @override
  String get editWorkFromHome => 'Ubah Pengajuan Kerja Jarak Jauh';

  @override
  String get pullBack => 'Tarik kembali';

  @override
  String get revoke => 'Ajukan pencabutan';

  @override
  String get approve => 'Setujui';

  @override
  String get reject => 'Tolak';

  @override
  String get sendBack => 'Kembalikan';

  @override
  String get actionDialogBack => 'Kembali';

  @override
  String get actionDialogKeepIt => 'Pertahankan';

  @override
  String get cancelRequestConfirmationMessage =>
      'Pembatalan ini bersifat permanen. Anda perlu membuat pengajuan baru.';

  @override
  String get rejectRequestTitle => 'Tolak pengajuan ini?';

  @override
  String get rejectRequestMessage =>
      'Beri tahu pemohon alasannya. Alasan dicatat di pengajuan dan dapat dibaca oleh HR.';

  @override
  String get rejectRequestHint => 'Alasan penolakan';

  @override
  String get sendBackRequestTitle => 'Kembalikan untuk diperbaiki?';

  @override
  String get sendBackRequestMessage =>
      'Pengajuan dikembalikan ke pemohon untuk diperbaiki dan diajukan ulang. Pengajuan hilang dari antrean Anda sampai diajukan kembali.';

  @override
  String get sendBackRequestHint => 'Apa yang perlu diperbaiki?';

  @override
  String get pullBackRequestTitle => 'Tarik pengajuan ini?';

  @override
  String get pullBackRequestMessage =>
      'Pengajuan kembali ke Anda agar bisa diedit dan diajukan ulang. Pemberi persetujuan tidak bisa melihatnya setelah ditarik.';

  @override
  String get revokeApprovalTitle => 'Cabut persetujuan ini?';

  @override
  String get revokeApprovalMessage =>
      'Persetujuan Anda dicabut dan pengajuan ditutup dengan status Dibatalkan. Alasannya disampaikan kepada pemohon dan dicatat di pengajuan untuk HR.';

  @override
  String get revokeApprovalHint => 'Apa alasan pencabutannya?';

  @override
  String get confirmRevoke => 'Cabut';

  @override
  String get workflowHistory => 'Riwayat workflow';

  @override
  String get requestDetails => 'Detail pengajuan';

  @override
  String get actionSucceeded => 'Pengajuan berhasil diperbarui';

  @override
  String get noSendBackTarget =>
      'Pengajuan ini tidak dapat dikembalikan ke pemohon.';

  @override
  String get loadFormFailed => 'Form pengajuan tidak dapat disiapkan';

  @override
  String get loadHistoryFailed => 'Riwayat workflow tidak dapat dimuat';

  @override
  String get loadCustomFieldsFailed =>
      'Label kolom tambahan tidak dapat dimuat';

  @override
  String get attachments => 'Lampiran';

  @override
  String get requestedFor => 'Pengajuan untuk';

  @override
  String get self => 'Diri sendiri';

  @override
  String get chooseAssignee => 'Pilih karyawan';

  @override
  String get dates => 'Periode';

  @override
  String get dateRange => 'Rentang tanggal';

  @override
  String get chooseDateRange => 'Ketuk untuk memilih';

  @override
  String get workLocationSection => 'Tempat bekerja';

  @override
  String get chooseWorkingLocation => 'Pilih lokasi kerja';

  @override
  String get locationDetail => 'Detail lokasi (opsional)';

  @override
  String get locationDetailHint => 'Lantai atau alamat lengkap jika diperlukan';

  @override
  String get reasonAndAttachment => 'Alasan dan lampiran';

  @override
  String get reason => 'Alasan';

  @override
  String get reasonHint => 'Tulis alasan pengajuan';

  @override
  String get additionalInformation => 'Informasi tambahan';

  @override
  String get approvalFlowAfterSubmit =>
      'Alur persetujuan akan tampil setelah pengajuan dikirim.';
}
