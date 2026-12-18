import 'package:gasione_core_api/gasione_core_api.dart';

import '../../../../shared/requests/domain/attendance_request.dart';

final class FlexHour extends AttendanceRequest {
  FlexHour.fromCommon(super.request, {required this.shift}) : super.from();

  final RequestReference? shift;
}
