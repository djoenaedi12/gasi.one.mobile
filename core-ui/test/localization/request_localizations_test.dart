import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

void main() {
  testWidgets('request labels follow the locale of the page', (tester) async {
    for (final (locale, tabs) in [
      (const Locale('en'), 'Submissions / Approvals'),
      (const Locale('id'), 'Pengajuan / Persetujuan'),
    ]) {
      await tester.pumpWidget(
        Localizations(
          locale: locale,
          delegates: const [
            DefaultWidgetsLocalizations.delegate,
            RequestLocalizations.delegate,
          ],
          child: Builder(
            builder: (context) {
              final strings = RequestLocalizations.of(context);
              return Text('${strings.submissions} / ${strings.approvals}');
            },
          ),
        ),
      );
      expect(find.text(tabs), findsOneWidget);
    }
  });

  test('English messages distinguish zero, one and multiple requests', () {
    const strings = RequestLocalizations(Locale('en', 'US'));
    expect(strings.requests(0), '0 requests');
    expect(strings.bulkRejectTitle(1), 'Reject 1 request?');
    expect(strings.bulkRejectTitle(2), 'Reject 2 requests?');
    expect(strings.loadedRequests(1, 1), '1 of 1 request');
    expect(strings.loadedRequests(2, 7), '2 of 7 requests');
    expect(strings.approveSelection(0), 'Approve');
    expect(strings.approveSelection(2), 'Approve (2)');
    expect(strings.bulkResult(2, 1), '2 succeeded, 1 failed');
    expect(
      strings.actionSucceededTitle(WorkflowAction.revoke),
      'Revocation requested',
    );
  });

  test(
    'Indonesian messages preserve counts, request names and status labels',
    () {
      const strings = RequestLocalizations(Locale('id', 'ID'));
      expect(strings.rejectSelection(0), 'Tolak');
      expect(strings.rejectSelection(2), 'Tolak (2)');
      expect(strings.bulkRejectTitle(1), 'Tolak 1 pengajuan?');
      expect(strings.loadedRequests(2, 7), '2 dari 7 pengajuan');
      expect(strings.bulkResult(2, 1), '2 berhasil, 1 gagal');
      expect(strings.actionSucceededTitle(WorkflowAction.approve), 'Disetujui');
      expect(
        strings.requestInProgress('WFH'),
        'Pengajuan WFH Anda sedang diproses.',
      );
    },
  );

  test(
    'unsupported locales use English and unknown wire statuses pass through',
    () {
      const strings = RequestLocalizations(Locale('fr'));
      expect(strings.status('PENDING'), 'Pending');
      expect(strings.status('NEW_STATUS'), 'NEW_STATUS');
    },
  );
}
