// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Indonesian (`id`).
class AppLocalizationsId extends AppLocalizations {
  AppLocalizationsId([String locale = 'id']) : super(locale);

  @override
  String get appName => 'GASI:One';

  @override
  String get loading => 'Memuat';

  @override
  String appVersion(String version) {
    return 'Versi $version';
  }

  @override
  String get preparingApp => 'Menyiapkan aplikasi…';

  @override
  String get appPreparationFailed =>
      'Aplikasi belum dapat disiapkan. Silakan coba lagi.';

  @override
  String get signOut => 'Keluar';

  @override
  String get requiredField => 'Kolom ini wajib diisi.';

  @override
  String createResource(String resource) {
    return 'Tambah $resource';
  }

  @override
  String editResource(String resource) {
    return 'Ubah $resource';
  }

  @override
  String selectResource(String resource) {
    return 'Pilih $resource';
  }

  @override
  String noResources(String resource) {
    return '$resource belum tersedia';
  }

  @override
  String get noDataAvailable => 'Belum ada data tersedia.';

  @override
  String get noOptionsAvailable => 'Belum ada pilihan tersedia.';

  @override
  String deleteResourceQuestion(String resource) {
    return 'Hapus $resource?';
  }

  @override
  String deleteRecordQuestion(String label) {
    return 'Hapus $label?';
  }

  @override
  String validationRequired(String field) {
    return '$field wajib diisi.';
  }

  @override
  String validationMinLength(String field, int minLength) {
    return '$field minimal $minLength karakter.';
  }

  @override
  String validationMaxLength(String field, int maxLength) {
    return '$field maksimal $maxLength karakter.';
  }

  @override
  String validationWholeNumber(String field) {
    return '$field harus berupa bilangan bulat yang valid.';
  }

  @override
  String validationNumber(String field) {
    return '$field harus berupa angka yang valid.';
  }

  @override
  String validationIsoDate(String field) {
    return '$field harus berupa tanggal ISO yang valid.';
  }

  @override
  String get home => 'Beranda';

  @override
  String get mainMenuDescription => 'Pilih menu untuk mengelola data aplikasi.';

  @override
  String helloUser(String name) {
    return 'Halo, $name';
  }

  @override
  String get title => 'Nama';

  @override
  String get description => 'Deskripsi';

  @override
  String get search => 'Cari';

  @override
  String get code => 'Kode';

  @override
  String get name => 'Nama';

  @override
  String get edit => 'Ubah';

  @override
  String get delete => 'Hapus';

  @override
  String get add => 'Tambah';

  @override
  String get save => 'Simpan';

  @override
  String get cancel => 'Batal';

  @override
  String get retry => 'Coba lagi';

  @override
  String get operationSuccessful => 'Operasi berhasil';

  @override
  String get operationFailed => 'Operasi gagal.';

  @override
  String get networkError =>
      'Tidak dapat terhubung. Periksa koneksi internet Anda.';

  @override
  String get timeoutError => 'Waktu permintaan habis. Silakan coba lagi.';

  @override
  String get unauthorizedError =>
      'Sesi Anda sudah tidak valid. Silakan masuk kembali.';

  @override
  String get forbiddenError =>
      'Anda tidak memiliki izin untuk melakukan tindakan ini.';

  @override
  String get notFoundError => 'Data yang diminta tidak ditemukan.';

  @override
  String get validationError => 'Beberapa data yang dikirim tidak valid.';

  @override
  String get conflictError => 'Permintaan bertentangan dengan data saat ini.';

  @override
  String get rateLimitError =>
      'Terlalu banyak permintaan. Tunggu lalu coba lagi.';

  @override
  String get serverError => 'Server mengalami masalah. Silakan coba lagi.';

  @override
  String get invalidResponseError => 'Respons server tidak valid.';

  @override
  String get requestCancelled => 'Permintaan dibatalkan.';

  @override
  String get unknownError => 'Terjadi kesalahan. Silakan coba lagi.';

