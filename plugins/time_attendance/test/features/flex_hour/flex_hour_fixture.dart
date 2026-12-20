const flexHourEndpoint = '/api/v1/attendance/flex-hour';

Map<String, dynamic> flexHourJson({
  String status = 'DRAFTED',
  int id = 11,
  String shiftName = 'Day shift',
  bool crossDay = false,
}) => {
  'id': id,
  'version': 4,
  'request_no': 'FH-00$id',
  'workflow_status': status,
  'employee': {'id': 7, 'name': 'Employee', 'code': 'E007', 'version': 2},
  'assignment': false,
  'assignee': null,
  'effective_date': '2026-12-07',
  'expiry_date': '2026-12-08',
  'shift': {
    'id': 3,
    'name': shiftName,
    'version': 6,
    'show_in_request': true,
    'schedule_in': crossDay ? '22:00:00' : '08:00:00',
    'schedule_out': crossDay ? '06:00:00' : '17:00:00',
    'cross_day': crossDay,
  },
  'description': 'Flexible schedule',
  'attachment': 'legacy.pdf',
  'medias': [
    {
      'id': 91,
      'version': 0,
      'name': 'evidence.pdf',
      'content_type': 'application/pdf',
      'size': 123,
    },
  ],
  'custom_values': [
    {
      'id': 61,
      'custom_field': {'id': 5, 'name': 'Category'},
      'value': 'Remote',
    },
  ],
  'workflow': {
    'id': 21,
    'version': 0,
    'apply_date': '2026-12-07 09:00:00',
    'workflow_details': [
      {
        'id': 31,
        'node': {'id': 41, 'name': 'Applicant', 'node_type': 'APPLICANT'},
        'executor': {'id': 7, 'name': 'Employee', 'code': 'E007'},
        'workflow_status': 'SUBMITTED',
        'executed_date': '2026-12-07 09:00:00',
      },
    ],
    'workflow_executors': [
      {
        'node': {'id': 51, 'name': 'Manager', 'editable': true},
        'executor': {'id': 8, 'name': 'Manager', 'version': 5},
      },
    ],
  },
};
