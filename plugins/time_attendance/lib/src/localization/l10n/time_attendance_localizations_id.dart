// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'time_attendance_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class TimeAttendanceLocalizationsId extends TimeAttendanceLocalizations {
  TimeAttendanceLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get attendance => 'Kehadiran';

  @override
  String get me => 'Saya';

  @override
  String get myTeam => 'Tim Saya';

  @override
  String get attendanceTeamMembers => 'Anggota tim';

  @override
  String attendanceMembersCount(int count) {
    return '$count anggota';
  }

  @override
  String get attendancePresent => 'Hadir';

  @override
  String get attendanceEarlyOut => 'Pulang awal';

  @override
  String get attendanceNeedFollowUp => 'Perlu ditindaklanjuti';

  @override
  String get attendanceViewAllMembers => 'Lihat semua anggota';

  @override
  String get attendanceSearchEmployee => 'Cari nama karyawan';

  @override
  String get attendanceAll => 'Semua';

  @override
  String get attendanceNoTeamMembers => 'Tidak ada anggota tim';

  @override
  String get attendanceNoFollowUp => 'Tidak ada tindak lanjut';

  @override
  String get attendanceNoMatchingMembers => 'Tidak ada karyawan yang sesuai';

  @override
  String get attendanceToday => 'Hari ini';

  @override
  String get attendanceCheckedIn => 'Sudah check-in';

  @override
  String get attendanceNotCheckedIn => 'Belum check-in';

  @override
  String get attendanceCheckedOut => 'Sudah check-out';

  @override
  String get attendanceLog => 'Riwayat kehadiran';

  @override
  String get attendanceRecentLog => 'Riwayat terbaru';

  @override
  String get attendanceListView => 'Tampilan daftar';

  @override
  String get attendanceCalendarView => 'Tampilan kalender';

  @override
  String get attendanceViewAll => 'Lihat semua';

  @override
  String get attendanceRequestCorrection => 'Ajukan koreksi';

  @override
  String attendanceWorkingDays(String elapsed, String total) {
    return '$elapsed dari $total hari kerja';
  }

  @override
  String get attendanceLate => 'Terlambat';

  @override
  String get attendancePresentNoRecord => 'Hadir / Tanpa catatan';

  @override
  String get attendanceLateEarlyOut => 'Terlambat / Pulang awal';

  @override
  String get attendanceIncomplete => 'Tidak lengkap';

  @override
  String get attendanceOnTime => 'Tepat waktu';

  @override
  String get attendanceMissedCheckIn => 'Tidak check-in';

  @override
  String get attendanceMissedCheckOut => 'Tidak check-out';

  @override
  String get attendanceRecorded => 'Tercatat';

  @override
  String get attendanceInProgress => 'Berlangsung';

  @override
  String get attendanceNoRecord => 'Belum ada catatan';

  @override
  String get attendanceSelectPeriod => 'Pilih periode';

  @override
  String get attendancePreviousYear => 'Tahun sebelumnya';

  @override
  String get attendanceNextYear => 'Tahun berikutnya';

  @override
  String get attendancePreviousMonth => 'Bulan sebelumnya';

  @override
  String get attendanceNextMonth => 'Bulan berikutnya';

  @override
  String attendanceInOut(String checkIn, String checkOut) {
    return 'Masuk: $checkIn  Keluar: $checkOut';
  }

  @override
  String get attendancePublicHoliday => 'Hari libur';

  @override
  String get attendanceCollectiveLeave => 'Cuti bersama';

  @override
  String get attendanceDayOff => 'Hari libur';

  @override
  String get attendanceNoShift => 'Belum ada jadwal shift';

  @override
  String get attendanceScheduleUnavailable => 'Jadwal shift tidak tersedia';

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
  String get thisMonth => 'Bulan ini';

  @override
  String get thisYear => 'Tahun ini';

  @override
  String get customRange => 'Rentang khusus';

  @override
  String get searchRequests => 'Cari pengajuan kerja jarak jauh';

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
  String get approve => 'Setujui';

  @override
  String get reject => 'Tolak';

  @override
  String get workflowHistory => 'Riwayat workflow';

  @override
  String get loadHistoryFailed => 'Riwayat workflow tidak dapat dimuat';

  @override
  String get attachments => 'Lampiran';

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
}
