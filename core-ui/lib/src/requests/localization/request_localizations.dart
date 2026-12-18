import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

final class RequestLocalizations {
  const RequestLocalizations(this.locale);
  final Locale locale;
  bool get _id => locale.languageCode == 'id';
  String get chooseFile => _id ? 'Pilih berkas' : 'Choose file';
  String get addAttachment => _id ? 'Tambah lampiran' : 'Add attachment';
  String get removeAttachment => _id ? 'Hapus lampiran' : 'Remove attachment';
  String get attachment => _id ? 'Lampiran' : 'Attachment';
  String get noAttachments => _id ? 'Tidak ada lampiran' : 'No attachments';
  String get attachmentZoomIn => _id ? 'Perbesar' : 'Zoom in';
  String get attachmentZoomOut => _id ? 'Perkecil' : 'Zoom out';
  String get rotateAttachment => _id ? 'Putar gambar' : 'Rotate image';
  String get shareAttachment => _id ? 'Bagikan lampiran' : 'Share attachment';
  String get attachmentPreviewFailed =>
      _id ? 'Gambar tidak dapat ditampilkan.' : 'Could not preview the image.';
  String get attachmentShareFailed => _id
      ? 'Lampiran tidak dapat dibagikan.'
      : 'Could not share the attachment.';
  String get attachmentSource =>
      _id ? 'Pilih sumber lampiran' : 'Choose attachment source';
  String get attachmentCamera => _id ? 'Kamera' : 'Camera';
  String get attachmentPhotoLibrary => _id ? 'Galeri foto' : 'Photo library';
  String get attachmentFiles => _id ? 'Berkas' : 'Files';
  String get attachmentSourceFailed => _id
      ? 'Sumber lampiran tidak dapat dibuka atau dibaca.'
      : 'Could not open or read from this attachment source.';
  String get attachmentUploadFailed => _id
      ? 'Lampiran tidak dapat diunggah.'
      : 'Could not upload the attachment.';
  String get downloadAttachment =>
      _id ? 'Unduh lampiran' : 'Download attachment';
  String get attachmentDownloadFailed => _id
      ? 'Lampiran tidak dapat diunduh'
      : 'Could not download the attachment';
  String get saveDraft => _id ? 'Simpan draf' : 'Save draft';
  String get submit => _id ? 'Ajukan' : 'Submit';
  String get requestSubmitted =>
      _id ? 'Pengajuan berhasil dikirim.' : 'Your request was submitted.';
  String requestInProgress(String requestName) => _id
      ? 'Pengajuan $requestName Anda sedang diproses.'
      : 'Your $requestName request is now in progress.';
  String get draftSaved => _id ? 'Draf disimpan.' : 'Your draft was saved.';
  String actionSucceededTitle(WorkflowAction action) => switch (action) {
    WorkflowAction.draft => _id ? 'Draf disimpan' : 'Draft saved',
    WorkflowAction.submit => status(WorkflowStatus.submitted.wireValue),
    WorkflowAction.approve => status(WorkflowStatus.approved.wireValue),
    WorkflowAction.reject => status(WorkflowStatus.rejected.wireValue),
    WorkflowAction.sendBack => status(WorkflowStatus.sentBack.wireValue),
    WorkflowAction.pullBack => status(WorkflowStatus.pulledBack.wireValue),
    WorkflowAction.revoke => status(WorkflowStatus.revoked.wireValue),
  };
  String get discardChanges => _id ? 'Buang perubahan?' : 'Discard changes?';
  String get discardChangesMessage => _id
      ? 'Isian yang belum disimpan akan hilang jika dibuang.'
      : 'Your unsaved changes will be lost if you discard them.';
  String get keepEditing => _id ? 'Lanjut mengisi' : 'Keep editing';
  String get discard => _id ? 'Buang perubahan' : 'Discard';
  String get requiredField => _id ? 'Wajib diisi' : 'Required';
  String get invalidValue => _id ? 'Nilai tidak valid' : 'Invalid value';
  String get yes => _id ? 'Ya' : 'Yes';
  String get no => _id ? 'Tidak' : 'No';
  String get submission => _id ? 'Pengajuan Saya' : 'My Submission';
  String get approval => _id ? 'Persetujuan Saya' : 'My Approval';
  String get request => _id ? 'Pengajuan' : 'Request';
  String get viewDetails => _id ? 'Lihat detail' : 'View details';
  String get cancelRequest => _id ? 'Batalkan pengajuan' : 'Cancel request';
  String get cancelRequestTitle =>
      _id ? 'Batalkan pengajuan ini?' : 'Cancel this request?';
  String get cancelRequestMessage => _id
      ? 'Status pengajuan akan berubah menjadi Dibatalkan.'
      : 'The request will be marked as cancelled.';
  String get keepRequest => _id ? 'Simpan pengajuan' : 'Keep request';
  String get approvalFlow => _id ? 'Alur persetujuan' : 'Approval flow';
  String get waiting => _id ? 'Menunggu persetujuan' : 'Waiting';
  String get upcoming => _id ? 'Tahap berikutnya' : 'Pending';
  String get approvers => _id ? 'Pemberi persetujuan' : 'Approvers';
  String get viewApprovers =>
      _id ? 'Lihat pemberi persetujuan' : 'View approvers';
  String get noApprovers =>
      _id ? 'Belum ada pemberi persetujuan' : 'No approvers';
  String get noApprovalStages =>
      _id ? 'Belum ada tahap persetujuan' : 'No approval stages';
  String get approvalFlowUnavailable => _id
      ? 'Alur persetujuan tidak dapat dimuat.'
      : 'Could not load the approval flow.';
  String get search => _id ? 'Cari' : 'Search';
  String get retry => _id ? 'Coba lagi' : 'Retry';
  String get empty => _id ? 'Belum ada permintaan' : 'No requests yet';
  String get emptyMessage => _id
      ? 'Pengajuan yang dibuat akan muncul di sini.'
      : 'Requests you create will appear here.';
  String get noMatchingFilters =>
      _id ? 'Tidak ada pengajuan yang cocok' : 'No matching requests';
  String get noMatchingFiltersMessage => _id
      ? 'Coba ubah pencarian atau filter yang digunakan.'
      : 'Try changing your search or active filters.';
  String get failed => _id ? 'Tidak dapat memuat data' : 'Could not load data';
  String get done => _id ? 'Selesai' : 'Done';
  String get approve => _id ? 'Setujui' : 'Approve';
  String approveSelection(int count) => _actionWithCount(approve, count);
  String get reject => _id ? 'Tolak' : 'Reject';
  String rejectSelection(int count) => _actionWithCount(reject, count);
  String get rejectAll => _id ? 'Tolak semua' : 'Reject all';
  String get rejectionReason =>
      _id ? 'Alasan penolakan' : 'Reason for rejection';
  String get remark => _id ? 'Catatan' : 'Remark';
  String bulkRejectTitle(int count) => '$reject ${requests(count)}?';
  String get bulkRejectMessage => _id
      ? 'Satu alasan akan dicatat pada setiap pengajuan yang Anda pilih.'
      : 'One reason will be recorded on every request you selected.';
  String get selectAll => _id ? 'Pilih semua' : 'Select all';
  String get filter => _id ? 'Filter' : 'Filter';
  String get sort => _id ? 'Urutkan' : 'Sort';
  String get moreFilters => _id ? 'Filter lainnya' : 'More filters';
  String get reset => _id ? 'Atur ulang' : 'Reset';
  String get loadMore => _id ? 'Muat lagi' : 'Load more';
  String get back => _id ? 'Kembali' : 'Back';
  String get cancel => _id ? 'Batal' : 'Cancel';
  String get clear => _id ? 'Hapus' : 'Clear';
  String get clearSearch => _id ? 'Hapus pencarian' : 'Clear search';
  String get apply => _id ? 'Terapkan' : 'Apply';
  String applySelection(int count) => _actionWithCount(apply, count);
  String _actionWithCount(String label, int count) =>
      count == 0 ? label : '$label ($count)';
  String get dateFrom => _id ? 'Tanggal mulai' : 'Date from';
  String get dateTo => _id ? 'Tanggal selesai' : 'Date to';
  String selected(int count) => _id ? '$count dipilih' : '$count selected';
  String requests(int count) => _id
      ? '$count pengajuan'
      : '$count ${count == 1 ? 'request' : 'requests'}';
  String loadedRequests(int loaded, int total) =>
      _id ? '$loaded dari ${requests(total)}' : '$loaded of ${requests(total)}';
  String bulkResult(int success, int failed) => _id
      ? '$success berhasil, $failed gagal'
      : '$success succeeded, $failed failed';
  String get bulkPartialFailure => _id
      ? 'Sebagian pengajuan gagal diproses'
      : 'Some requests could not be processed';
  String status(String wireValue) =>
      (_id ? _statusesId : _statusesEn)[wireValue] ?? wireValue;
  static RequestLocalizations of(BuildContext context) =>
      Localizations.of<RequestLocalizations>(context, RequestLocalizations) ??
      RequestLocalizations(Localizations.localeOf(context));
  static const delegate = _RequestDelegate();
}

