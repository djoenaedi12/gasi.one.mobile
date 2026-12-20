final class AttendanceShift {
  const AttendanceShift({
    this.name,
    this.scheduledCheckIn,
    this.scheduledCheckOut,
    this.dayOff = false,
    this.crossDay = false,
    this.checkInDispensation,
    this.checkOutDispensation,
    this.workingLocation,
  });

  final String? name;
  final DateTime? scheduledCheckIn;
  final DateTime? scheduledCheckOut;
  final bool dayOff;
  final bool crossDay;
  final num? checkInDispensation;
  final num? checkOutDispensation;
  final String? workingLocation;

  bool? isLate(DateTime? checkIn) {
    final scheduled = scheduledCheckIn;
    final grace = checkInDispensation;
    if (dayOff || checkIn == null || scheduled == null || grace == null) {
      return null;
    }
    return checkIn.difference(scheduled).inMinutes > grace;
  }

  bool? isEarlyOut(DateTime? checkOut) {
    final scheduled = scheduledCheckOut;
    final grace = checkOutDispensation;
    if (dayOff || checkOut == null || scheduled == null || grace == null) {
      return null;
    }
    return scheduled.difference(checkOut).inMinutes > grace;
  }
}
