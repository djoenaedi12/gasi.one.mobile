import 'package:gasione_core_api/gasione_core_api.dart';

import '../../../../shared/requests/presentation/attendance_form_cubit.dart';
import '../../domain/entities/flex_hour.dart';
import '../../domain/entities/flex_hour_draft.dart';
import '../../domain/repositories/flex_hour_repository.dart';

typedef FlexHourFormValues = ({
  DateTime? dateFrom,
  DateTime? dateTo,
  RequestReference? shift,
});

final class FlexHourFormCubit
    extends AttendanceFormCubit<FlexHour, FlexHourDraft, FlexHourFormValues> {
  FlexHourFormCubit({
    required FlexHourRepository repository,
    required super.contextProvider,
    super.request,
  }) : super(
         repository: repository,
         entityType: 'FlexHour',
         initialValues: (
           dateFrom: request?.dateFrom,
           dateTo: request?.dateTo,
           shift: request?.shift,
         ),
       );

  @override
  bool get validValues {
    final values = state.values;
    return values.shift != null &&
        values.dateFrom != null &&
        values.dateTo != null &&
        !values.dateTo!.isBefore(values.dateFrom!);
  }

  @override
  bool get valuesChanged {
    final values = state.values;
    return values.dateFrom != initialValues.dateFrom ||
        values.dateTo != initialValues.dateTo ||
        values.shift?.id != initialValues.shift?.id;
  }

  @override
  FlexHourDraft buildDraft(String description) => FlexHourDraft.fromCommon(
    buildAttendanceDraft(
      dateFrom: state.values.dateFrom!,
      dateTo: state.values.dateTo!,
      description: description,
    ),
    shift: state.values.shift,
  );
}