  @override
  String get switchTheme => 'Ganti tema';

  @override
  String get switchLanguage => 'Ganti bahasa';

  @override
  String get english => 'Inggris';

  @override
  String get indonesian => 'Indonesia';

  @override
  String get pageNotFound => 'Halaman tidak ditemukan';

  @override
  String routeNotFound(String routeName) {
    return 'Rute $routeName tidak ditemukan.';
  }

  @override
  String get loadMore => 'Muat lebih banyak';

  @override
  String get unsafeDeviceTitle => 'Perangkat tidak memenuhi standar keamanan';

  @override
  String get unsafeDeviceMessage =>
      'GASI:One memerlukan perangkat fisik tanpa root atau jailbreak, dengan mode pengembang dinonaktifkan, dan aplikasi terpasang di penyimpanan internal.\n\nGunakan perangkat lain jika perangkat di-root, di-jailbreak, atau berupa emulator. Nonaktifkan mode pengembang, atau pasang ulang di penyimpanan internal bila diperlukan.\n\nHubungi administrator jika membutuhkan bantuan.';

  @override
  String get invalidApplicationTitle => 'Aplikasi Tidak Valid';

  @override
  String get invalidApplicationMessage =>
      'Salinan GASI:One ini tidak dipasang dari Google Play atau App Store. Untuk melindungi data Anda, aplikasi ini tidak dapat digunakan.';

  @override
  String get invalidApplicationDeleteInstruction => 'Hapus aplikasi ini';

  @override
  String get invalidApplicationReinstallInstruction =>
      'Pasang ulang dari Google Play atau App Store';

  @override
  String get getOfficialApplication => 'Dapatkan aplikasi resmi';

  @override
  String get updateRequiredTitle => 'Pembaruan Diperlukan';

  @override
  String get updateRequiredMessage =>
      'Versi baru GASI:One sudah tersedia. Perbarui aplikasi untuk tetap menggunakannya.';

  @override
  String get yourApplicationVersion => 'Versi Anda';

  @override
  String get minimumApplicationVersion => 'Versi minimum yang didukung';

  @override
  String get updateApplicationNow => 'Perbarui sekarang';

  @override
  String get exitApplication => 'Keluar';

  @override
  String get unsafeDeviceIntroduction =>
      'Demi keamanan data Anda, GASI:One hanya berjalan pada perangkat yang memenuhi persyaratan berikut:';

  @override
  String get deviceIntegrityRequirement =>
      'Tidak di-root, di-jailbreak, atau berupa emulator';

  @override
  String get developerModeRequirement => 'Mode pengembang dinonaktifkan';

  @override
  String get internalStorageRequirement => 'Terpasang di penyimpanan internal';

  @override
  String get deviceRemediationTitle => 'Silakan:';

  @override
  String get deviceIntegrityRemediation =>
      'Gunakan perangkat lain jika di-root, di-jailbreak, atau berupa emulator';

  @override
  String get developerModeRemediation =>
      'Nonaktifkan mode pengembang jika masih aktif';

  @override
  String get internalStorageRemediation =>
      'Pasang ulang di penyimpanan internal jika terpasang di kartu SD';

  @override
  String get deviceAdministratorHelp =>
      'Atau hubungi Administrator jika diperlukan.';

  @override
  String get deviceRequirementMet => 'Persyaratan terpenuhi';

  @override
  String get deviceRequirementNotMet => 'Persyaratan tidak terpenuhi';

  @override
  String get deviceRequirementUnavailable => 'Hasil pemeriksaan tidak tersedia';

  @override
  String appCopyright(int year) {
    return '© $year GASI:One';
  }

  @override
  String get chooseFile => 'Pilih berkas';

  @override
  String get addAttachment => 'Tambah lampiran';

  @override
  String get removeAttachment => 'Hapus lampiran';

  @override
  String get attachment => 'Lampiran';

  @override
  String get attachmentRequirements => 'Persyaratan lampiran';

