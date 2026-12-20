import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';
import 'package:gasione_plugin_time_attendance/src/features/work_from_home/data/models/work_from_home_model.dart';
import 'package:gasione_plugin_time_attendance/src/features/work_from_home/domain/entities/work_from_home.dart';
import 'package:gasione_plugin_time_attendance/src/features/work_from_home/domain/entities/work_from_home_draft.dart';
import 'package:gasione_plugin_time_attendance/src/features/work_from_home/domain/entities/work_from_home_location_filter.dart';
import 'package:gasione_plugin_time_attendance/src/features/work_from_home/domain/repositories/work_from_home_repository.dart';
import 'package:gasione_plugin_time_attendance/src/features/work_from_home/presentation/pages/work_from_home_page.dart';
import 'package:gasione_plugin_time_attendance/src/localization/l10n/time_attendance_localizations.dart';

import 'work_from_home_model_test.dart' show workFromHomeJson;

final class _Context extends Fake implements BusinessContextProvider {
  @override
  ActiveBusinessContext? activeContext = ActiveBusinessContext(
    company: const CompanyIdentity(
      code: 'ACME',
      baseUrl: 'https://example.test',
    ),
    employee: const EmployeeIdentity(id: 7, name: 'Employee', version: 2),
    username: 'employee',
    serverTimezone: '+07:00',
    isManager: true,
    permissions: const {},
    sessionId: 'session',
  );

  @override
  Stream<ActiveBusinessContext?> get contextChanges => const Stream.empty();
}

final class _Attachments extends Fake implements AttachmentRepository {}

final class _References implements RequestReferenceRepository {
  @override
  Future<Result<PageResult<RequestReference>>> list(
    RequestReferenceKind kind, {
    String search = '',
    int page = 0,
    int size = 20,
    Map<String, Object?> filters = const {},
  }) async {
    final items = switch (kind) {
      RequestReferenceKind.employee => const [
        RequestReference(id: 9, label: 'Alternate approver', version: 4),
        RequestReference(id: 11, label: 'Second employee'),
      ],
      RequestReferenceKind.subordinate => const [
        RequestReference(id: 10, label: 'Colleague'),
      ],
      RequestReferenceKind.workingLocation => const [
        RequestReference(
          id: 3,
          label: 'Home',
          subtitle: 'Jl. Sudirman',
          version: 6,
        ),
        RequestReference(
          id: 4,
          label: 'Client site',
          subtitle: 'Jl. Gatot Subroto',
        ),
      ],
      RequestReferenceKind.shift => const [
        RequestReference(id: 1, label: 'Day shift'),
      ],
    };
    final query = search.toLowerCase();
    final content = [
      for (final item in items)
        if (item.label.toLowerCase().contains(query)) item,
    ];
    return Success(
      PageResult(
        content: content,
        page: page,
        size: size,
        totalElements: content.length,
        totalPages: content.isEmpty ? 0 : 1,
      ),
    );
  }
}

final class _Repository extends Fake implements WorkFromHomeRepository {
  final opened = <int>[];
  final commands = <WorkflowCommand>[];
  final cancelledRequests = <WorkFromHome>[];
  final saves = <({int? id, WorkFromHomeDraft draft, WorkflowAction action})>[];
  final submissionQueries = <RequestQuery>[];
  final approvalQueries = <RequestQuery>[];
  final pendingCountQueries = <RequestQuery>[];
  final loadedApprovalFlows = <int>[];
  final ownerQueries = <({int workflowId, int nodeId, int page, int size})>[];
  int get submissionLoads => submissionQueries.length;
  Completer<Result<double>>? pendingDuration;
  Completer<Result<WorkFromHome>>? pendingSave;
  Completer<Result<void>>? pendingCommand;
  Completer<Result<List<CustomFieldDefinition>>>? pendingCustomFields;
  Completer<Result<List<WorkflowOverrideExecutor>>>? pendingOverrideNodes;
  Completer<Result<List<WorkflowApprovalNode>>>? pendingApprovalFlow;
  var approvalFlowFails = false;
  List<WorkflowApprovalNode> approvalNodes = const [
    WorkflowApprovalNode(id: 51, name: 'Manager', ownerName: 'Reviewer'),
  ];
  int submissionTotal = 1;
  int approvalTotal = 1;
  int submissionPendingTotal = 1;
  int approvalPendingTotal = 1;

  String status = 'DRAFTED';
  WorkFromHome? requestOverride;
  Completer<Result<WorkFromHome>>? pendingFind;
  Completer<Result<PageResult<WorkFromHome>>>? nextListResponse;

  WorkFromHome get request =>
      requestOverride ??
      WorkFromHomeModel.decode(workFromHomeJson(status: status));

  @override
  Future<Result<PageResult<WorkFromHome>>> list(RequestQuery query) async {
    final counting = query.size == 1;
    final submission = query.mode == RequestMode.submission;
    final queries = submission ? submissionQueries : approvalQueries;
    (counting ? pendingCountQueries : queries).add(query);
    if (nextListResponse case final response?) {
      nextListResponse = null;
      return response.future;
    }
    final pendingOnly =
        query.search.isEmpty &&
        query.filters.length == 1 &&
        switch (query.filters[requestStatusFilterKey(query.mode)]) {
          ['PENDING'] => true,
          _ => false,
        };
    final total = switch ((pendingOnly, submission)) {
      (true, true) => submissionPendingTotal,
      (true, false) => approvalPendingTotal,
      (false, true) => submissionTotal,
      (false, false) => approvalTotal,
    };
    return Success(
      PageResult(
        content: [request],
        page: 0,
        size: query.size,
        totalElements: total,
        totalPages: 1,
      ),
    );
  }

  @override
  Future<Result<WorkFromHome>> find(int id) async {
    opened.add(id);
    if (pendingFind case final pending?) return pending.future;
    return Success(request);
  }

  @override
  Future<Result<List<WorkflowApprovalNode>>> approvalFlow(int requestId) async {
    loadedApprovalFlows.add(requestId);
    if (pendingApprovalFlow case final pending?) return pending.future;
    return approvalFlowFails
        ? const FailureResult(NetworkFailure())
        : Success(approvalNodes);
  }

  @override
  Future<Result<PageResult<EmployeeIdentity>>> approvalOwners({
    required int nodeId,
    required int workflowId,
    required int page,
    required int size,
  }) async {
    ownerQueries.add((
      nodeId: nodeId,
      workflowId: workflowId,
      page: page,
      size: size,
    ));
    return Success(
      PageResult(
        content: [
          if (page == 0) const EmployeeIdentity(id: 9, name: 'First owner'),
          if (page == 1) const EmployeeIdentity(id: 10, name: 'Another owner'),
        ],
        page: page,
        size: size,
        totalElements: 2,
        totalPages: 2,
      ),
    );
  }

  @override
  Future<Result<List<CustomFieldDefinition>>> customFields() async {
    if (pendingCustomFields case final pending?) return pending.future;
    return const Success([
      CustomFieldDefinition(
        id: 5,
        name: 'Work category',
        type: 'LIST',
        required: false,
        editable: true,
        defaultValue: 'Remote',
        options: [CustomFieldOption('Remote', 'Remote work')],
      ),
    ]);
  }

  @override
  Future<Result<List<WorkflowOverrideExecutor>>> overrideExecutors(
    int employeeId,
  ) async {
    if (pendingOverrideNodes case final pending?) return pending.future;
    return Success(request.executors);
  }

  @override
  Future<Result<double>> calculateDuration({
    required int employeeId,
    required DateTime dateFrom,
    required DateTime dateTo,
  }) async {
    if (pendingDuration case final pending?) return pending.future;
    return const Success(1);
  }

  @override
  Future<Result<WorkFromHome>> create(
    WorkFromHomeDraft draft, {
    required WorkflowAction action,
  }) async {
    saves.add((id: null, draft: draft, action: action));
    if (pendingSave case final pending?) return pending.future;
    return Success(request);
  }

  @override
  Future<Result<WorkFromHome>> update(
    int id,
    WorkFromHomeDraft draft, {
    required WorkflowAction action,
  }) async {
    saves.add((id: id, draft: draft, action: action));
    if (pendingSave case final pending?) return pending.future;
    return Success(request);
  }

  @override
  Future<Result<void>> cancel(WorkFromHome request) async {
    cancelledRequests.add(request);
    status = 'CANCELLED';
    return const Success(null);
  }

  @override
  Future<Result<int?>> applicantSendBackTarget(int workflowId) async =>
      const Success(31);

  @override
  Future<Result<void>> execute(WorkflowCommand command) async {
    commands.add(command);
    if (pendingCommand case final pending?) return pending.future;
    return const Success(null);
  }
}

Future<void> _openWorkspace(
  WidgetTester tester,
  _Repository repository, {
  Size screen = const Size(900, 1300),
}) async {
  tester.view.devicePixelRatio = 1;
  tester.view.physicalSize = screen;
  addTearDown(tester.view.resetDevicePixelRatio);
  addTearDown(tester.view.resetPhysicalSize);
  final references = _References();
  await tester.pumpWidget(
    PickerScope(
      launcher: PickerRegistry([
        attachmentPicker(),
        ...referencePickers(references),
      ]),
      child: MaterialApp(
        theme: AppTheme.light(),
        builder: AppLoading.init(),
        localizationsDelegates: const [
          ...GlobalMaterialLocalizations.delegates,
          AppLocalizations.delegate,
          RequestLocalizations.delegate,
          TimeAttendanceLocalizations.delegate,
        ],
        supportedLocales: TimeAttendanceLocalizations.supportedLocales,
        home: WorkFromHomePage(
          repository: repository,
          attachments: _Attachments(),
          references: references,
          contextProvider: _Context(),
        ),
      ),
    ),
  );
  await tester.pumpAndSettle();
}

