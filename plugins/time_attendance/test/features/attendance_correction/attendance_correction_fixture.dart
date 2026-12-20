const correctionEndpoint = '/api/v1/attendance/correction';

Map<String, dynamic> correctionJson({
  int id = 11,
  String status = 'DRAFTED',
  String? correctionType,
  String? checkIn = '2026-12-07 22:00:00',
  String? checkOut = '2026-12-08 06:00:00',
}) => {
  'id': id,
  'version': 4,
  'request_no': 'AC-00$id',
  'workflow_status': status,
  'employee': {'id': 7, 'name': 'Employee', 'code': 'E007', 'version': 2},
  'assignment': false,
  'attendance_date': '2026-12-07',
  'correction_type': ?correctionType,
  'check_in': checkIn,
  'check_out': checkOut,
  'description': 'Missed check-out',
  'medias': [
    {
      'id': 91,
      'version': 2,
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
    'version': 3,
    'apply_date': '2026-12-08 09:00:00',
    'workflow_details': [
      {
        'id': 31,
        'node': {'id': 41, 'name': 'Applicant', 'node_type': 'APPLICANT'},
        'executor': {'id': 7, 'name': 'Employee', 'code': 'E007'},
        'workflow_status': 'SUBMITTED',
        'executed_date': '2026-12-08 09:00:00',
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
