import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

final class RequestLocalizations {
  const RequestLocalizations(this.locale);
  final Locale locale;
  bool get _id => locale.languageCode == 'id';

  String get submissions => _id ? 'Pengajuan' : 'Submissions';
  String get approvals => _id ? 'Persetujuan' : 'Approvals';
  String get employee => _id ? 'Karyawan' : 'Employee';
  String get assignment =>
      _id ? 'Ajukan untuk karyawan lain' : 'Request for another employee';
  String get assignee => _id ? 'Karyawan yang ditugaskan' : 'Assignee';
  String get statusFilter => _id ? 'Status' : 'Status';
  String get period => _id ? 'Periode' : 'Period';
  String get allTime => _id ? 'Semua waktu' : 'All time';
  String get thisMonth => _id ? 'Bulan ini' : 'This month';
  String get last30Days => _id ? '30 hari terakhir' : 'Last 30 days';
  String get thisYear => _id ? 'Tahun ini' : 'This year';
  String get customRange => _id ? 'Rentang khusus' : 'Custom range';
  String get newestFirst => _id ? 'Terbaru' : 'Newest first';
  String get oldestFirst => _id ? 'Terlama' : 'Oldest first';
  String get pullBack => _id ? 'Tarik kembali' : 'Pull back';
  String get revoke => _id ? 'Ajukan pencabutan' : 'Request revocation';
  String get requestRevocationTitle =>
      _id ? 'Ajukan pencabutan pengajuan?' : 'Request revocation?';
  String get requestRevocationMessage => _id
      ? 'Ajukan permintaan untuk mencabut pengajuan yang sudah disetujui ini.'
      : 'Send a request to revoke this approved request.';
  String get sendRevocationRequest => _id ? 'Ajukan' : 'Send request';
  String get revocationRequestSent => _id
      ? 'Permintaan pencabutan telah dikirim.'
      : 'Your revocation request has been sent.';
  String get sendBack => _id ? 'Kembalikan' : 'Send back';
  String get actionDialogBack => _id ? 'Kembali' : 'Back';
  String get actionDialogKeepIt => _id ? 'Pertahankan' : 'Keep it';
  String get cancelRequestConfirmationMessage => _id
      ? 'Pembatalan ini bersifat permanen. Anda perlu membuat pengajuan baru.'
      : 'This ends the request and can’t be undone. You’ll need to submit a new one.';
  String get rejectRequestTitle =>
      _id ? 'Tolak pengajuan ini?' : 'Reject this request?';
  String get rejectRequestMessage => _id
      ? 'Beri tahu pemohon alasannya. Alasan dicatat di pengajuan dan dapat dibaca oleh HR.'
      : 'Tell the applicant why. This is recorded on the request and can be read by HR.';
  String get rejectRequestHint =>
      _id ? 'Alasan penolakan' : 'Reason for rejection';
  String get sendBackRequestTitle =>
      _id ? 'Kembalikan untuk diperbaiki?' : 'Send back for revision?';
  String get sendBackRequestMessage => _id
      ? 'Pengajuan dikembalikan ke pemohon untuk diperbaiki dan diajukan ulang. Pengajuan hilang dari antrean Anda sampai diajukan kembali.'
      : 'The request goes back to the applicant to fix and resubmit. It leaves your queue until then.';
  String get sendBackRequestHint =>
      _id ? 'Apa yang perlu diperbaiki?' : 'What needs to change?';
  String get pullBackRequestTitle =>
      _id ? 'Tarik pengajuan ini?' : 'Pull this request back?';
  String get pullBackRequestMessage => _id
      ? 'Pengajuan kembali ke Anda agar bisa diedit dan diajukan ulang. Pemberi persetujuan tidak bisa melihatnya setelah ditarik.'
      : 'It comes back to you so you can edit and submit again. Approvers stop seeing it.';
  String get revokeApprovalTitle =>
      _id ? 'Cabut persetujuan ini?' : 'Revoke this approval?';
  String get revokeApprovalMessage => _id
      ? 'Persetujuan Anda dicabut dan pengajuan ditutup dengan status Dibatalkan. Alasannya disampaikan kepada pemohon dan dicatat di pengajuan untuk HR.'
      : 'Your approval is withdrawn and the request is closed as Cancelled. The applicant is told why, and the reason stays on the request for HR.';
  String get revokeApprovalHint =>
      _id ? 'Apa alasan pencabutannya?' : 'Why is it being revoked?';
  String get confirmRevoke => _id ? 'Cabut' : 'Revoke';
  String get requestDetails => _id ? 'Detail pengajuan' : 'Request details';
  String get actionSucceeded =>
      _id ? 'Pengajuan berhasil diperbarui' : 'Request updated successfully';
  String get noSendBackTarget => _id
      ? 'Pengajuan ini tidak dapat dikembalikan ke pemohon.'
      : 'This request cannot be sent back to the applicant.';
  String get loadFormFailed => _id
      ? 'Form pengajuan tidak dapat disiapkan'
      : 'Could not prepare the request form';
  String get loadCustomFieldsFailed => _id
      ? 'Label kolom tambahan tidak dapat dimuat'
      : 'Could not load custom field labels';
  String get attachments => _id ? 'Lampiran' : 'Attachments';
  String get requestedFor => _id ? 'Pengajuan untuk' : 'Requested for';
  String get self => _id ? 'Diri sendiri' : 'Self';
  String get chooseAssignee => _id ? 'Pilih karyawan' : 'Choose employee';
  String get reasonAndAttachment =>
      _id ? 'Alasan dan lampiran' : 'Reason and attachment';
  String get reason => _id ? 'Alasan' : 'Reason';
  String get reasonHint =>
      _id ? 'Tulis alasan pengajuan' : 'Add a reason for this request';
  String get additionalInformation =>
      _id ? 'Informasi tambahan' : 'Additional information';
  String get approvalFlowAfterSubmit => _id
      ? 'Alur persetujuan akan tampil setelah pengajuan dikirim.'
      : 'The approval flow will appear after you submit.';
  String get requiredField => _id ? 'Wajib diisi' : 'Required';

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
    WorkflowAction.revoke =>
      _id ? 'Pencabutan diajukan' : 'Revocation requested',
    WorkflowAction.revokeApproval => status(WorkflowStatus.revoked.wireValue),
  };
  String get discardChanges => _id ? 'Buang perubahan?' : 'Discard changes?';
  String get discardChangesMessage => _id
      ? 'Isian yang belum disimpan akan hilang jika dibuang.'
      : 'Your unsaved changes will be lost if you discard them.';
  String get keepEditing => _id ? 'Lanjut mengisi' : 'Keep editing';
  String get discard => _id ? 'Buang perubahan' : 'Discard';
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
  String get approvalHistory =>
      _id ? 'Riwayat persetujuan' : 'Approval history';
  String get noApprovalHistory =>
      _id ? 'Belum ada riwayat persetujuan' : 'No approval history';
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
