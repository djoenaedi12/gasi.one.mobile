import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

final class _Context implements BusinessContextProvider {
  final changes = StreamController<ActiveBusinessContext?>.broadcast();
  int generation = 1;
  String companyCode = 'ACME';
  @override
  ActiveBusinessContext get activeContext => ActiveBusinessContext(
    company: CompanyIdentity(
      code: companyCode,
      baseUrl: 'https://example.test',
    ),
    employee: const EmployeeIdentity(id: 7, name: 'Employee'),
    username: 'employee',
    serverTimezone: '+07:00',
    isManager: true,
    permissions: {},
    sessionId: 'session-$generation',
  );
  @override
  Stream<ActiveBusinessContext?> get contextChanges => changes.stream;
}

Widget _app(Widget child, {Locale locale = const Locale('en')}) => MaterialApp(
  theme: AppTheme.light(),
  builder: AppLoading.init(),
  locale: locale,
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: [
    ...AppLocalizations.localizationsDelegates,
    RequestLocalizations.delegate,
  ],
  home: child,
);
void main() {
  testWidgets('workspace rebinds replacement controllers and context', (
    tester,
  ) async {
    final originalContext = _Context();
    final replacementContext = _Context();
    final otherCompany = _Context()
      ..generation = 2
      ..companyCode = 'OTHER';
    final approval = RequestListCubit<int>(
      initialQuery: RequestQuery(mode: RequestMode.approval),
      load: (_) async => Success(
        PageResult(
          content: <int>[],
          page: 0,
          size: 20,
          totalElements: 0,
          totalPages: 0,
        ),
      ),
    );
    var originalCalls = 0;
    var replacementCalls = 0;
    RequestListCubit<int> submission(int Function() loadValue) =>
        RequestListCubit<int>(
          initialQuery: RequestQuery(mode: RequestMode.submission),
          load: (_) async => Success(
            PageResult(
              content: [loadValue()],
              page: 0,
              size: 20,
              totalElements: 1,
              totalPages: 1,
            ),
          ),
        );
    final original = submission(() => ++originalCalls);
    final replacement = submission(() => 10 + ++replacementCalls);
    addTearDown(() async {
      await original.close();
      await replacement.close();
      await approval.close();
      await originalContext.changes.close();
      await replacementContext.changes.close();
      await otherCompany.changes.close();
    });

    Widget workspace(_Context context, RequestListCubit<int> cubit) => _app(
      RequestWorkspace<int>(
        title: 'Requests',
        context: context,
        submission: cubit,
        approval: approval,
        idOf: (value) => value,
        cardBuilder: (_, item, _) => Text('row-$item'),
        skeletonBuilder: (_, _) => const SizedBox(height: 64),
      ),
    );

    await tester.pumpWidget(workspace(originalContext, original));
    await tester.pumpAndSettle();
    expect(find.text('row-1'), findsOneWidget);

    await tester.pumpWidget(workspace(replacementContext, replacement));
    await tester.pumpAndSettle();
    expect(find.text('row-11'), findsOneWidget);

    originalContext.generation++;
    originalContext.changes.add(originalContext.activeContext);
    await original.refresh();
    await tester.pumpAndSettle();
    expect(find.text('row-11'), findsOneWidget);
    expect(replacementCalls, 1);

    replacementContext.generation++;
    replacementContext.changes.add(replacementContext.activeContext);
    await tester.pumpAndSettle();
    expect(find.text('row-12'), findsOneWidget);

    await tester.pumpWidget(workspace(otherCompany, replacement));
    await tester.pumpAndSettle();
    expect(find.text('row-13'), findsOneWidget);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'large histories build visible rows lazily and select all loaded approvals',
    (tester) async {
      final context = _Context();
      final rows = List.generate(3000, (i) => i);
      Future<Result<PageResult<int>>> load(RequestQuery _) async => Success(
        PageResult(
          content: rows,
          page: 0,
          size: rows.length,
          totalElements: rows.length,
          totalPages: 1,
        ),
      );
      final submission = RequestListCubit<int>(
        initialQuery: RequestQuery(mode: RequestMode.submission),
        load: load,
      );
      final approval = RequestListCubit<int>(
        initialQuery: RequestQuery(mode: RequestMode.approval),
        load: load,
      );
      final selection = RequestSelectionCubit<int>(
        idOf: (i) => i,
        canSelect: (_) => true,
        canExecute: (_, _) => true,
        execute: (_, _, _) async => const Success<void>(null),
      );
      addTearDown(() async {
        await submission.close();
        await approval.close();
        await selection.close();
      });
      addTearDown(context.changes.close);
      var built = 0;
      await tester.pumpWidget(
        _app(
          RequestWorkspace<int>(
            title: 'Requests',
            context: context,
            submission: submission,
            approval: approval,
            selection: selection,
            idOf: (i) => i,
            cardBuilder: (_, item, mode) {
              built++;
              return SizedBox(height: 64, child: Text('row-$item'));
            },
            skeletonBuilder: (_, _) => const SizedBox(height: 64),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(submission.state.items, hasLength(3000));
      expect(built, lessThan(100));
      expect(find.text('row-2999'), findsNothing);
      await tester.tap(find.text('My Approval'));
      await tester.pumpAndSettle();
      selection.selectAll(approval.state.items);
      await tester.pump();
      expect(selection.state.selectedIds, hasLength(3000));
      expect(built, lessThan(200));
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets('loading reserves the count and sort row on both tabs', (
    tester,
  ) async {
    final context = _Context();
    final responses = {
      for (final mode in [RequestMode.submission, RequestMode.approval])
        mode: Completer<Result<PageResult<int>>>(),
    };
    RequestListCubit<int> list(RequestMode mode) => RequestListCubit<int>(
      initialQuery: RequestQuery(mode: mode),
      load: (_) => responses[mode]!.future,
    );
    final submission = list(RequestMode.submission);
    final approval = list(RequestMode.approval);
    addTearDown(submission.close);
    addTearDown(approval.close);
    addTearDown(context.changes.close);

    await tester.pumpWidget(
      _app(
        RequestWorkspace<int>(
          title: 'Requests',
          context: context,
          submission: submission,
          approval: approval,
          idOf: (item) => item,
          cardBuilder: (_, item, _) => Text('Request $item'),
          skeletonBuilder: (_, _) => const SizedBox(height: 64),
          sortOptionsBuilder: (_, _) => const [
            RequestSortOption(label: 'Newest first', sort: ['updateTime,DESC']),
          ],
        ),
      ),
    );
    await tester.pump();

    final sortLabel = find.text('Newest first');
    final headerSkeleton = find.ancestor(
      of: sortLabel,
      matching: find.byWidgetPredicate(
        (widget) => widget is AppSkeleton && widget.enabled,
      ),
    );
    for (final mode in responses.keys) {
      if (mode == RequestMode.approval) {
        await tester.tap(find.text('My Approval'));
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 400));
      }
      final listView = find.byKey(PageStorageKey(mode));
      expect(headerSkeleton, findsOneWidget);
      expect(
        find.descendant(
          of: headerSkeleton,
          matching: find.text('0 of 0 requests'),
        ),
        findsOneWidget,
      );
      final loadingTop = tester.getTopLeft(listView).dy;
      responses[mode]!.complete(
        Success(
          PageResult(
            content: const [1, 2, 3, 4, 5],
            page: 0,
            size: 20,
            totalElements: 5,
            totalPages: 1,
          ),
        ),
      );
      await tester.pump();
      await tester.pump(const Duration(milliseconds: 400));
      expect(headerSkeleton, findsNothing);
      expect(find.text('5 of 5 requests'), findsOneWidget);
      expect(sortLabel, findsOneWidget);
      expect(tester.getTopLeft(listView).dy, closeTo(loadingTop, 1));
    }
  });

  testWidgets('workspace paginates the active tab and retries a failed page', (
    tester,
  ) async {
    final context = _Context();
    final submissionPages = <int>[];
    final approvalPages = <int>[];
    final nextPage = Completer<Result<PageResult<int>>>();
    PageResult<int> submissionPage(int page) => PageResult(
      content: List.generate(10, (index) => page * 10 + index),
      page: page,
      size: 10,
      totalElements: 20,
      totalPages: 2,
    );
    final submission = RequestListCubit<int>(
      initialQuery: RequestQuery(),
      load: (query) async {
        submissionPages.add(query.page);
        if (query.page == 1 && !nextPage.isCompleted) return nextPage.future;
        return Success(submissionPage(query.page));
      },
    );
    final approval = RequestListCubit<int>(
      initialQuery: RequestQuery(mode: RequestMode.approval),
      load: (query) async {
        approvalPages.add(query.page);
        return Success(
          PageResult(
            content: [30 + query.page],
            page: query.page,
            size: 1,
            totalElements: 2,
            totalPages: 2,
          ),
        );
      },
    );
    addTearDown(submission.close);
    addTearDown(approval.close);
    addTearDown(context.changes.close);

    await tester.pumpWidget(
      _app(
        RequestWorkspace<int>(
          title: 'Requests',
          context: context,
          submission: submission,
          approval: approval,
          idOf: (item) => item,
          cardBuilder: (_, item, _) =>
              SizedBox(height: 100, child: Text('row-$item')),
          skeletonBuilder: (_, _) => const SizedBox(height: 100),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(submissionPages, [0]);
    expect(approvalPages, [0]);
    expect(find.text('Load more'), findsNothing);
    expect(find.text('10 of 20 requests'), findsOneWidget);

    final submissionList = find.byKey(
      const PageStorageKey(RequestMode.submission),
    );
    await tester.drag(submissionList, const Offset(0, -950));
    await tester.pump();
    expect(submissionPages, [0, 1]);
    expect(submission.state.loading, isTrue);
    nextPage.complete(const FailureResult(NetworkFailure()));
    await tester.pumpAndSettle();
    expect(submissionPages, [0, 1]);
    expect(submission.state.items, submissionPage(0).content);
    expect(find.text('10 of 20 requests'), findsOneWidget);

    final retry = find.text('Retry');
    await tester.scrollUntilVisible(
      retry,
      180,
      scrollable: find.descendant(
        of: submissionList,
        matching: find.byType(Scrollable),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(retry);
    await tester.pumpAndSettle();
    expect(submissionPages, [0, 1, 1]);
    expect(submission.state.items, List.generate(20, (index) => index));
    expect(submission.state.hasNext, isFalse);
    expect(find.text('20 of 20 requests'), findsOneWidget);

    await tester.tap(find.text('My Approval'));
    await tester.pumpAndSettle();
    expect(approvalPages, [0, 1]);
    expect(find.text('row-31'), findsOneWidget);
    expect(find.text('2 of 2 requests'), findsOneWidget);
    expect(submissionPages, [0, 1, 1]);
  });

  testWidgets('workspace centers connection errors on both tabs and retries', (
    tester,
  ) async {
    final context = _Context();
    var fail = true;
    Future<Result<PageResult<int>>> load(RequestQuery query) async => fail
        ? const FailureResult(NetworkFailure(message: 'Dio connection error'))
        : Success(
            PageResult(
              content: [7],
              page: 0,
              size: 20,
              totalElements: 1,
              totalPages: 1,
            ),
          );
    final submission = RequestListCubit<int>(
      initialQuery: RequestQuery(mode: RequestMode.submission),
      load: load,
    );
    final approval = RequestListCubit<int>(
      initialQuery: RequestQuery(mode: RequestMode.approval),
      load: load,
    );
    addTearDown(() async {
      await submission.close();
      await approval.close();
    });
    addTearDown(context.changes.close);
    await tester.pumpWidget(
      _app(
        RequestWorkspace<int>(
          title: 'Requests',
          context: context,
          submission: submission,
          approval: approval,
          idOf: (i) => i,
          cardBuilder: (_, item, _) => Text('Request $item'),
          skeletonBuilder: (_, _) => const SizedBox(height: 64),
        ),
        locale: const Locale('id'),
      ),
    );
    await tester.pumpAndSettle();
    void expectCenteredError(RequestMode mode) {
      final list = find.byKey(PageStorageKey(mode));
      final error = find.descendant(
        of: list,
        matching: find.byType(AppErrorView),
      );
      final content = find.descendant(of: error, matching: find.byType(Column));
      final offset = tester.getCenter(content) - tester.getCenter(list);
      expect(offset.distance, lessThan(1));
      expect(
        find.descendant(
          of: error,
          matching: find.text(
            'Tidak dapat terhubung. Periksa koneksi internet Anda.',
          ),
        ),
        findsOneWidget,
      );
    }

    expectCenteredError(RequestMode.submission);
    await tester.tap(find.text('Persetujuan Saya'));
    await tester.pumpAndSettle();
    expectCenteredError(RequestMode.approval);
    expect(find.textContaining('Dio'), findsNothing);
    fail = false;
    await tester.tap(find.text('Coba lagi'));
    await tester.pumpAndSettle();
    expect(find.text('Request 7'), findsOneWidget);
    expect(find.byType(AppErrorView), findsNothing);
    await tester.pumpWidget(const SizedBox());
  });

  for (final (succeeded, message, title) in [
    (2, '2 succeeded, 0 failed', 'Approved'),
    (1, '1 succeeded, 1 failed', 'Some requests could not be processed'),
    (0, '0 succeeded, 2 failed', 'Operation failed.'),
  ]) {
    testWidgets('bulk approval reports $message using its feedback status', (
      tester,
    ) async {
      final context = _Context();
      final remarks = <String>[];
      Future<Result<PageResult<int>>> load(RequestQuery query) async => Success(
        PageResult(
          content: [1, 2],
          page: 0,
          size: 20,
          totalElements: 2,
          totalPages: 1,
        ),
      );
      final submission = RequestListCubit<int>(
        initialQuery: RequestQuery(mode: RequestMode.submission),
        load: load,
      );
      final approval = RequestListCubit<int>(
        initialQuery: RequestQuery(mode: RequestMode.approval),
        load: load,
      );
      final selection = RequestSelectionCubit<int>(
        idOf: (i) => i,
        canSelect: (_) => true,
        canExecute: (_, _) => true,
        execute: (item, _, remark) async {
          remarks.add(remark);
          return item <= succeeded
              ? const Success<void>(null)
              : const FailureResult(ForbiddenFailure());
        },
      );
      addTearDown(() async {
        await submission.close();
        await approval.close();
        await selection.close();
      });
      addTearDown(context.changes.close);
      await tester.pumpWidget(
        _app(
          RequestWorkspace<int>(
            title: 'Requests',
            context: context,
            submission: submission,
            approval: approval,
            selection: selection,
            idOf: (i) => i,
            cardBuilder: (_, item, _) => Text('Request $item'),
            skeletonBuilder: (_, _) => const SizedBox(height: 64),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.tap(find.text('My Approval'));
      await tester.pumpAndSettle();
      selection.selectAll([1, 2]);
      await tester.pumpAndSettle();
      await tester.tap(find.text('Approve (2)'));
      await tester.tap(find.text('Approve (2)'));
      await tester.pumpAndSettle();
      expect(remarks, ['', '']);
      expect(find.byType(AppDialog), findsNothing);
      expect(find.text(message), findsOneWidget);
      final dialog = tester.widget<AppResultContent>(
        find.byType(AppResultContent),
      );
      expect(dialog.title, title);
      expect(
        dialog.status,
        succeeded == 2 ? AppResultStatus.success : AppResultStatus.failure,
      );
      expect(AppLoading.isVisible, false);
      expect(dialog.compact, succeeded == 2);
      await tester.tap(
        find.widgetWithText(AppButton, succeeded == 2 ? 'Done' : 'OK'),
      );
      await tester.pumpAndSettle();
      expect(selection.state.selectedIds, {
        for (var i = succeeded + 1; i <= 2; i++) i,
      });
      if (succeeded < 2) {
        expect(find.text('Approve (${2 - succeeded})'), findsOneWidget);
        expect(find.text('Reject (${2 - succeeded})'), findsOneWidget);
      }
      await tester.pumpWidget(const SizedBox());
    });
  }

  testWidgets('bulk rejection confirms the count and shares one reason', (
    tester,
  ) async {
    final context = _Context();
    RequestListCubit<int> list(RequestMode mode) => RequestListCubit<int>(
      initialQuery: RequestQuery(mode: mode),
      load: (_) async => Success(
        PageResult(
          content: const [1, 2, 3],
          page: 0,
          size: 20,
          totalElements: 3,
          totalPages: 1,
        ),
      ),
    );
    final submission = list(RequestMode.submission);
    final approval = list(RequestMode.approval);
    final actions = <(int, WorkflowAction, String)>[];
    final selection = RequestSelectionCubit<int>(
      idOf: (item) => item,
      canSelect: (item) => item != 3,
      canExecute: (_, _) => true,
      execute: (item, action, remark) async {
        actions.add((item, action, remark));
        return const Success<void>(null);
      },
    );
    addTearDown(context.changes.close);
    addTearDown(submission.close);
    addTearDown(approval.close);
    addTearDown(selection.close);
    await tester.pumpWidget(
      _app(
        RequestWorkspace<int>(
          title: 'Requests',
          context: context,
          submission: submission,
          approval: approval,
          selection: selection,
          idOf: (item) => item,
          cardBuilder: (_, item, _) => ListTile(title: Text('Request $item')),
          skeletonBuilder: (_, _) => const SizedBox(height: 64),
          sortOptionsBuilder: (_, _) => const [
            RequestSortOption(label: 'Newest first', sort: ['id,DESC']),
          ],
        ),
      ),
    );
    await tester.pumpAndSettle();
    await tester.tap(find.text('My Approval'));
    await tester.pumpAndSettle();
    expect(find.text('3 of 3 requests'), findsOneWidget);
    expect(find.text('Newest first'), findsOneWidget);
    await tester.longPress(find.text('Request 1'));
    await tester.pumpAndSettle();
    final master = find.widgetWithText(CheckboxListTile, 'Select all');
    expect(find.widgetWithText(AppBar, 'Requests'), findsOneWidget);
    expect(find.text('3 of 3 requests'), findsNothing);
    expect(find.text('Newest first'), findsNothing);
    expect(tester.widget<CheckboxListTile>(master).value, isNull);

    await tester.tap(find.text('Select all'));
    await tester.pumpAndSettle();
    expect(selection.state.selectedIds, {1, 2});
    expect(tester.widget<CheckboxListTile>(master).value, isTrue);
    expect(
      tester.getCenter(find.text('2 selected')).dy,
      greaterThan(tester.getCenter(find.text('Select all')).dy),
    );
    await tester.tap(find.text('Select all'));
    await tester.pumpAndSettle();
    expect(selection.state.selecting, true);
    expect(selection.state.selectedIds, isEmpty);
    expect(tester.widget<CheckboxListTile>(master).value, isFalse);
    expect(find.text('0 selected'), findsOneWidget);
    expect(
      tester
          .widget<AppButton>(find.widgetWithText(AppButton, 'Approve'))
          .onPressed,
      isNull,
    );
    await tester.tap(find.text('Select all'));
    await tester.pumpAndSettle();
    expect(selection.state.selectedIds, {1, 2});
    await tester.tap(find.widgetWithText(AppButton, 'Cancel'));
    await tester.pumpAndSettle();
    expect(selection.state.selecting, false);
    expect(selection.state.selectedIds, isEmpty);
    expect(master, findsNothing);
    expect(find.text('3 of 3 requests'), findsOneWidget);
    expect(find.text('Newest first'), findsOneWidget);

    await tester.longPress(find.text('Request 1'));
    await tester.pumpAndSettle();
    expect(find.text('Approve (1)'), findsOneWidget);
    expect(find.text('Reject (1)'), findsOneWidget);
    final checkboxes = find.descendant(
      of: find.byKey(const PageStorageKey(RequestMode.approval)),
      matching: find.byType(Checkbox),
    );
    expect(checkboxes, findsNWidgets(3));
    final checkboxTheme = CheckboxTheme.of(tester.element(checkboxes.first));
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
      (checkboxTheme.side as WidgetStateBorderSide).resolve({})?.color,
      AppColors.light.input,
    );
    await tester.tap(checkboxes.at(1));
    await tester.pumpAndSettle();

    final reject = find.widgetWithText(AppButton, 'Reject (2)');
    final approve = find.widgetWithText(AppButton, 'Approve (2)');
    expect(
      tester.widget<AppButton>(reject).variant,
      AppButtonVariant.destructiveOutline,
    );
    expect(
      tester.widget<AppButton>(approve).variant,
      AppButtonVariant.successOutline,
    );
    await tester.tap(reject);
    await tester.pumpAndSettle();
    expect(find.text('Reject 2 requests?'), findsOneWidget);
    expect(
      find.text('One reason will be recorded on every request you selected.'),
      findsOneWidget,
    );
    await tester.tap(find.widgetWithText(OutlinedButton, 'Back'));
    await tester.pumpAndSettle();
    expect(actions, isEmpty);
    expect(selection.state.selectedIds, {1, 2});

    await tester.tap(reject);
    await tester.pumpAndSettle();
    final reason = find.descendant(
      of: find.byType(AppDialog),
      matching: find.byType(TextFormField),
    );
    expect(find.text('Reason for rejection'), findsOneWidget);
    await tester.enterText(reason, ' Outside the policy ');
    await tester.tap(find.widgetWithText(OutlinedButton, 'Reject all'));
    await tester.pumpAndSettle();
    expect(find.text('2 succeeded, 0 failed'), findsOneWidget);
    expect(find.widgetWithText(AppResultContent, 'Rejected'), findsOneWidget);
    await tester.tap(find.widgetWithText(AppButton, 'Done'));
    await tester.pumpAndSettle();
    expect(actions, [
      (1, WorkflowAction.reject, 'Outside the policy'),
      (2, WorkflowAction.reject, 'Outside the policy'),
    ]);
    expect(selection.state.selectedIds, isEmpty);
    await tester.pumpWidget(const SizedBox());
  });

  testWidgets(
    'workspace retains mode queries, swipes, and clears selection on Back/session switch',
    (tester) async {
      final context = _Context();
      Future<Result<PageResult<int>>> load(RequestQuery query) async => Success(
        PageResult(
          content: [context.generation],
          page: 0,
          size: 10,
          totalElements: 1,
          totalPages: 1,
        ),
      );
      final submission = RequestListCubit<int>(
        initialQuery: RequestQuery(mode: RequestMode.submission),
        load: load,
      );
      final approval = RequestListCubit<int>(
        initialQuery: RequestQuery(mode: RequestMode.approval),
        load: load,
      );
      final selection = RequestSelectionCubit<int>(
        idOf: (i) => i,
        canSelect: (_) => true,
        canExecute: (_, _) => true,
        execute: (_, _, _) async => const Success<void>(null),
      );
      addTearDown(() async {
        await submission.close();
        await approval.close();
        await selection.close();
      });
      addTearDown(context.changes.close);
      await tester.pumpWidget(
        _app(
          RequestWorkspace<int>(
            title: 'Requests',
            context: context,
            submission: submission,
            approval: approval,
            selection: selection,
            idOf: (i) => i,
            cardBuilder: (_, item, mode) =>
                ListTile(title: Text('${mode.name}-$item')),
            skeletonBuilder: (_, _) => const SizedBox(height: 64),
            filterBuilder: (context, mode, query) => TextButton(
              onPressed: () => Navigator.pop(context, <String, Object?>{
                'status': 'APPROVED',
              }),
              child: const Text('Apply filter'),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      await tester.enterText(find.byType(TextFormField), 'invoice');
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      expect(submission.state.query.search, 'invoice');
      await tester.tap(find.byTooltip('Filter'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Apply filter'));
      await tester.pumpAndSettle();
      expect(submission.state.query.filters, {'status': 'APPROVED'});
      await tester.drag(find.byType(TabBarView), const Offset(-700, 0));
      await tester.pumpAndSettle();
      expect(find.text('approval-1'), findsOneWidget);
      await tester.enterText(find.byType(TextFormField), 'pending');
      await tester.pump(const Duration(milliseconds: 350));
      await tester.pumpAndSettle();
      expect(approval.state.query.search, 'pending');
      await tester.longPress(find.text('approval-1'));
      await tester.pumpAndSettle();
      expect(selection.state.selectedIds, {1});
      expect(find.text('1 selected'), findsOneWidget);
      await tester.binding.handlePopRoute();
      await tester.pumpAndSettle();
      expect(selection.state.selecting, false);
      expect(find.text('Requests'), findsOneWidget);
      await tester.tap(find.text('My Submission'));
      await tester.pumpAndSettle();
      expect(
        tester
            .widget<TextFormField>(find.byType(TextFormField))
            .controller!
            .text,
        'invoice',
      );
      expect(submission.state.query.filters, {'status': 'APPROVED'});
      context.generation = 2;
      context.changes.add(context.activeContext);
      await tester.pumpAndSettle();
      expect(find.text('submission-2'), findsOneWidget);
      expect(find.text('submission-1'), findsNothing);
      expect(submission.state.query.search, '');
      expect(approval.state.query.search, '');
      expect(selection.state.selectedIds, isEmpty);
      await tester.pumpWidget(const SizedBox());
    },
  );

  testWidgets(
    'filter chips scroll in one row and merge apply and clear updates',
    (tester) async {
      final context = _Context();
      Future<Result<PageResult<int>>> load(RequestQuery query) async => Success(
        PageResult(
          content: const [1],
          page: 0,
          size: 10,
          totalElements: 1,
          totalPages: 1,
        ),
      );
      final submission = RequestListCubit<int>(
        initialQuery: RequestQuery(filters: const {'periodFrom': '2026-06-01'}),
        load: load,
      );
      final approval = RequestListCubit<int>(
        initialQuery: RequestQuery(mode: RequestMode.approval),
        load: load,
      );
      addTearDown(() async {
        await submission.close();
        await approval.close();
      });
      addTearDown(context.changes.close);

      await tester.pumpWidget(
        _app(
          RequestWorkspace<int>(
            title: 'Requests',
            searchHint: 'Search remote-work requests',
            submissionLabel: 'Submissions',
            approvalLabel: 'Approvals',
            context: context,
            submission: submission,
            approval: approval,
            idOf: (item) => item,
            cardBuilder: (_, item, _) => Text('Request $item'),
            skeletonBuilder: (_, _) => const SizedBox(height: 64),
            sortOptionsBuilder: (_, _) => const [
              RequestSortOption(
                label: 'Newest first',
                sort: ['updateTime,DESC'],
              ),
              RequestSortOption(
                label: 'Oldest first',
                sort: ['updateTime,ASC'],
              ),
            ],
            primaryActionBuilder: (_, mode) => mode == RequestMode.submission
                ? const RequestWorkspaceAction(
                    label: 'New request',
                    onPressed: null,
                    icon: Icons.add,
                  )
                : null,
            filtersBuilder: (context, mode, query) => [
              RequestFilterDefinition(
                label: query.filters.containsKey('statuses')
                    ? 'Pending'
                    : 'Status',
                active: query.filters.containsKey('statuses'),
                clear: const RequestFilterUpdate(removedKeys: {'statuses'}),
                open: (context) async {
                  var pending = false;
                  final applied = await showDialog<bool>(
                    context: context,
                    builder: (dialogContext) => StatefulBuilder(
                      builder: (context, setDialogState) => AlertDialog(
                        title: const Text('Status'),
                        content: CheckboxListTile(
                          value: pending,
                          title: const Text('Pending'),
                          onChanged: (value) =>
                              setDialogState(() => pending = value ?? false),
                        ),
                        actions: [
                          TextButton(
                            onPressed: () => Navigator.pop(dialogContext, true),
                            child: const Text('Apply'),
                          ),
                        ],
                      ),
                    ),
                  );
                  if (applied != true) return null;
                  return RequestFilterUpdate(
                    values: {
                      'statuses': pending ? ['PENDING'] : <String>[],
                    },
                  );
                },
              ),
              RequestFilterDefinition(
                label: 'Period',
                active: query.filters.containsKey('periodFrom'),
                open: (_) async => null,
              ),
              RequestFilterDefinition(
                label: 'Customer Experience and Operations',
                active: false,
                open: (_) async => null,
              ),
              RequestFilterDefinition(
                label: 'Employee Jane Smith',
                active: query.filters.containsKey('employee'),
                open: (_) async =>
                    const RequestFilterUpdate(values: {'employee': 7}),
              ),
            ],
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Search remote-work requests'), findsOneWidget);
      expect(find.text('Submissions'), findsOneWidget);
      expect(find.text('Approvals'), findsOneWidget);
      expect(find.text('New request'), findsOneWidget);
      expect(find.text('Status'), findsOneWidget);
      expect(find.text('Period'), findsOneWidget);
      expect(find.text('1 of 1 request'), findsOneWidget);
      expect(find.text('Newest first'), findsOneWidget);
      final rightEdge = tester.getTopRight(find.byType(TextFormField)).dx;
      final sortButton = find.ancestor(
        of: find.text('Newest first'),
        matching: find.byWidgetPredicate((widget) => widget is TextButton),
      );
      final sortArrow = find.descendant(
        of: sortButton,
        matching: find.byIcon(Icons.keyboard_arrow_down),
      );
      expect(tester.getTopRight(find.text('Reset')).dx, closeTo(rightEdge, 1));
      expect(tester.getTopRight(sortArrow).dx, closeTo(rightEdge, 1));

      await tester.tap(find.text('Newest first'));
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
      await tester.tap(find.text('Oldest first'));
      await tester.pumpAndSettle();
      expect(submission.state.query.sort, ['updateTime,ASC']);

      await tester.tap(find.text('Status'));
      await tester.pumpAndSettle();
      expect(find.byType(Dialog), findsOneWidget);
      await tester.tap(find.text('Pending'));
      await tester.tap(find.text('Apply'));
      await tester.pumpAndSettle();

      expect(submission.state.query.filters, {
        'periodFrom': '2026-06-01',
        'statuses': ['PENDING'],
      });
      expect(find.text('Pending'), findsOneWidget);

      await tester.tap(find.byIcon(Icons.cancel));
      await tester.pumpAndSettle();
      expect(submission.state.query.filters, {'periodFrom': '2026-06-01'});
      expect(find.text('Status'), findsOneWidget);

      final employee = find.text('Employee Jane Smith');
      final period = find.text('Period');
      expect(tester.getCenter(employee).dy, tester.getCenter(period).dy);
      expect(employee.hitTestable(), findsNothing);
      final filters = find.ancestor(
        of: period,
        matching: find.byWidgetPredicate(
          (widget) =>
              widget is SingleChildScrollView &&
              widget.scrollDirection == Axis.horizontal,
        ),
      );
      final reset = find.text('Reset');
      final resetPosition = tester.getCenter(reset);
      await tester.drag(filters, const Offset(-600, 0));
      await tester.pumpAndSettle();
      expect(employee.hitTestable(), findsOneWidget);
      expect(tester.getCenter(reset), resetPosition);
      await tester.tap(employee);
      await tester.pumpAndSettle();
      expect(submission.state.query.filters, {
        'periodFrom': '2026-06-01',
        'employee': 7,
      });
    },
  );

  testWidgets(
    'form keeps values after failure and suppresses duplicate submission',
    (tester) async {
      var calls = 0;
      final gate = Completer<Result<void>>();
      final text = TextEditingController();
      addTearDown(text.dispose);
      await tester.pumpWidget(
        _app(
          RequestFormScaffold(
            title: 'Request',
            sections: [TextFormField(controller: text)],
            onSave: (_) {
              calls++;
              return gate.future;
            },
          ),
        ),
      );
      await tester.enterText(find.byType(TextFormField), 'keep this');
      await tester.tap(find.text('Submit'));
      await tester.tap(find.text('Submit'));
      await tester.pump();
      expect(calls, 1);
      expect(AppLoading.isVisible, true);
      expect(find.byType(AppResultContent), findsNothing);
      gate.complete(const FailureResult(NetworkFailure()));
      await tester.pumpAndSettle();
      expect(AppLoading.isVisible, false);
      expect(text.text, 'keep this');
      expect(
        find.text('Unable to connect. Check your internet connection.'),
        findsOneWidget,
      );
    },
  );
  testWidgets(
    'custom fields validate impossible dates and preserve enumeration wire value',
    (tester) async {
      final key = GlobalKey<FormState>();
      final values = <int, String?>{};
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: Form(
              key: key,
              child: RequestCustomFieldsSection(
                fields: const [
                  CustomFieldDefinition(
                    id: 1,
                    name: 'Date',
                    type: 'DATE',
                    required: true,
                    editable: true,
                  ),
                  CustomFieldDefinition(
                    id: 2,
                    name: 'Choice',
                    type: 'ENUMERATION',
                    required: true,
                    editable: true,
                    defaultValue: '3',
                    options: [CustomFieldOption('3', 'First')],
                  ),
                ],
                values: values,
                onChanged: (id, value) => values[id] = value,
              ),
            ),
          ),
        ),
      );
      await tester.enterText(find.byType(TextFormField), '2026-02-31');
      expect(key.currentState!.validate(), false);
      await tester.enterText(find.byType(TextFormField), '2026-02-28');
      expect(key.currentState!.validate(), true);
      key.currentState!.save();
      expect(values, {1: '2026-02-28', 2: '3'});
    },
  );

  testWidgets(
    'form preserves business guidance and quietly handles cancellation',
    (tester) async {
      var cancel = false;
      await tester.pumpWidget(
        _app(
          RequestFormScaffold(
            title: 'Request',
            sections: const [Text('Form content')],
            onSave: (_) async => FailureResult(
              cancel
                  ? const CancelledFailure()
                  : const ValidationFailure(
                      message: 'Attendance date is required',
                    ),
            ),
          ),
        ),
      );
      await tester.tap(find.text('Submit'));
      await tester.pumpAndSettle();
      expect(find.text('Attendance date is required'), findsOneWidget);
      await tester.tap(find.widgetWithText(AppButton, 'OK'));
      await tester.pumpAndSettle();
      cancel = true;
      await tester.tap(find.text('Submit'));
      await tester.pumpAndSettle();
      expect(find.text('Attendance date is required'), findsNothing);
      expect(find.text('The request was cancelled.'), findsNothing);
      expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, 'Submit'))
            .onPressed,
        isNotNull,
      );
    },
  );
}