  @override
  String get attachmentDocumentType => 'Jenis dokumen';

  @override
  String get noAttachments => 'Tidak ada lampiran';

  @override
  String get attachmentZoomIn => 'Perbesar';

  @override
  String get attachmentZoomOut => 'Perkecil';

  @override
  String get rotateAttachment => 'Putar gambar';

  @override
  String get shareAttachment => 'Bagikan lampiran';

  @override
  String get shareFile => 'Bagikan';

  @override
  String get downloadFile => 'Unduh';

  @override
  String get attachmentPreviewFailed => 'Gambar tidak dapat ditampilkan.';

  @override
  String get attachmentShareFailed => 'Lampiran tidak dapat dibagikan.';

  @override
  String get attachmentSource => 'Pilih sumber lampiran';

  @override
  String get attachmentCamera => 'Kamera';

  @override
  String get attachmentPhotoLibrary => 'Galeri foto';

  @override
  String get attachmentFiles => 'Berkas';

  @override
  String get attachmentSourceFailed =>
      'Sumber lampiran tidak dapat dibuka atau dibaca.';

  @override
  String get attachmentUploadFailed => 'Lampiran tidak dapat diunggah.';

  @override
  String get downloadAttachment => 'Unduh lampiran';

  @override
  String get attachmentDownloadFailed => 'Lampiran tidak dapat diunduh';

  @override
  String get invalidValue => 'Nilai tidak valid';

  @override
  String get yes => 'Ya';

  @override
  String get no => 'Tidak';

  @override
  String get clear => 'Hapus';

  @override
  String get clearSearch => 'Hapus pencarian';

  @override
  String get apply => 'Terapkan';

  @override
  String get requiredValue => 'Wajib diisi';

  @override
  String missingRequiredAttachments(String documents) {
    return 'Lampiran wajib: $documents';
  }

