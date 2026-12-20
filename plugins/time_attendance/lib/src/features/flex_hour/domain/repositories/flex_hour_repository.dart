import 'package:gasione_core_api/gasione_core_api.dart';

import '../entities/flex_hour.dart';
import '../entities/flex_hour_draft.dart';

abstract interface class FlexHourRepository
    implements WorkflowRequestRepository<FlexHour, FlexHourDraft> {}