Future<void> _dismissResult(
  WidgetTester tester, {
  AppResultStatus status = AppResultStatus.success,
  String? title,
}) async {
  expect(AppLoading.isVisible, false);
  final result = find.byType(AppResultContent);
  final content = tester.widget<AppResultContent>(result);
  expect(content.status, status);
  final success = status == AppResultStatus.success;
  expect(content.compact, success);
  if (title != null) expect(content.title, title);
  await tester.tap(
    find.descendant(
      of: result,
      matching: find.widgetWithText(AppButton, success ? 'Done' : 'OK'),
    ),
  );
  await tester.pumpAndSettle();
}

void main() {
  for (final (
        status,
        approval,
        requiredStatus,
        buttonLabel,
        title,
        confirmLabel,
      )
      in [
        (
          'APPROVAL_PROCESS',
          true,
          'REJECTED',
          'Reject',
          'Reject this request?',
          'Reject',
        ),
        (
          'APPROVAL_PROCESS',
          true,
          'SENDBACKED',
          'Send back',
          'Send back for revision?',
          'Send back',
        ),
        (
          'SUBMITTED',
          false,
          'PULLBACKED',
          'Pull back',
          'Pull this request back?',
          'Pull back',
        ),
        (
          'APPROVED',
          false,
          'REVOKED',
          'Request revocation',
          'Request revocation?',
          'Send request',
        ),
        (
          'APPROVED',
          true,
          'REVOKED',
          'Revoke',
          'Revoke this approval?',
          'Revoke',
        ),
      ]) {
    testWidgets(
      '$buttonLabel honors the required remark on the refreshed workflow route',
      (tester) async {
        final repository = _Repository()..status = status;
        await _openWorkspace(tester, repository, screen: const Size(390, 844));
        if (approval) {
          await tester.tap(find.text('Approvals'));
          await tester.pumpAndSettle();
          if (status == 'APPROVED') {
            await tester.tap(find.widgetWithText(RequestFilterChip, 'Pending'));
            await tester.pumpAndSettle();
            await tester.tap(
              find.descendant(
                of: find.byType(AppDialog),
                matching: find.text('Approved'),
              ),
            );
            await tester.pumpAndSettle();
          }
        }
        await tester.tap(find.text('WFH-0011'));
        await tester.pumpAndSettle();
        // The server may supply a different route when the action re-fetches the request.
        repository.requestOverride = WorkFromHomeModel.decode(
          workFromHomeJson(status: status, requiredRemarks: [requiredStatus]),
        );
        await tester.tap(find.widgetWithText(AppButton, buttonLabel));
        await tester.pumpAndSettle();
        expect(repository.opened, [11, 11]);
        final dialog = find.ancestor(
          of: find.text(title),
          matching: find.byType(AppDialog),
        );
        final confirm = find.descendant(
          of: dialog,
          matching: find.widgetWithText(AppButton, confirmLabel),
        );
        final field = find.descendant(
          of: dialog,
          matching: find.byType(AppTextFormField),
        );
        await tester.enterText(field, '   ');
        await tester.tap(confirm);
        await tester.pumpAndSettle();
        expect(
          find.descendant(of: dialog, matching: find.text('Required')),
          findsOneWidget,
        );
        expect(repository.commands, isEmpty);
        await tester.enterText(field, '  Update the request  ');
        await tester.tap(confirm);
        await tester.pumpAndSettle();
        expect(repository.commands.single.remark, 'Update the request');
        await _dismissResult(tester);
      },
    );
  }

  testWidgets(
    'bulk reject reads mandatory remarks from selected request details',
    (tester) async {
      final repository = _Repository()..status = 'APPROVAL_PROCESS';
      await _openWorkspace(tester, repository);
      await tester.tap(find.text('Approvals'));
      await tester.pumpAndSettle();
      await tester.longPress(find.text('WFH-0011'));
      await tester.pumpAndSettle();
      repository.requestOverride = WorkFromHomeModel.decode(
        workFromHomeJson(
          status: 'APPROVAL_PROCESS',
          requiredRemarks: ['REJECTED'],
        ),
      );
      await tester.tap(find.widgetWithText(AppButton, 'Reject (1)'));
      await tester.pumpAndSettle();
      expect(repository.opened, [11]);
      final dialog = find.byType(AppDialog);
      await tester.tap(find.widgetWithText(AppButton, 'Reject all'));
      await tester.pumpAndSettle();
      expect(
        find.descendant(of: dialog, matching: find.text('Required')),
        findsOneWidget,
      );
      expect(repository.commands, isEmpty);
      await tester.enterText(
        find.descendant(of: dialog, matching: find.byType(AppTextFormField)),
        'Outside the policy',
      );
      await tester.tap(find.widgetWithText(AppButton, 'Reject all'));
      await tester.pumpAndSettle();
      expect(repository.commands.single.remark, 'Outside the policy');
      await _dismissResult(tester);
    },
  );

  testWidgets('summary retains the Location row when it is empty', (
    tester,
  ) async {
    final repository = _Repository()
      ..requestOverride = WorkFromHomeModel.decode({
        ...workFromHomeJson(status: 'SUBMITTED'),
        'location_str': '   ',
      });
    await _openWorkspace(tester, repository);
    await tester.tap(find.text('WFH-0011'));
    await tester.pumpAndSettle();
    final fields = tester.widget<AppSummaryFields>(
      find.byType(AppSummaryFields),
    );
    expect(fields.fields, contains((label: 'Location', value: '—')));
  });

  testWidgets(
    'working location supports independent multi-select on both tabs',
    (tester) async {
      final repository = _Repository()..status = 'SUBMITTED';
      await _openWorkspace(tester, repository, screen: const Size(390, 844));
      final locationChip = find.widgetWithText(
        RequestFilterChip,
        'Working location',
      );
      final selectedChip = find.widgetWithText(
        RequestFilterChip,
        'Working location · 2',
      );
      Future<void> openPicker(Finder chip) async {
        await tester.ensureVisible(chip);
        await tester.pumpAndSettle();
        await tester.tap(chip);
        await tester.pumpAndSettle();
      }

      List<int> selectedIds(RequestQuery query) =>
          WorkFromHomeLocationFilter.read(query)
              .map((item) => item.id)
              .toList();
      final home = find.widgetWithText(CheckboxListTile, 'Home');
      final clientSite = find.widgetWithText(CheckboxListTile, 'Client site');
      await openPicker(locationChip);
      expect(find.text('Jl. Sudirman'), findsOneWidget);
      await tester.tap(home);
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppButton, 'Apply (1)'), findsOneWidget);
      await tester.tap(clientSite);
      await tester.pumpAndSettle();
      expect(repository.submissionQueries, hasLength(1));
      await tester.tap(find.widgetWithText(AppButton, 'Apply (2)'));
      await tester.pumpAndSettle();
      expect(selectedIds(repository.submissionQueries.last), [3, 4]);
      expect(repository.submissionQueries.last.filters['statusFilter'], [
        'PENDING',
      ]);
      await openPicker(selectedChip);
      expect(tester.widget<CheckboxListTile>(home).value, isTrue);
      expect(tester.widget<CheckboxListTile>(clientSite).value, isTrue);
      await tester.tap(home);
      await tester.pumpAndSettle();
      await tester.tap(find.byTooltip('Close'));
      await tester.pumpAndSettle();
      expect(selectedIds(repository.submissionQueries.last), [3, 4]);

      await tester.tap(find.text('Approvals'));
      await tester.pumpAndSettle();
      expect(selectedIds(repository.approvalQueries.last), isEmpty);
      await openPicker(locationChip);
      expect(tester.widget<CheckboxListTile>(home).value, isFalse);
      await tester.tap(home);
      await tester.pumpAndSettle();
      await tester.tap(clientSite);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(AppButton, 'Apply (2)'));
      await tester.pumpAndSettle();
      expect(selectedIds(repository.approvalQueries.last), [3, 4]);
      expect(repository.approvalQueries.last.filters['approvalStatusFilter'], [
        'PENDING',
      ]);
      await openPicker(selectedChip);
      await tester.tap(find.widgetWithText(AppButton, 'Clear'));
      await tester.pumpAndSettle();
      expect(selectedIds(repository.approvalQueries.last), isEmpty);

      await tester.tap(find.text('Submissions'));
      await tester.pumpAndSettle();
      final clearIcon = find.descendant(
        of: selectedChip,
        matching: find.byIcon(Icons.cancel),
      );
      await tester.drag(
        find.ancestor(
          of: selectedChip,
          matching: find.byType(SingleChildScrollView),
        ),
        const Offset(-350, 0),
      );
      await tester.pumpAndSettle();
      expect(clearIcon.hitTestable(), findsOneWidget);
      await tester.tap(clearIcon);
      await tester.pumpAndSettle();
      expect(selectedIds(repository.submissionQueries.last), isEmpty);
      expect(repository.submissionQueries.last.filters['statusFilter'], [
        'PENDING',
      ]);
      expect(repository.pendingCountQueries, isEmpty);
    },
  );

  test('a late pending page cannot replace a newer badge total', () async {
    final repository = _Repository()..submissionPendingTotal = 7;
    final counts = RequestPendingCountsCubit(
      repository,
      _Context(),
      loadInitially: false,
    );
    addTearDown(counts.close);
    final query = RequestQuery(
      filters: requestPendingFilters(RequestMode.submission),
    );
    final late = Completer<Result<PageResult<WorkFromHome>>>();
    repository.nextListResponse = late;
    final firstRead = counts.loadList(query);
    await counts.loadList(query);
    late.complete(
      Success(
        PageResult(
          content: [],
          page: 0,
          size: query.size,
          totalElements: 12,
          totalPages: 2,
        ),
      ),
    );
    await firstRead;
    expect(counts.state.submission, 7);
    expect(repository.pendingCountQueries, isEmpty);
  });

  test(
    'a failed pending page can still recover its badge independently',
    () async {
      final repository = _Repository()..approvalPendingTotal = 3;
      final counts = RequestPendingCountsCubit(
        repository,
        _Context(),
        loadInitially: false,
      );
      addTearDown(counts.close);
      final failed = Completer<Result<PageResult<WorkFromHome>>>();
      repository.nextListResponse = failed;
      final badge = counts.stream.firstWhere((state) => state.approval == 3);
      final page = counts.loadList(
        RequestQuery(
          mode: RequestMode.approval,
          filters: requestPendingFilters(RequestMode.approval),
        ),
      );
      failed.complete(const FailureResult(NetworkFailure()));
      expect(await page, isA<FailureResult<PageResult<WorkFromHome>>>());
      await badge;
      expect(repository.pendingCountQueries.single.mode, RequestMode.approval);
    },
  );

  testWidgets('both WFH badges count Pending independently of list filters', (
    tester,
  ) async {
    final repository = _Repository()
      ..status = 'SUBMITTED'
      ..submissionTotal = 19
      ..approvalTotal = 13
      ..submissionPendingTotal = 7
      ..approvalPendingTotal = 2;
    await _openWorkspace(tester, repository, screen: const Size(390, 844));

    expect(repository.submissionQueries.single.filters['statusFilter'], [
      'PENDING',
    ]);
    expect(repository.approvalQueries.single.filters['approvalStatusFilter'], [
      'PENDING',
    ]);
    expect(repository.pendingCountQueries, isEmpty);

    final pendingFilter = find.byWidgetPredicate(
      (widget) =>
          widget is RequestFilterChip &&
          widget.label == 'Pending' &&
          widget.active,
    );
    Finder tabCount(String label, String count) => find.descendant(
      of: find.ancestor(of: find.text(label), matching: find.byType(Tab)),
      matching: find.text(count),
    );
    expect(tabCount('Submissions', '7'), findsOneWidget);
    expect(tabCount('Approvals', '2'), findsOneWidget);
    expect(tabCount('Submissions', '19'), findsNothing);
    expect(tabCount('Approvals', '13'), findsNothing);
    expect(pendingFilter, findsOneWidget);
    await tester.tap(
      find.descendant(of: pendingFilter, matching: find.byIcon(Icons.cancel)),
    );
    await tester.pumpAndSettle();
    expect(repository.submissionQueries.last.filters, isEmpty);
    expect(tabCount('Submissions', '7'), findsOneWidget);
    final statusFilter = find.widgetWithText(RequestFilterChip, 'Status');
    expect(statusFilter, findsOneWidget);
    await tester.tap(statusFilter);
    await tester.pumpAndSettle();
    TextStyle? headerTitleStyle() => tester
        .widget<Text>(
          find.descendant(
            of: find.byType(AppDialogHeader),
            matching: find.byType(Text),
          ),
        )
        .style;
    final statusHeaderStyle = headerTitleStyle();
    expect(find.widgetWithText(AppButton, 'Apply'), findsOneWidget);
    await tester.tap(find.widgetWithText(AppCheckboxFormField, 'Draft'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppButton, 'Apply (1)'), findsOneWidget);
    await tester.tap(find.widgetWithText(AppCheckboxFormField, 'Pulled back'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(AppButton, 'Apply (2)'));
    await tester.pumpAndSettle();
    expect(repository.submissionQueries.last.filters['statusFilter'], [
      'DRAFTED',
      'PULLBACKED',
    ]);
    expect(tabCount('Submissions', '7'), findsOneWidget);
    await tester.tap(find.widgetWithText(RequestFilterChip, 'Draft +1'));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppButton, 'Apply (2)'), findsOneWidget);
    await tester.tap(find.widgetWithText(AppButton, 'Clear'));
    await tester.pumpAndSettle();
    expect(repository.submissionQueries.last.filters, isEmpty);
    expect(statusFilter, findsOneWidget);

    await tester.tap(find.text('Approvals'));
    await tester.pumpAndSettle();
    expect(pendingFilter, findsOneWidget);
    expect(repository.approvalQueries.last.filters['approvalStatusFilter'], [
      'PENDING',
    ]);
    await tester.tap(pendingFilter);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppButton, 'Clear'), findsNothing);
    expect(find.widgetWithText(AppButton, 'Apply (1)'), findsNothing);
    await tester.tap(
      find.descendant(
        of: find.byType(AppDialog),
        matching: find.text('Approved'),
      ),
    );
    await tester.pumpAndSettle();
    expect(repository.approvalQueries.last.filters['approvalStatusFilter'], [
      'APPROVED',
    ]);
    expect(find.byType(AppDialog), findsNothing);
    final approvedFilter = find.widgetWithText(RequestFilterChip, 'Approved');
    final approvalLoadsAfterSelection = repository.approvalQueries.length;
    await tester.tap(approvedFilter);
    await tester.pumpAndSettle();
    await tester.tap(
      find.descendant(
        of: find.byType(AppDialog),
        matching: find.text('Approved'),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(AppDialog), findsNothing);
    expect(repository.approvalQueries, hasLength(approvalLoadsAfterSelection));
    await tester.tap(
      find.descendant(of: approvedFilter, matching: find.byIcon(Icons.cancel)),
    );
    await tester.pumpAndSettle();
    expect(repository.approvalQueries.last.filters, isEmpty);
    expect(statusFilter, findsOneWidget);
    await tester.tap(find.widgetWithText(RequestFilterChip, 'Employee'));
    await tester.pumpAndSettle();
    expect(headerTitleStyle(), statusHeaderStyle);
    final employeeAvatar = find.widgetWithText(CircleAvatar, 'AA');
    expect(employeeAvatar, findsOneWidget);
    expect(find.widgetWithText(AppButton, 'Apply'), findsOneWidget);
    final approvalLoads = repository.approvalQueries.length;
    final employeeName = find.text('Alternate approver');
    final employeeCheckbox = find.descendant(
      of: find.widgetWithText(CheckboxListTile, 'Alternate approver'),
      matching: find.byType(Checkbox),
    );
    final checkboxTheme = CheckboxTheme.of(tester.element(employeeCheckbox));
    expect(
      checkboxTheme.shape,
      const RoundedRectangleBorder(
        borderRadius: BorderRadius.all(Radius.circular(AppRadius.xs)),
      ),
    );
    expect(
      checkboxTheme.fillColor?.resolve({WidgetState.selected}),
      AppColors.light.primary,
    );
    expect(
      tester.getCenter(employeeCheckbox).dx,
      lessThan(tester.getCenter(employeeAvatar).dx),
    );
    expect(
      tester.getCenter(employeeAvatar).dx,
      lessThan(tester.getCenter(employeeName).dx),
    );
    await tester.tap(employeeName);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppButton, 'Apply (1)'), findsOneWidget);
    expect(
      tester
          .widget<CheckboxListTile>(
            find.widgetWithText(CheckboxListTile, 'Alternate approver'),
          )
          .value,
      isTrue,
    );
    final employeeSearch = find.descendant(
      of: find.byType(ReferencePickerContent),
      matching: find.byType(TextField),
    );
    await tester.enterText(employeeSearch, 'second');
    await tester.pump(const Duration(milliseconds: 350));
    await tester.pumpAndSettle();
    expect(
      find.widgetWithText(CheckboxListTile, 'Alternate approver'),
      findsNothing,
    );
    await tester.tap(find.widgetWithText(CheckboxListTile, 'Second employee'));
    await tester.pumpAndSettle();
    expect(repository.approvalQueries, hasLength(approvalLoads));

    await tester.tap(find.widgetWithText(AppButton, 'Apply (2)'));
    await tester.pumpAndSettle();
    List<int> selectedEmployeeIds() =>
        RequestEmployeeFilter.read(repository.approvalQueries.last)
            .map((employee) => employee.id)
            .toList();
    expect(selectedEmployeeIds(), [9, 11]);
    final employeeChip = find.widgetWithText(RequestFilterChip, 'Employee · 2');
    expect(employeeChip, findsOneWidget);
    expect(repository.approvalQueries, hasLength(approvalLoads + 1));

    await tester.ensureVisible(employeeChip);
    await tester.pumpAndSettle();
    await tester.tap(employeeChip);
    await tester.pumpAndSettle();
    final alternate = find.widgetWithText(
      CheckboxListTile,
      'Alternate approver',
    );
    final second = find.widgetWithText(CheckboxListTile, 'Second employee');
    expect(tester.widget<CheckboxListTile>(alternate).value, isTrue);
    expect(tester.widget<CheckboxListTile>(second).value, isTrue);
    expect(find.widgetWithText(AppButton, 'Apply (2)'), findsOneWidget);
    await tester.tap(alternate);
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppButton, 'Apply (1)'), findsOneWidget);
    await tester.tap(find.byTooltip('Close'));
    await tester.pumpAndSettle();
    expect(selectedEmployeeIds(), [9, 11]);
    expect(employeeChip, findsOneWidget);

    await tester.tap(employeeChip);
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(AppButton, 'Clear'));
    await tester.pumpAndSettle();
    expect(selectedEmployeeIds(), isEmpty);
    expect(find.widgetWithText(RequestFilterChip, 'Employee'), findsOneWidget);
    expect(tabCount('Submissions', '7'), findsOneWidget);
    expect(tabCount('Approvals', '2'), findsOneWidget);
    expect(repository.pendingCountQueries, isEmpty);

    // Refreshing a filtered list still refreshes both independent pending counts.
    repository.approvalPendingTotal = 5;
    repository.submissionPendingTotal = 8;
    final approvalList = find.byKey(const PageStorageKey(RequestMode.approval));
    await tester.drag(approvalList, const Offset(0, 350));
    await tester.pumpAndSettle();
    expect(
      repository.pendingCountQueries.map((query) => query.mode),
      RequestMode.values,
    );
    expect(tabCount('Submissions', '8'), findsOneWidget);
    expect(tabCount('Approvals', '5'), findsOneWidget);
  });

  testWidgets('previews a draft, opens read-only details, and saves edits', (
    tester,
  ) async {
    final repository = _Repository()..approvalFlowFails = true;
    await _openWorkspace(tester, repository);
    final listAppBar = tester.widget<AppBar>(find.byType(AppBar));
    repository.requestOverride = WorkFromHomeModel.decode({
      ...workFromHomeJson(status: 'DRAFTED'),
      'description': 'Updated reason',
    });

    await tester.tap(find.text('WFH-0011'));
    await tester.pumpAndSettle();
    final preview = find.byType(RequestSummaryDialog);
    expect(preview, findsOneWidget);
    expect(repository.opened, [11]);
    expect(
      find.descendant(of: preview, matching: find.text('Updated reason')),
      findsOneWidget,
    );
    expect(find.text('Request details'), findsNothing);

    await tester.tap(find.text('View details'));
    await tester.pumpAndSettle();
    expect(preview, findsNothing);
    expect(repository.opened, [11, 11]);
    expect(find.text('Request details'), findsOneWidget);
    expect(find.byType(InputDecorator), findsNothing);
    expect(find.byType(AppSwitch), findsNothing);
    final detail = tester.widget<RequestDetailScaffold>(
      find.byType(RequestDetailScaffold),
    );
    expect(detail.actions, isEmpty);
    expect(tester.widget<AppBar>(find.byType(AppBar)).bottom, isNotNull);
    expect(
      tester
          .widget<Divider>(
            find.descendant(
              of: find.byType(AppBar),
              matching: find.byType(Divider),
            ),
          )
          .thickness,
      1,
    );
    final requestedFor = find.widgetWithText(AppFormSection, 'Requested for');
    expect(
      find.descendant(of: requestedFor, matching: find.text('Self')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: requestedFor, matching: find.text('Employee')),
      findsNothing,
    );
    expect(find.widgetWithText(AppFormSection, 'Dates'), findsOneWidget);
    expect(
      find.widgetWithText(AppFormSection, 'Where you will work'),
      findsOneWidget,
    );
    expect(
      find.widgetWithText(AppFormSection, 'Reason and attachment'),
      findsOneWidget,
    );
    expect(find.text('Remote work'), findsOneWidget);
    repository.approvalFlowFails = false;
    final detailScroll = find.descendant(
      of: find.byType(RequestDetailScaffold),
      matching: find.byWidgetPredicate(
        (widget) =>
            widget is Scrollable && widget.axisDirection == AxisDirection.down,
      ),
    );
    final retry = find.text('Retry');
    await tester.scrollUntilVisible(
      retry.hitTestable(),
      250,
      scrollable: detailScroll,
    );
    expect(find.text('Could not load the approval flow.'), findsOneWidget);
    await tester.tap(retry);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(
      find.text('Reviewer').hitTestable(),
      250,
      scrollable: detailScroll,
    );
    final attachments = find.text('Attachments');
    await tester.scrollUntilVisible(
      attachments.hitTestable(),
      -250,
      scrollable: detailScroll,
    );
    await tester.tap(attachments);
    await tester.pumpAndSettle();
    expect(find.text('evidence.pdf'), findsOneWidget);
    expect(find.text('legacy.pdf'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.text('WFH-0011'));
    await tester.pumpAndSettle();
    final edit = find.byTooltip('Edit Work From Remote');
    await tester.tap(edit);
    await tester.pumpAndSettle();
    expect(find.text('Edit Work From Remote'), findsOneWidget);
    final editAppBar = tester.widget<AppBar>(find.byType(AppBar));
    expect(editAppBar.actions, isNull);
    expect(editAppBar.backgroundColor, listAppBar.backgroundColor);
    expect(editAppBar.foregroundColor, listAppBar.foregroundColor);
    expect(find.text('Jakarta'), findsOneWidget);
    expect(find.text('Updated reason'), findsOneWidget);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsNothing);
    expect(preview, findsOneWidget);

    await tester.tap(edit);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextFormField).first, 'Bandung');
    await tester.pump();
    expect(find.text('Save draft'), findsNothing);
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsOneWidget);
    await tester.tap(find.widgetWithText(AppButton, 'Save draft'));
    await tester.pumpAndSettle();
    expect(find.text('Discard changes?'), findsNothing);
    expect(find.text('Your draft was saved.'), findsOneWidget);
    await _dismissResult(tester, title: 'Draft saved');

    final saved = repository.saves.single;
    expect(saved.id, 11);
    expect(saved.action, WorkflowAction.draft);
    expect(saved.draft.location, 'Bandung');
    expect(saved.draft.remark, isEmpty);
    expect(repository.submissionLoads, 2);
    expect(find.text('WFH-0011'), findsOneWidget);
  });

  testWidgets('details show the assignee for an assigned request', (
    tester,
  ) async {
    final repository = _Repository()
      ..requestOverride = WorkFromHomeModel.decode({
        ...workFromHomeJson(),
        'assignment': true,
        'assignee': {'id': 10, 'name': 'Colleague'},
      });
    await _openWorkspace(tester, repository, screen: const Size(390, 844));
    await tester.tap(find.text('WFH-0011'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('View details'));
    await tester.pumpAndSettle();

    final requestedFor = find.widgetWithText(AppFormSection, 'Requested for');
    expect(
      find.descendant(of: requestedFor, matching: find.text('Colleague')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: requestedFor, matching: find.text('Self')),
      findsNothing,
    );
    expect(
      find.descendant(of: requestedFor, matching: find.text('Employee')),
      findsNothing,
    );
    expect(find.byType(AppSwitch), findsNothing);
  });

  testWidgets(
    'approval flow shows latest stages and details retain all executed history',
    (tester) async {
      Map<String, Object?> activity(
        int id,
        int node,
        String status,
        int day,
        String executor, {
        String? remark,
      }) => {
        'id': id,
        'node': {'id': node},
        'workflow_status': status,
        'executed_date': '2026-06-$day 12:00:00',
        'executor': {'id': id, 'name': executor},
        'remark': ?remark,
      };

      final repository = _Repository()
        ..requestOverride = WorkFromHomeModel.decode({
          ...workFromHomeJson(status: 'APPROVAL_PROCESS'),
          'workflow': {
            'id': 21,
            'workflow_details': [
              activity(1, 41, 'SUBMITTED', 18, 'Applicant'),
              activity(
                2,
                51,
                'APPROVED',
                19,
                'Previous reviewer',
                remark: 'Previous review remark',
              ),
              activity(3, 52, 'APPROVED', 20, 'Previous lead'),
              activity(4, 41, 'PULLBACKED', 21, 'Applicant'),
              activity(
                6,
                51,
                'APPROVED',
                23,
                'Actual reviewer',
                remark: 'Verified the schedule',
              ),
              activity(5, 41, 'SUBMITTED', 22, 'Applicant'),
              {
                'id': 7,
                'node': {'id': 53},
                'workflow_status': 'APPROVAL_PROCESS',
                'executor': {'id': 7, 'name': 'Future reviewer'},
              },
            ],
          },
        })
        ..approvalNodes = const [
          WorkflowApprovalNode(id: 40, name: 'Start'),
          WorkflowApprovalNode(id: 41, name: 'Applicant'),
          WorkflowApprovalNode(id: 51, name: 'Manager', status: 'Approved'),
          WorkflowApprovalNode(
            id: 52,
            name: 'Lead reviewer',
            ownerName: 'Current lead',
            status: 'Pending Approval',
          ),
          WorkflowApprovalNode(
            id: 53,
            name: 'Final review',
            ownerName: 'First owner',
            ownerCount: 3,
            status: 'Pending',
          ),
          WorkflowApprovalNode(id: 54, name: 'End'),
        ];
      await _openWorkspace(tester, repository);
      await tester.tap(find.text('WFH-0011'));
      await tester.pumpAndSettle();
      expect(repository.loadedApprovalFlows, [11]);
      expect(repository.ownerQueries, isEmpty);

      void expectTimeline() {
        final timeline = find.byType(RequestApprovalTimeline);
        Finder within(Finder matching) =>
            find.descendant(of: timeline, matching: matching);
        expect(timeline, findsOneWidget);
        expect(
          find.descendant(
            of: timeline,
            matching: find.textContaining('Submitted · 22 Jun 2026'),
          ),
          findsOneWidget,
        );
        expect(within(find.textContaining('Submitted ·')), findsOneWidget);
        expect(within(find.textContaining('Approved ·')), findsOneWidget);
        expect(within(find.text('Actual reviewer')), findsOneWidget);
        expect(
          find.descendant(
            of: timeline,
            matching: find.text('Verified the schedule'),
          ),
          findsOneWidget,
        );
        expect(within(find.text('Previous review remark')), findsNothing);
        expect(within(find.text('Previous reviewer')), findsNothing);
        expect(within(find.text('Previous lead')), findsNothing);
        expect(within(find.text('Current lead')), findsOneWidget);
        expect(within(find.text('Waiting')), findsOneWidget);
        expect(within(find.text('+2')), findsOneWidget);
      }

      expectTimeline();
      expect(find.byType(RequestApprovalHistory), findsNothing);
      await tester.tap(find.text('+2'));
      await tester.pumpAndSettle();
      expect(repository.ownerQueries.single, (
        nodeId: 53,
        workflowId: 21,
        page: 0,
        size: 10,
      ));
      expect(find.text('Approvers'), findsOneWidget);
      await tester.tap(find.widgetWithText(AppButton, 'Load more'));
      await tester.pumpAndSettle();
      expect(repository.ownerQueries.last.page, 1);
      expect(find.text('Another owner'), findsOneWidget);

      final ownersHeader = find.widgetWithText(AppDialogHeader, 'Approvers');
      await tester.tap(
        find.descendant(of: ownersHeader, matching: find.byIcon(Icons.close)),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('View details'));
      await tester.pumpAndSettle();
      final detailScroll = find.descendant(
        of: find.byType(RequestDetailScaffold),
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is Scrollable &&
              widget.axisDirection == AxisDirection.down,
        ),
      );
      await tester.scrollUntilVisible(
        find.text('Current lead').hitTestable(),
        240,
        scrollable: detailScroll,
      );
      expect(repository.loadedApprovalFlows, [11, 11]);
      expect(repository.ownerQueries, hasLength(2));
      expectTimeline();
      await tester.scrollUntilVisible(
        find.text('Approval history'),
        200,
        scrollable: detailScroll,
      );
      final history = find.byType(RequestApprovalHistory);
      expect(history, findsOneWidget);
      Finder historyText(String value) =>
          find.descendant(of: history, matching: find.text(value));
      expect(historyText('Applicant'), findsNothing);
      expect(
        find.descendant(of: history, matching: find.byIcon(Icons.expand_more)),
        findsOneWidget,
      );
      await tester.tap(historyText('Approval history'));
      await tester.pumpAndSettle();
      expect(historyText('Applicant'), findsNWidgets(3));
      expect(historyText('Previous reviewer'), findsOneWidget);
      expect(historyText('Previous review remark'), findsOneWidget);
      expect(historyText('Previous lead'), findsOneWidget);
      expect(historyText('Verified the schedule'), findsOneWidget);
      expect(historyText('Future reviewer'), findsNothing);
      expect(
        tester
            .widgetList<RequestStatusBadge>(
              find.descendant(
                of: history,
                matching: find.byType(RequestStatusBadge),
              ),
            )
            .map((badge) => badge.status),
        [
          WorkflowStatus.submitted,
          WorkflowStatus.approved,
          WorkflowStatus.approved,
          WorkflowStatus.pulledBack,
          WorkflowStatus.submitted,
          WorkflowStatus.approved,
        ],
      );
      await tester.ensureVisible(historyText('Approval history'));
      await tester.tap(historyText('Approval history'));
      await tester.pumpAndSettle();
      expect(historyText('Previous review remark'), findsNothing);
    },
  );

  testWidgets('form and override node loading use skeletons', (tester) async {
    final customFields = Completer<Result<List<CustomFieldDefinition>>>();
    final overrideNodes = Completer<Result<List<WorkflowOverrideExecutor>>>();
    final repository = _Repository()
      ..pendingCustomFields = customFields
      ..pendingOverrideNodes = overrideNodes;
    await _openWorkspace(tester, repository, screen: const Size(390, 844));
    await tester.tap(find.text('New Work From Remote'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));

    expect(find.byType(RequestFormScaffold), findsOneWidget);
    expect(find.byType(AppFieldSkeleton), findsWidgets);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(find.byType(AppPickerFormField<RequestReference>), findsNothing);
    final submit = find.widgetWithText(AppButton, 'Submit');
    expect(tester.widget<AppButton>(submit).onPressed, isNull);
    expect(AppLoading.isVisible, isFalse);

    customFields.complete(const Success([]));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byType(AppPickerFormField<RequestReference>), findsOneWidget);
    final approvals = find.widgetWithText(AppFormSection, 'Approval flow');
    expect(
      find.descendant(of: approvals, matching: find.byType(AppFieldSkeleton)),
      findsOneWidget,
    );
    expect(find.byType(LinearProgressIndicator), findsNothing);
    expect(AppLoading.isVisible, isFalse);

    overrideNodes.complete(Success(repository.request.executors));
    await tester.pumpAndSettle();
    expect(find.byType(AppFieldSkeleton), findsNothing);
    expect(find.byType(AppPickerFormField<EmployeeIdentity>), findsOneWidget);
  });

  testWidgets('detail and approval flow load with their own skeletons', (
    tester,
  ) async {
    final pendingFlow = Completer<Result<List<WorkflowApprovalNode>>>();
    final repository = _Repository()..pendingApprovalFlow = pendingFlow;
    await _openWorkspace(tester, repository, screen: const Size(390, 844));
    await tester.tap(find.text('WFH-0011'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byType(RequestApprovalTimelineSkeleton), findsOneWidget);
    expect(AppLoading.isVisible, isFalse);

    repository.pendingApprovalFlow = null;
    pendingFlow.complete(Success(repository.approvalNodes));
    await tester.pumpAndSettle();
    expect(find.byType(RequestApprovalTimelineSkeleton), findsNothing);

    final pendingDetail = Completer<Result<WorkFromHome>>();
    repository.pendingFind = pendingDetail;
    await tester.tap(find.text('View details'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byType(RequestDetailScaffold), findsOneWidget);
    expect(find.byType(AppFieldSkeleton), findsWidgets);
    expect(find.byType(CircularProgressIndicator), findsNothing);
    expect(AppLoading.isVisible, isFalse);

    repository.pendingFind = null;
    pendingDetail.complete(Success(repository.request));
    await tester.pumpAndSettle();
    expect(find.byType(AppFieldSkeleton), findsNothing);
    expect(find.byType(AppDetailValue), findsWidgets);
  });

  testWidgets('edit refresh and form preparation use skeletons', (
    tester,
  ) async {
    final repository = _Repository();
    await _openWorkspace(tester, repository, screen: const Size(390, 844));
    await tester.tap(find.text('WFH-0011'));
    await tester.pumpAndSettle();
    final pendingDetail = Completer<Result<WorkFromHome>>();
    repository.pendingFind = pendingDetail;
    await tester.tap(find.byTooltip('Edit Work From Remote'));
    await tester.pump();
    expect(
      tester
          .widget<RequestSummaryDialog>(find.byType(RequestSummaryDialog))
          .loadingContent,
      isTrue,
    );
    expect(AppLoading.isVisible, isFalse);

    final pendingFields = Completer<Result<List<CustomFieldDefinition>>>();
    repository.pendingCustomFields = pendingFields;
    repository.pendingFind = null;
    pendingDetail.complete(Success(repository.request));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 350));
    expect(find.byType(RequestFormScaffold), findsOneWidget);
    expect(find.byType(AppFieldSkeleton), findsWidgets);
    expect(AppLoading.isVisible, isFalse);
    expect(repository.loadedApprovalFlows, [11]);

    pendingFields.complete(const Success([]));
    await tester.pumpAndSettle();
    expect(find.byType(AppFieldSkeleton), findsNothing);
    expect(find.byType(AppPickerFormField<RequestReference>), findsOneWidget);
  });

  testWidgets('approval summary waits for fresh data and can retry', (
    tester,
  ) async {
    final pending = Completer<Result<WorkFromHome>>();
    final repository = _Repository()
      ..status = 'SUBMITTED'
      ..pendingFind = pending;
    await _openWorkspace(tester, repository, screen: const Size(390, 844));
    await tester.tap(find.text('Approvals'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('WFH-0011'));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 250));

    final preview = find.byType(RequestSummaryDialog);
    expect(
      find.descendant(of: preview, matching: find.byType(AppSkeleton)),
      findsOneWidget,
    );
    expect(find.text('View details'), findsNothing);
    expect(find.text('Focus work'), findsNothing);
    expect(repository.opened, [11]);

    repository.pendingFind = null;
    repository.requestOverride = WorkFromHomeModel.decode({
      ...workFromHomeJson(status: 'SUBMITTED'),
      'employee': {'id': 7, 'name': 'Employee G', 'code': 'EMP107'},
    });
    pending.complete(const FailureResult(NetworkFailure()));
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: preview, matching: find.byType(AppErrorView)),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(AppButton, 'Retry'));
    await tester.pumpAndSettle();
    expect(repository.opened, [11, 11]);
    expect(
      find.descendant(of: preview, matching: find.text('Focus work')),
      findsOneWidget,
    );
    expect(find.text('View details'), findsOneWidget);

    final header = find.descendant(
      of: preview,
      matching: find.byType(AppDialogHeader),
    );
    expect(
      find.descendant(of: header, matching: find.byType(AppDialogCloseButton)),
      findsOneWidget,
    );
    for (final text in ['Employee G', 'EMP107']) {
      expect(
        find.descendant(of: header, matching: find.text(text)),
        findsOneWidget,
      );
    }
    expect(
      find.descendant(
        of: header,
        matching: find.widgetWithText(CircleAvatar, 'EG'),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(of: preview, matching: find.text('Employee')),
      findsNothing,
    );

    final sendBack = find.widgetWithText(OutlinedButton, 'Send back');
    final reject = find.widgetWithText(OutlinedButton, 'Reject');
    final approve = find.widgetWithText(OutlinedButton, 'Approve');
    expect(tester.getTopLeft(sendBack).dy, tester.getTopLeft(reject).dy);
    expect(tester.getTopLeft(sendBack).dy, tester.getTopLeft(approve).dy);
    expect(
      tester.getTopLeft(sendBack).dx,
      lessThan(tester.getTopLeft(reject).dx),
    );
    expect(
      tester.getTopLeft(reject).dx,
      lessThan(tester.getTopLeft(approve).dx),
    );

    await tester.tap(find.text('View details'));
    await tester.pumpAndSettle();
    final detail = tester.widget<RequestDetailScaffold>(
      find.byType(RequestDetailScaffold),
    );
    expect(detail.actions, isEmpty);
    expect(find.widgetWithText(AppButton, 'Approve'), findsNothing);
    expect(find.widgetWithText(AppButton, 'Reject'), findsNothing);
    expect(find.widgetWithText(AppButton, 'Send back'), findsNothing);
  });

  testWidgets('Approve runs immediately without a confirmation', (
    tester,
  ) async {
    final repository = _Repository()..status = 'APPROVAL_PROCESS';
    await _openWorkspace(tester, repository, screen: const Size(390, 844));
    await tester.tap(find.text('Approvals'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('WFH-0011'));
    await tester.pumpAndSettle();

    final pending = Completer<Result<WorkFromHome>>();
    repository.pendingFind = pending;
    await tester.tap(find.widgetWithText(OutlinedButton, 'Approve'));
    await tester.pump();
    expect(AppLoading.isVisible, true);
    expect(repository.opened, [11, 11]);
    expect(find.byType(AppDialog), findsOneWidget);
    expect(repository.commands, isEmpty);

    pending.complete(Success(repository.request));
    await tester.pumpAndSettle();
    expect(repository.commands.single.action, WorkflowAction.approve);
    expect(repository.commands.single.remark, isEmpty);
    await _dismissResult(tester, title: 'Approved');
  });

  testWidgets('Send back opens Remark and sends to the applicant', (
    tester,
  ) async {
    final repository = _Repository()..status = 'APPROVAL_PROCESS';
    await _openWorkspace(tester, repository, screen: const Size(390, 844));
    await tester.tap(find.text('Approvals'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('WFH-0011'));
    await tester.pumpAndSettle();

    final sendBack = find.widgetWithText(OutlinedButton, 'Send back');
    final dialog = find.ancestor(
      of: find.text('Send back for revision?'),
      matching: find.byType(AppDialog),
    );
    await tester.tap(sendBack);
    await tester.pumpAndSettle();
    expect(
      find.descendant(of: dialog, matching: find.text('What needs to change?')),
      findsOne,
    );
    await tester.tap(
      find.descendant(
        of: dialog,
        matching: find.widgetWithText(OutlinedButton, 'Back'),
      ),
    );
    await tester.pumpAndSettle();
    expect(repository.commands, isEmpty);

    await tester.tap(sendBack);
    await tester.pumpAndSettle();
    await tester.enterText(
      find.descendant(of: dialog, matching: find.byType(TextField)),
      'Update the dates',
    );
    await tester.tap(
      find.descendant(
        of: dialog,
        matching: find.widgetWithText(OutlinedButton, 'Send back'),
      ),
    );
    await tester.pumpAndSettle();
    await _dismissResult(tester, title: 'Sent back');

    final command = repository.commands.single;
    expect(command.action, WorkflowAction.sendBack);
    expect(command.workflowId, 21);
    expect(command.workflowReference['version'], 0);
    expect(command.sendBackDetailId, 31);
    expect(command.remark, 'Update the dates');
  });

  for (final scenario in [
    (
      action: WorkflowAction.reject,
      actionLabel: 'Reject',
      title: 'Reject this request?',
      hint: 'Reason for rejection',
      confirmLabel: 'Reject',
    ),
    (
      action: WorkflowAction.revoke,
      actionLabel: 'Request revocation',
      title: 'Request revocation?',
      hint: 'Why is it being revoked?',
      confirmLabel: 'Send request',
    ),
    (
      action: WorkflowAction.revokeApproval,
      actionLabel: 'Revoke',
      title: 'Revoke this approval?',
      hint: 'Why is it being revoked?',
      confirmLabel: 'Revoke',
    ),
  ]) {
    testWidgets('${scenario.actionLabel} confirms with a remark field', (
      tester,
    ) async {
      final isRequestRevocation = scenario.action == WorkflowAction.revoke;
      final isRevocation =
          isRequestRevocation ||
          scenario.action == WorkflowAction.revokeApproval;
      final response = Completer<Result<void>>();
      final repository = _Repository()
        ..status = isRevocation ? 'APPROVED' : 'APPROVAL_PROCESS'
        ..pendingCommand = response;
      await _openWorkspace(tester, repository, screen: const Size(390, 844));
      if (!isRequestRevocation) {
        await tester.tap(find.text('Approvals'));
        await tester.pumpAndSettle();
        if (scenario.action == WorkflowAction.revokeApproval) {
          await tester.tap(find.widgetWithText(RequestFilterChip, 'Pending'));
          await tester.pumpAndSettle();
          await tester.tap(
            find.descendant(
              of: find.byType(AppDialog),
              matching: find.text('Approved'),
            ),
          );
          await tester.pumpAndSettle();
        }
      }
      await tester.tap(find.text('WFH-0011'));
      await tester.pumpAndSettle();
      final actionButton = find.widgetWithText(AppButton, scenario.actionLabel);
      expect(
        tester.widget<AppButton>(actionButton).variant,
        AppButtonVariant.destructiveOutline,
      );
      await tester.tap(actionButton);
      await tester.pumpAndSettle();

      final dialog = find.ancestor(
        of: find.text(scenario.title),
        matching: find.byType(AppDialog),
      );
      final back = find.descendant(
        of: dialog,
        matching: find.widgetWithText(AppButton, 'Back'),
      );
      final confirm = find.descendant(
        of: dialog,
        matching: find.widgetWithText(AppButton, scenario.confirmLabel),
      );
      final field = find.descendant(
        of: dialog,
        matching: find.byType(AppTextFormField),
      );
      expect(tester.widget<AppTextFormField>(field).hint, scenario.hint);
      expect(
        tester.widget<AppButton>(confirm).variant,
        AppButtonVariant.destructiveOutline,
      );
      expect(tester.getTopLeft(back).dy, tester.getTopLeft(confirm).dy);
      if (!isRevocation) await tester.enterText(field, 'Update the dates');
      await tester.tap(confirm);
      await tester.pump();
      expect(AppLoading.isVisible, true);
      expect(find.byType(AppResultContent), findsNothing);
      response.complete(
        isRevocation
            ? const Success(null)
            : const FailureResult(NetworkFailure()),
      );
      await tester.pumpAndSettle();

      final command = repository.commands.single;
      expect(command.action, scenario.action);
      expect(command.workflowReference['version'], 0);
      expect(command.remark, isRevocation ? '' : 'Update the dates');
      await _dismissResult(
        tester,
        status: isRevocation
            ? AppResultStatus.success
            : AppResultStatus.failure,
        title: isRequestRevocation
            ? 'Revocation requested'
            : isRevocation
            ? 'Revoked'
            : null,
      );
      expect(
        find.byType(RequestSummaryDialog),
        isRevocation ? findsNothing : findsOneWidget,
      );
    });
  }

  for (final status in ['DRAFTED', 'PULLBACKED']) {
    testWidgets('$status preview supports edit and confirmed cancellation', (
      tester,
    ) async {
      final repository = _Repository()..status = status;
      await _openWorkspace(tester, repository, screen: const Size(390, 844));
      await tester.tap(find.text('WFH-0011'));
      await tester.pumpAndSettle();

      final preview = find.byType(RequestSummaryDialog);
      final header = find.descendant(
        of: preview,
        matching: find.byType(AppDialogHeader),
      );
      expect(
        find.descendant(
          of: header,
          matching: find.byType(AppDialogCloseButton),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(of: header, matching: find.byIcon(Icons.edit_outlined)),
        findsOneWidget,
      );
      final cancel = find.descendant(
        of: preview,
        matching: find.widgetWithText(OutlinedButton, 'Cancel'),
      );
      await tester.tap(cancel);
      await tester.pumpAndSettle();
      final confirmation = find.ancestor(
        of: find.text('Cancel this request?'),
        matching: find.byType(AppDialog),
      );
      expect(confirmation, findsOneWidget);
      expect(
        find.descendant(
          of: confirmation,
          matching: find.byType(AppTextFormField),
        ),
        findsNothing,
      );
      await tester.tap(find.widgetWithText(OutlinedButton, 'Keep it'));
      await tester.pumpAndSettle();
      expect(repository.opened, [11]);
      expect(repository.cancelledRequests, isEmpty);
      expect(preview, findsOneWidget);

      await tester.tap(cancel);
      await tester.pumpAndSettle();
      await tester.tap(find.widgetWithText(OutlinedButton, 'Cancel request'));
      await tester.pumpAndSettle();
      await _dismissResult(tester, title: 'Cancelled');

      expect(repository.opened, [11, 11]);
      expect(
        repository.cancelledRequests.single.metadata.status.wireValue,
        status,
      );
      expect(repository.submissionLoads, 2);
      expect(preview, findsNothing);
      expect(find.text('Cancelled'), findsOneWidget);
    });
  }

  testWidgets(
    'requests sent back to the applicant can be edited from preview',
    (tester) async {
      final repository = _Repository()..status = 'SENDBACKED';
      await _openWorkspace(tester, repository);
      await tester.tap(find.text('WFH-0011'));
      await tester.pumpAndSettle();
      expect(find.widgetWithText(AppButton, 'Cancel'), findsNothing);
      repository.requestOverride = WorkFromHomeModel.decode({
        ...workFromHomeJson(status: 'SENDBACKED'),
        'location_str': 'Fresh location',
      });

      await tester.tap(find.byTooltip('Edit Work From Remote'));
      await tester.pumpAndSettle();
      expect(repository.opened, [11, 11]);
      expect(find.text('Edit Work From Remote'), findsOneWidget);
      expect(find.text('Fresh location'), findsOneWidget);

      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();
      expect(find.byType(RequestSummaryDialog), findsOneWidget);
      expect(find.text('Fresh location'), findsOneWidget);
      expect(repository.submissionLoads, 1);
    },
  );

  testWidgets(
    'pull back from the preview rechecks the request and refreshes the list',
    (tester) async {
      final repository = _Repository()..status = 'SUBMITTED';
      await _openWorkspace(tester, repository, screen: const Size(390, 844));
      await tester.tap(find.text('WFH-0011'));
      await tester.pumpAndSettle();
      expect(find.byIcon(Icons.edit_outlined), findsNothing);
      expect(find.widgetWithText(AppButton, 'Cancel'), findsNothing);

      final preview = find.byType(RequestSummaryDialog);
      final pullBack = find.widgetWithText(AppButton, 'Pull back');
      expect(find.descendant(of: preview, matching: pullBack), findsOneWidget);
      expect(repository.opened, [11]);

      await tester.tap(pullBack);
      await tester.pumpAndSettle();
      expect(repository.opened, [11, 11]);
      expect(repository.commands, isEmpty);
      final confirmation = find.ancestor(
        of: find.text('Pull this request back?'),
        matching: find.byType(AppDialog),
      );
      expect(confirmation, findsOneWidget);
      expect(
        find.descendant(
          of: confirmation,
          matching: find.byType(AppTextFormField),
        ),
        findsNothing,
      );
      await tester.tap(find.widgetWithText(FilledButton, 'Pull back'));
      await tester.pumpAndSettle();
      await _dismissResult(tester, title: 'Pulled back');

      expect(preview, findsNothing);
      expect(repository.commands.single.action, WorkflowAction.pullBack);
      expect(repository.commands.single.remark, isEmpty);
      expect(repository.submissionLoads, 2);
    },
  );

  testWidgets(
    'asks before leaving a changed form and preserves it on keep editing',
    (tester) async {
      final repository = _Repository();
      await _openWorkspace(tester, repository, screen: const Size(390, 844));
      final newRequest = find.text('New Work From Remote');
      final back = find.byType(BackButton);
      final confirmation = find.text('Discard changes?');

      await tester.tap(newRequest);
      await tester.pumpAndSettle();
      expect(find.text('Remote work'), findsOneWidget);
      await tester.tap(back);
      await tester.pumpAndSettle();
      expect(confirmation, findsNothing);
      expect(back, findsNothing);

      await tester.tap(newRequest);
      await tester.pumpAndSettle();
      final location = find.byType(TextFormField).first;
      await tester.enterText(location, 'Bandung');
      await tester.pump();
      await tester.tap(back);
      await tester.pumpAndSettle();
      expect(confirmation, findsOneWidget);
      final keep = find.widgetWithText(OutlinedButton, 'Keep editing');
      final discard = find.widgetWithText(OutlinedButton, 'Discard');
      final draft = find.widgetWithText(AppButton, 'Save draft');
      expect(tester.getCenter(keep).dy, tester.getCenter(discard).dy);
      expect(tester.getCenter(keep).dx, lessThan(tester.getCenter(discard).dx));
      expect(
        tester.getTopLeft(draft).dy,
        greaterThan(tester.getBottomLeft(discard).dy),
      );

      tester.platformDispatcher.textScaleFactorTestValue = 1.25;
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await tester.pumpAndSettle();
      expect(
        tester.getTopLeft(discard).dy,
        greaterThan(tester.getBottomLeft(keep).dy),
      );
      expect(
        tester.getTopLeft(draft).dy,
        greaterThan(tester.getBottomLeft(discard).dy),
      );
      tester.platformDispatcher.clearTextScaleFactorTestValue();
      await tester.pumpAndSettle();
      await tester.tap(find.text('Keep editing'));
      await tester.pumpAndSettle();
      expect(confirmation, findsNothing);
      expect(find.text('Bandung'), findsOneWidget);

      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(confirmation, findsOneWidget);
      await tester.tap(find.text('Discard'));
      await tester.pumpAndSettle();
      expect(back, findsNothing);
      expect(repository.saves, isEmpty);
    },
  );

  testWidgets('shows just Submit on the form and submits directly', (
    tester,
  ) async {
    final repository = _Repository();
    await _openWorkspace(tester, repository, screen: const Size(390, 844));
    final listAppBar = tester.widget<AppBar>(find.byType(AppBar));
    await tester.tap(find.text('New Work From Remote'));
    await tester.pumpAndSettle();
    final formAppBar = tester.widget<AppBar>(find.byType(AppBar));
    expect(formAppBar.actions, isNull);
    expect(listAppBar.bottom, isNull);
    expect(formAppBar.bottom, isNotNull);
    expect(
      tester
          .widget<Divider>(
            find.descendant(
              of: find.byType(AppBar),
              matching: find.byType(Divider),
            ),
          )
          .thickness,
      1,
    );
    expect(formAppBar.backgroundColor, listAppBar.backgroundColor);
    expect(formAppBar.foregroundColor, listAppBar.foregroundColor);
    expect(
      find.widgetWithText(AppFormSection, 'Approval flow'),
      findsOneWidget,
    );
    final draftButton = find.widgetWithText(AppButton, 'Save draft');
    final submitButton = find.widgetWithText(AppButton, 'Submit');
    expect(draftButton, findsNothing);
    final assignment = find.byType(AppSwitch);
    expect(assignment, findsOneWidget);
    await tester.tap(assignment);
    await tester.pumpAndSettle();
    expect(find.text('Choose employee'), findsOneWidget);
    final assignee = find.byWidgetPredicate(
      (widget) =>
          widget is AppPickerFormField<EmployeeIdentity> &&
          widget.label == 'Assignee',
    );
    expect(
      find.descendant(of: assignee, matching: find.byIcon(Icons.chevron_right)),
      findsOneWidget,
    );
    await tester.tap(
      find.descendant(of: assignee, matching: find.byType(InkWell)),
    );
    await tester.pumpAndSettle();
    final dialog = find.byType(Dialog);
    expect(dialog, findsOneWidget);
    await tester.tap(find.text('Colleague'));
    await tester.pumpAndSettle();
    expect(dialog, findsNothing);
    expect(
      find.descendant(of: assignee, matching: find.text('Colleague')),
      findsOneWidget,
    );
    await tester.tap(assignment);
    await tester.pumpAndSettle();
    expect(find.text('Choose employee'), findsNothing);

    expect(tester.widget<AppButton>(submitButton).onPressed, isNull);
    await tester.tap(
      find.descendant(
        of: find.byType(AppPickerFormField<DateTimeRange>),
        matching: find.byType(InkWell),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.byType(AppDialog), findsOneWidget);
    await tester.tap(find.text('3'));
    await tester.pumpAndSettle();
    final failedDuration = Completer<Result<double>>();
    repository.pendingDuration = failedDuration;
    await tester.tap(find.text('OK'));
    await tester.pump();
    expect(AppLoading.isVisible, true);
    final snackbar = find.byType(SnackBar);
    expect(snackbar, findsNothing);
    failedDuration.complete(const FailureResult(NetworkFailure()));
    await tester.pumpAndSettle();
    expect(
      find.descendant(
        of: snackbar,
        matching: find.text('Could not calculate duration'),
      ),
      findsOneWidget,
    );
    expect(find.byType(AppResultContent), findsNothing);
    expect(AppLoading.isVisible, false);
    await tester.pump(const Duration(seconds: 4));
    await tester.pumpAndSettle();
    final retriedDuration = Completer<Result<double>>();
    repository.pendingDuration = retriedDuration;
    await tester.tap(find.widgetWithText(AppButton, 'Retry'));
    await tester.pump();
    expect(AppLoading.isVisible, true);
    retriedDuration.complete(const Success(1));
    await tester.pumpAndSettle();
    expect(find.widgetWithText(AppValueField, '1 day'), findsOneWidget);
    expect(AppLoading.isVisible, false);
    expect(snackbar, findsNothing);

    final workingLocation = find.byType(AppPickerFormField<RequestReference>);
    expect(
      find.descendant(
        of: workingLocation,
        matching: find.byIcon(Icons.chevron_right),
      ),
      findsOneWidget,
    );
    await tester.tap(
      find.descendant(of: workingLocation, matching: find.byType(InkWell)),
    );
    await tester.pumpAndSettle();
    expect(dialog, findsOneWidget);
    expect(find.widgetWithText(ListTile, 'Jl. Sudirman'), findsOneWidget);
    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(dialog, findsNothing);
    expect(find.text('Home'), findsOneWidget);
    final reason = find.byWidgetPredicate(
      (widget) => widget is AppTextFormField && widget.label == 'Reason',
    );
    await tester.enterText(
      find.descendant(of: reason, matching: find.byType(TextFormField)),
      'Focus work',
    );
    FocusManager.instance.primaryFocus?.unfocus();
    await tester.pumpAndSettle();
    final approver = find.descendant(
      of: find.byWidgetPredicate(
        (widget) =>
            widget is AppPickerFormField<EmployeeIdentity> &&
            widget.label == 'Manager',
      ),
      matching: find.byType(InkWell),
    );
    await tester.ensureVisible(approver);
    await tester.pumpAndSettle();
    await tester.tap(approver);
    await tester.pumpAndSettle();
    expect(dialog, findsOneWidget);
    await tester.tap(find.text('Alternate approver'));
    await tester.pumpAndSettle();
    expect(dialog, findsNothing);
    expect(find.text('Alternate approver'), findsOneWidget);
    final pendingSave = Completer<Result<WorkFromHome>>();
    repository.pendingSave = pendingSave;
    await tester.tap(submitButton);
    await tester.pump();
    expect(AppLoading.isVisible, true);
    expect(tester.widget<AppButton>(submitButton).onPressed, isNull);
    expect(repository.saves, hasLength(1));
    pendingSave.complete(
      const FailureResult(
        HttpFailure(message: 'Your request collide with another request'),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      find.text('Your request collide with another request'),
      findsOneWidget,
    );
    await _dismissResult(
      tester,
      status: AppResultStatus.failure,
      title: 'Operation failed.',
    );
    expect(tester.widget<AppButton>(submitButton).onPressed, isNotNull);
    expect(find.text('Focus work'), findsOneWidget);
    repository.pendingSave = null;
    repository.submissionPendingTotal = 4;
    await tester.tap(submitButton);
    await tester.pumpAndSettle();
    expect(find.byType(AlertDialog), findsNothing);
    expect(
      find.text('Your Work From Remote request is now in progress.'),
      findsOneWidget,
    );
    final result = find.byType(AppResultContent);
    expect(tester.getSize(result).width, 352);
    expect(
      find.descendant(of: result, matching: find.byIcon(Icons.check_rounded)),
      findsOneWidget,
    );
    final divider = find.descendant(of: result, matching: find.byType(Divider));
    expect(divider, findsNothing);
    await _dismissResult(tester, title: 'Submitted');

    expect(repository.saves, hasLength(2));
    final saved = repository.saves.last;
    expect(saved.id, isNull);
    expect(saved.action, WorkflowAction.submit);
    expect(saved.draft.employee.version, 2);
    expect(saved.draft.workingLocation?.id, 3);
    expect(saved.draft.workingLocation?.version, 6);
    expect(saved.draft.executors.single.employee?.id, 9);
    expect(saved.draft.executors.single.employee?.version, 4);
    expect(saved.draft.location, isEmpty);
    expect(saved.draft.description, 'Focus work');
    expect(saved.draft.dateFrom.day, 3);
    expect(saved.draft.dateTo, saved.draft.dateFrom);
    expect(saved.draft.remark, isEmpty);
    expect(repository.submissionLoads, 2);
    expect(repository.pendingCountQueries.map((query) => query.mode), [
      RequestMode.approval,
    ]);
    final submissionTab = find.ancestor(
      of: find.text('Submissions'),
      matching: find.byType(Tab),
    );
    expect(
      find.descendant(of: submissionTab, matching: find.text('4')),
      findsOneWidget,
    );
  });

  testWidgets('custom period applies only after confirming both dates', (
    tester,
  ) async {
    final repository = _Repository();
    await _openWorkspace(tester, repository);
    await tester.tap(find.text('Period'));
    await tester.pumpAndSettle();
    expect(
      tester
          .widget<AppText>(
            find.descendant(
              of: find.byType(AppDialogHeader),
              matching: find.byType(AppText),
            ),
          )
          .variant,
      AppTextVariant.title,
    );
    Finder radioTile(String label) => find.ancestor(
      of: find.text(label),
      matching: find.byWidgetPredicate(
        (widget) => widget is RadioListTile<Enum>,
      ),
    );
    final customRange = radioTile('Custom range');
    final radioGroup = find.byWidgetPredicate(
      (widget) => widget is RadioGroup<Enum>,
    );
    await tester.tap(customRange);
    await tester.pumpAndSettle();

    await tester.tap(find.text('3'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(repository.submissionLoads, 1);
    expect(
      tester.widget<RadioGroup<Enum>>(radioGroup).groupValue,
      tester.widget<RadioListTile<Enum>>(radioTile('All time')).value,
    );

    await tester.tap(customRange);
    await tester.pumpAndSettle();
    await tester.tap(find.text('3'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('7'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    expect(repository.submissionLoads, 2);
    final filters = repository.submissionQueries.last.filters;
    expect(filters['periodPreset'], 'customRange');
    expect(filters['periodFrom'], endsWith('-03'));
    expect(filters['periodTo'], endsWith('-07'));

    await tester.tap(
      find.byWidgetPredicate(
        (widget) => widget is RequestFilterChip && widget.label.contains(' – '),
      ),
    );
    await tester.pumpAndSettle();
    expect(
      tester.widget<RadioGroup<Enum>>(radioGroup).groupValue,
      tester.widget<RadioListTile<Enum>>(customRange).value,
    );
    await tester.tap(customRange);
    await tester.pumpAndSettle();
    expect(
      tester.widget<AppButton>(find.widgetWithText(AppButton, 'OK')).onPressed,
      isNotNull,
    );
    await tester.tap(find.text('Cancel'));
    await tester.pumpAndSettle();
    expect(repository.submissionLoads, 2);
  });

  test('pending approvals in history stay read-only and duplicate prompts cannot execute', () async {
    final context = _Context();
    final repository = _Repository()..status = 'APPROVAL_PROCESS';
    RequestDetailCubit<WorkFromHome, WorkFromHomeDraft> detail({
      required bool fromQueue,
    }) => RequestDetailCubit<WorkFromHome, WorkFromHomeDraft>(
      repository: repository,
      attachments: _Attachments(),
      contextProvider: context,
      requestId: 11,
      mode: RequestMode.approval,
      allowApprovalActions: fromQueue,
    );
    final history = detail(fromQueue: false);
    final pending = detail(fromQueue: true);
    addTearDown(history.close);
    addTearDown(pending.close);
    await history.load();
    await pending.load();
    expect(history.actionsFor(repository.request), isEmpty);
    expect(
      pending.actionsFor(repository.request),
      contains(WorkflowAction.sendBack),
    );

    final remark = Completer<String?>();
    Future<Result<void>> sendBack(
      RequestDetailCubit<WorkFromHome, WorkFromHomeDraft> cubit,
    ) =>
        cubit.runAction(WorkflowAction.sendBack, confirm: (_) => remark.future);
    expect(await sendBack(history), isA<FailureResult<void>>());
    final action = sendBack(pending);
    expect(await sendBack(pending), isA<FailureResult<void>>());
    remark.complete('Update the dates');
    expect(await action, isA<Success<void>>());
    expect(repository.commands.single.sendBackDetailId, 31);
    expect(repository.commands.single.remark, 'Update the dates');

    final sessionRemark = Completer<String?>();
    final approve = pending.runAction(
      WorkflowAction.approve,
      confirm: (_) => sessionRemark.future,
    );
    context.activeContext = null;
    sessionRemark.complete('Approved');
    expect(await approve, isA<FailureResult<void>>());
    expect(repository.commands, hasLength(1));
  });
}