  @override
  String viewAttachment(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Lihat ($count)',
      one: 'Lihat',
      zero: 'Lihat',
    );
    return '$_temp0';
  }

  @override
  String applySelection(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Terapkan ($count)',
      zero: 'Terapkan',
    );
    return '$_temp0';
  }

  @override
  String get requestSubmissions => 'Pengajuan';

  @override
  String get requestApprovals => 'Persetujuan';

  @override
  String get requestEmployee => 'Karyawan';

  @override
  String get requestAssignment => 'Ajukan untuk karyawan lain';

  @override
  String get requestAssignee => 'Karyawan yang ditugaskan';

  @override
  String get requestStatusFilter => 'Status';

  @override
  String get requestPeriod => 'Periode';

  @override
  String get requestAllTime => 'Semua waktu';

  @override
  String get requestThisMonth => 'Bulan ini';

  @override
  String get requestLast30Days => '30 hari terakhir';

  @override
  String get requestThisYear => 'Tahun ini';

  @override
  String get requestCustomRange => 'Rentang khusus';

  @override
  String get requestNewestFirst => 'Terbaru';

  @override
  String get requestOldestFirst => 'Terlama';

  @override
  String get requestPullBack => 'Tarik kembali';

  @override
  String get requestRevoke => 'Ajukan pencabutan';

  @override
  String get requestRevocationTitle => 'Ajukan pencabutan pengajuan?';

  @override
  String get requestRevocationMessage =>
      'Ajukan permintaan untuk mencabut pengajuan yang sudah disetujui ini.';

  @override
  String get requestSendRevocationRequest => 'Ajukan';

  @override
  String get requestRevocationRequestSent =>
      'Permintaan pencabutan telah dikirim.';

  @override
  String get requestSendBack => 'Kembalikan';

  @override
  String get requestBack => 'Kembali';

  @override
  String get requestActionDialogKeepIt => 'Pertahankan';

  @override
  String get requestCancelRequestConfirmationMessage =>
      'Pembatalan ini bersifat permanen. Anda perlu membuat pengajuan baru.';

  @override
  String get requestRejectRequestTitle => 'Tolak pengajuan ini?';

  @override
  String get requestRejectRequestMessage =>
      'Beri tahu pemohon alasannya. Alasan dicatat di pengajuan dan dapat dibaca oleh HR.';

  @override
  String get requestRejectionReason => 'Alasan penolakan';

  @override
  String get requestSendBackRequestTitle => 'Kembalikan untuk diperbaiki?';

  @override
  String get requestSendBackRequestMessage =>
      'Pengajuan dikembalikan ke pemohon untuk diperbaiki dan diajukan ulang. Pengajuan hilang dari antrean Anda sampai diajukan kembali.';

  @override
  String get requestSendBackRequestHint => 'Apa yang perlu diperbaiki?';

  @override
  String get requestPullBackRequestTitle => 'Tarik pengajuan ini?';

  @override
  String get requestPullBackRequestMessage =>
      'Pengajuan kembali ke Anda agar bisa diedit dan diajukan ulang. Pemberi persetujuan tidak bisa melihatnya setelah ditarik.';

  @override
  String get requestRevokeApprovalTitle => 'Cabut persetujuan ini?';

  @override
  String get requestRevokeApprovalMessage =>
      'Persetujuan Anda dicabut dan pengajuan ditutup dengan status Dibatalkan. Alasannya disampaikan kepada pemohon dan dicatat di pengajuan untuk HR.';

  @override
  String get requestRevokeApprovalHint => 'Apa alasan pencabutannya?';

  @override
  String get requestConfirmRevoke => 'Cabut';

  @override
  String get requestDetails => 'Detail pengajuan';

  @override
  String get requestActionSucceeded => 'Pengajuan berhasil diperbarui';

  @override
  String get requestNoSendBackTarget =>
      'Pengajuan ini tidak dapat dikembalikan ke pemohon.';

  @override
  String get requestLoadFormFailed => 'Form pengajuan tidak dapat disiapkan';

  @override
  String get requestLoadCustomFieldsFailed =>
      'Label kolom tambahan tidak dapat dimuat';

  @override
  String get requestAttachments => 'Lampiran';

  @override
  String get requestForEmployee => 'Pengajuan untuk';

  @override
  String get requestSelf => 'Diri sendiri';

  @override
  String get requestChooseAssignee => 'Pilih karyawan';

  @override
  String get requestReasonAndAttachment => 'Alasan dan lampiran';

  @override
  String get requestReason => 'Alasan';

  @override
  String get requestReasonHint => 'Tulis alasan pengajuan';

  @override
  String get requestAdditionalInformation => 'Informasi tambahan';

  @override
  String get requestApprovalFlowAfterSubmit =>
      'Alur persetujuan akan tampil setelah pengajuan dikirim.';

  @override
  String get requestSaveDraft => 'Simpan draf';

  @override
  String get requestSubmit => 'Ajukan';

  @override
  String get requestSubmitted => 'Pengajuan berhasil dikirim.';

  @override
  String get requestDraftSaved => 'Draf disimpan.';

  @override
  String get requestDiscardChanges => 'Buang perubahan?';

  @override
  String get requestDiscardChangesMessage =>
      'Isian yang belum disimpan akan hilang jika dibuang.';

  @override
  String get requestKeepEditing => 'Lanjut mengisi';

  @override
  String get requestDiscard => 'Buang perubahan';

  @override
  String get requestSubmission => 'Pengajuan Saya';

  @override
  String get requestApproval => 'Persetujuan Saya';

  @override
  String get requestLabel => 'Pengajuan';

  @override
  String get requestViewDetails => 'Lihat detail';

  @override
  String get requestCancelRequest => 'Batalkan pengajuan';

  @override
  String get requestCancelRequestTitle => 'Batalkan pengajuan ini?';

  @override
  String get requestCancelRequestMessage =>
      'Status pengajuan akan berubah menjadi Dibatalkan.';

  @override
  String get requestKeepRequest => 'Simpan pengajuan';

  @override
  String get requestApprovalFlow => 'Alur persetujuan';

  @override
  String get requestApprovalHistory => 'Riwayat persetujuan';

  @override
  String get requestNoApprovalHistory => 'Belum ada riwayat persetujuan';

  @override
  String get requestWaiting => 'Menunggu persetujuan';

  @override
  String get requestUpcoming => 'Tahap berikutnya';

  @override
  String get requestApprovers => 'Pemberi persetujuan';

  @override
  String get requestViewApprovers => 'Lihat pemberi persetujuan';

  @override
  String get requestNoApprovers => 'Belum ada pemberi persetujuan';

  @override
  String get requestNoApprovalStages => 'Belum ada tahap persetujuan';

  @override
  String get requestApprovalFlowUnavailable =>
      'Alur persetujuan tidak dapat dimuat.';

  @override
  String get requestEmpty => 'Belum ada permintaan';

  @override
  String get requestEmptyMessage =>
      'Pengajuan yang dibuat akan muncul di sini.';

  @override
  String get requestNoMatchingFilters => 'Tidak ada pengajuan yang cocok';

  @override
  String get requestNoMatchingFiltersMessage =>
      'Coba ubah pencarian atau filter yang digunakan.';

  @override
  String get requestFailed => 'Tidak dapat memuat data';

  @override
  String get requestDone => 'Selesai';

  @override
  String get requestApprove => 'Setujui';

  @override
  String get requestReject => 'Tolak';

  @override
  String get requestRejectAll => 'Tolak semua';

  @override
  String get requestRemark => 'Catatan';

  @override
  String get requestBulkRejectMessage =>
      'Satu alasan akan dicatat pada setiap pengajuan yang Anda pilih.';

  @override
  String get requestSelectAll => 'Pilih semua';

  @override
  String get requestFilter => 'Filter';

  @override
  String get requestSort => 'Urutkan';

  @override
  String get requestMoreFilters => 'Filter lainnya';

  @override
  String get requestReset => 'Atur ulang';

  @override
  String get requestLoadMore => 'Muat lagi';

  @override
  String get requestDateFrom => 'Tanggal mulai';

  @override
  String get requestDateTo => 'Tanggal selesai';

  @override
  String get requestBulkPartialFailure => 'Sebagian pengajuan gagal diproses';

  @override
  String requestInProgress(String requestName) {
    return 'Pengajuan $requestName Anda sedang diproses.';
  }

  @override
  String requestApproveSelection(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Setujui ($count)',
      zero: 'Setujui',
    );
    return '$_temp0';
  }

  @override
  String requestRejectSelection(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Tolak ($count)',
      zero: 'Tolak',
    );
    return '$_temp0';
  }

  @override
  String requestSelectedCount(int count) {
    return '$count dipilih';
  }

  @override
  String requestCount(int count) {
    return '$count pengajuan';
  }

  @override
  String requestBulkRejectTitle(int count) {
    return 'Tolak $count pengajuan?';
  }

  @override
  String requestLoadedCount(int loaded, int total) {
    return '$loaded dari $total pengajuan';
  }

  @override
  String requestBulkResult(int success, int failed) {
    return '$success berhasil, $failed gagal';
  }

  @override
  String get requestDraftSavedTitle => 'Draf disimpan';

  @override
  String get requestRevocationRequestedTitle => 'Pencabutan diajukan';

  @override
  String get requestStatusPending => 'Menunggu';

  @override
  String get requestStatusDraft => 'Draf';

  @override
  String get requestStatusSubmitted => 'Diajukan';

  @override
  String get requestStatusApproved => 'Disetujui';

  @override
  String get requestStatusRejected => 'Ditolak';

  @override
  String get requestStatusRevoked => 'Dicabut';

  @override
  String get requestStatusCancelled => 'Dibatalkan';

  @override
  String get requestStatusInApproval => 'Dalam persetujuan';

  @override
  String get requestStatusSentBack => 'Dikembalikan';

  @override
  String get requestStatusPulledBack => 'Ditarik kembali';
}
