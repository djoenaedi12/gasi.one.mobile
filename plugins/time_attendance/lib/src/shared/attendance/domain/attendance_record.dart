import 'package:gasione_core_api/gasione_core_api.dart';

import 'attendance_shift.dart';

enum AttendanceRecordStatus { notCheckedIn, checkedIn, checkedOut }

/// The details belonging to an individual recorded attendance transaction.
final class AttendanceTransaction {
  const AttendanceTransaction({
    required this.time,
    this.workingLocation,
    this.location,
    this.attachments = const [],
  });

  final DateTime time;
  final String? workingLocation;
  final String? location;
  final List<RequestAttachment> attachments;

  String? get mapAddress => normalizeAttendanceAddress(location);
}

final class AttendanceRecord {
  const AttendanceRecord({
    this.checkInTransaction,
    this.checkOutTransaction,
    this.latestTransaction,
    this.shift,
    this._status,
  });

  final AttendanceTransaction? checkInTransaction;
  final AttendanceTransaction? checkOutTransaction;
  final AttendanceTransaction? latestTransaction;
  final AttendanceShift? shift;
  final AttendanceRecordStatus? _status;

  DateTime? get checkIn => checkInTransaction?.time;
  DateTime? get checkOut => checkOutTransaction?.time;

  AttendanceTransaction? get _lastTransaction =>
      latestTransaction ?? checkOutTransaction ?? checkInTransaction;

  String? get workingLocation => _lastTransaction?.workingLocation;
  String? get location => _lastTransaction?.mapAddress;

  List<RequestAttachment> get checkInAttachments =>
      checkInTransaction?.attachments ?? const [];

  List<RequestAttachment> get checkOutAttachments =>
      checkOutTransaction?.attachments ?? const [];

  AttendanceRecordStatus get status =>
      _status ??
      switch ((checkIn != null, checkOut != null)) {
        (_, true) => AttendanceRecordStatus.checkedOut,
        (true, false) => AttendanceRecordStatus.checkedIn,
        _ => AttendanceRecordStatus.notCheckedIn,
      };

  /// Null when the shift's check-in rule is unavailable.
  bool? get late => shift?.isLate(checkIn);

  DateTime? get scheduledCheckOut => shift?.scheduledCheckOut;

  AttendanceRecord withShift(AttendanceShift? shift) => AttendanceRecord(
    checkInTransaction: checkInTransaction,
    checkOutTransaction: checkOutTransaction,
    latestTransaction: latestTransaction,
    shift: shift,
    status: _status,
  );
}

/// Only a human-readable address is suitable for the Location caption.
String? normalizeAttendanceAddress(String? value) {
  final address = value?.trim();
  if (address == null || address.isEmpty) return null;
  final coordinates = address.replaceAll(RegExp(r'^[\[(]\s*|\s*[\])]$'), '');
  final parts = coordinates.split(',');
  if (parts.length == 2 &&
      double.tryParse(parts.first.trim()) != null &&
      double.tryParse(parts.last.trim()) != null) {
    return null;
  }
  return address;
}