const _statusesEn = {
  'PENDING': 'Pending',
  'DRAFTED': 'Draft',
  'SUBMITTED': 'Submitted',
  'APPROVED': 'Approved',
  'REJECTED': 'Rejected',
  'REVOKED': 'Revoked',
  'CANCELLED': 'Cancelled',
  'APPROVAL_PROCESS': 'In approval',
  'SENDBACKED': 'Sent back',
  'PULLBACKED': 'Pulled back',
};
const _statusesId = {
  'PENDING': 'Menunggu',
  'DRAFTED': 'Draf',
  'SUBMITTED': 'Diajukan',
  'APPROVED': 'Disetujui',
  'REJECTED': 'Ditolak',
  'REVOKED': 'Dicabut',
  'CANCELLED': 'Dibatalkan',
  'APPROVAL_PROCESS': 'Dalam persetujuan',
  'SENDBACKED': 'Dikembalikan',
  'PULLBACKED': 'Ditarik kembali',
};

final class _RequestDelegate
    extends LocalizationsDelegate<RequestLocalizations> {
  const _RequestDelegate();
  @override
  bool isSupported(Locale locale) =>
      const ['en', 'id'].contains(locale.languageCode);
  @override
  Future<RequestLocalizations> load(Locale locale) =>
      SynchronousFuture(RequestLocalizations(locale));
  @override
  bool shouldReload(_RequestDelegate old) => false;
}
