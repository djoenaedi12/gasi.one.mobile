enum AttendanceCorrectionType {
  checkIn('CHECK_IN'),
  checkOut('CHECK_OUT'),
  both('BOTH');

  const AttendanceCorrectionType(this.wireValue);

  final String wireValue;

  bool get includesCheckIn => this != checkOut;
  bool get includesCheckOut => this != checkIn;
}
