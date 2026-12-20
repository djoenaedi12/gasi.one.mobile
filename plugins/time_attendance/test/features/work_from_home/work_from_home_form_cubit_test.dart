import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_plugin_time_attendance/src/features/work_from_home/data/models/work_from_home_model.dart';
import 'package:gasione_plugin_time_attendance/src/features/work_from_home/domain/entities/work_from_home.dart';
import 'package:gasione_plugin_time_attendance/src/features/work_from_home/domain/entities/work_from_home_draft.dart';
import 'package:gasione_plugin_time_attendance/src/features/work_from_home/domain/repositories/work_from_home_repository.dart';
import 'package:gasione_plugin_time_attendance/src/features/work_from_home/presentation/cubits/work_from_home_form_cubit.dart';

import 'work_from_home_model_test.dart' show workFromHomeJson;

final class _Context implements BusinessContextProvider {
  @override
  ActiveBusinessContext? activeContext = ActiveBusinessContext(
    company: const CompanyIdentity(
      code: 'ACME',
      baseUrl: 'https://example.test',
    ),
    employee: const EmployeeIdentity(id: 7, name: 'Employee'),
    username: 'employee',
    serverTimezone: '+07:00',
    isManager: true,
    permissions: const {},
    sessionId: 'session',
  );

  @override
  Stream<ActiveBusinessContext?> get contextChanges => const Stream.empty();
}

final class _Repository extends Fake implements WorkFromHomeRepository {
  final durationRequests = <Completer<Result<double>>>[];
  final requestedEmployees = <int>[];
  final executorRequests = <int>[];
  final saved = <WorkFromHomeDraft>[];
  final updates = <int>[];
  final executorResponses =
      <int, Completer<Result<List<WorkflowOverrideExecutor>>>>{};
  List<CustomFieldDefinition> fields = const [];

  @override
  Future<Result<List<CustomFieldDefinition>>> customFields() async =>
      Success(fields);

  @override
  Future<Result<List<WorkflowOverrideExecutor>>> overrideExecutors(
    int employeeId,
  ) async {
    executorRequests.add(employeeId);
    return await (executorResponses[employeeId]?.future ??
        Future.value(const Success([])));
  }

  @override
  Future<Result<double>> calculateDuration({
    required int employeeId,
    required DateTime dateFrom,
    required DateTime dateTo,
  }) {
    requestedEmployees.add(employeeId);
    final completer = Completer<Result<double>>();
    durationRequests.add(completer);
    return completer.future;
  }

  @override
  Future<Result<WorkFromHome>> create(
    WorkFromHomeDraft draft, {
    required WorkflowAction action,
  }) async {
    saved.add(draft);
    return Success(WorkFromHomeModel.decode(workFromHomeJson()));
  }

  @override
  Future<Result<WorkFromHome>> update(
    int id,
    WorkFromHomeDraft draft, {
    required WorkflowAction action,
  }) async {
    updates.add(id);
    saved.add(draft);
    return Success(WorkFromHomeModel.decode(workFromHomeJson()));
  }
}

Future<Result<void>> _save(WorkFromHomeFormCubit cubit) async {
  await cubit.setLocation('Home');
  return cubit.save(action: WorkflowAction.submit, description: 'Focus work');
}

void main() {
  test(
    'new requests preserve the default value of a locked custom field',
    () async {
      final repository = _Repository()
        ..fields = const [
          CustomFieldDefinition(
            id: 5,
            name: 'Category',
            type: 'STRING',
            required: true,
            editable: false,
            defaultValue: 'Remote',
          ),
          CustomFieldDefinition(
            id: 6,
            name: 'Notes',
            type: 'STRING',
            required: false,
            editable: true,
          ),
        ];
      final form = WorkFromHomeFormCubit(
        repository: repository,
        contextProvider: _Context(),
      );
      addTearDown(form.close);
      await form.prepare();
      form.setCustomValue(5, 'Changed');
      form.setCustomValue(6, 'Notes');
      expect(form.state.customValues, {5: 'Remote', 6: 'Notes'});
    },
  );

  test(
    'saving waits for the duration of the latest dates and employee',
    () async {
      final repository = _Repository();
      final context = _Context();
      final today = DateTime(2026, 12, 13);
      final form = WorkFromHomeFormCubit(
        repository: repository,
        contextProvider: context,
      );
      addTearDown(form.close);
      final durations = <double>[];
      final subscription = form.stream
          .map((state) => state.values.duration)
          .distinct()
          .listen((duration) {
            if (duration != null) durations.add(duration);
          });
      addTearDown(subscription.cancel);

      await form.prepare();
      form.setWorkingLocation(const RequestReference(id: 3, label: 'Home'));
      final original = form.setDateRange(from: today, to: today);
      await form.setAssignment(true);
      final assigned = form.setAssignee(
        const EmployeeIdentity(id: 8, name: 'Assignee'),
      );
      final updated = form.setDateRange(
        from: today,
        to: DateTime(2026, 12, 14),
      );

      repository.durationRequests.first.complete(const Success(1));
      await original;
      repository.durationRequests[1].complete(const Success(1));
      await assigned;
      expect(form.state.values.duration, isNull);
      expect(await _save(form), isA<FailureResult<void>>());
      expect(repository.saved, isEmpty);

      repository.durationRequests.last.complete(const Success(2));
      await updated;
      expect(await _save(form), isA<Success<void>>());
      await Future<void>.delayed(Duration.zero);
      expect(durations, [2]);
      expect(repository.requestedEmployees, [7, 8, 8]);
      expect(repository.executorRequests, [7]);
      expect(repository.saved.single.assignee?.id, 8);
      expect(repository.saved.single.dateFrom, today);
      expect(repository.saved.single.dateTo, DateTime(2026, 12, 14));
      expect(repository.saved.single.duration, 2);

      context.activeContext = null;
      expect(await _save(form), isA<FailureResult<void>>());
      expect(repository.saved, hasLength(1));
    },
  );

  test(
    'editing preserves the applicant override nodes across assignment changes',
    () async {
      final repository = _Repository();
      final initialRoute = Completer<Result<List<WorkflowOverrideExecutor>>>()
        ..complete(
          Success([
            WorkflowOverrideExecutor(
              node: WorkflowNode(
                id: 51,
                name: 'Manager',
                editable: false,
                ownerType: 'EMPLOYEE',
                ownerIds: [8, 10],
                version: 2,
              ),
            ),
          ]),
        );
      repository.executorResponses[7] = initialRoute;
      final form = WorkFromHomeFormCubit(
        repository: repository,
        contextProvider: _Context(),
        request: WorkFromHomeModel.decode(workFromHomeJson()),
      );
      addTearDown(form.close);
      await form.prepare();
      expect(form.state.executors.single.employee?.id, 8);
      expect(form.state.values.duration, 2);
      expect(repository.durationRequests, isEmpty);

      await form.setAssignment(true);
      final first = form.setAssignee(
        const EmployeeIdentity(id: 8, name: 'First'),
      );
      final second = form.setAssignee(
        const EmployeeIdentity(id: 9, name: 'Second'),
      );
      expect(await _save(form), isA<FailureResult<void>>());
      expect(repository.saved, isEmpty);
      repository.durationRequests.last.complete(const Success(1));
      await second;
      repository.durationRequests.first.complete(const Success(2));
      await first;

      expect(repository.executorRequests, [7]);
      form.setExecutor(51, const EmployeeIdentity(id: 10, name: 'Reviewer'));
      form.setAttachments([
        ...form.state.attachments,
        const RequestAttachment(
          id: 92,
          name: 'new.jpg',
          contentType: 'image/jpeg',
          size: 120,
          referenceData: {'id': 92, 'version': 0, 'extensions': 'jpg'},
        ),
      ]);

      expect(await _save(form), isA<Success<void>>());
      expect(repository.updates, [11]);
      final saved = repository.saved.single;
      expect(saved.requestNumber, 'WFH-0011');
      expect(saved.workflowId, 21);
      expect(saved.workflowReference, workFromHomeJson()['workflow']);
      expect(saved.version, 4);
      expect(saved.assignee?.id, 9);
      expect(saved.duration, 1);
      expect(saved.executors.single.nodeId, 51);
      expect(saved.executors.single.employee?.id, 10);
      expect(saved.executors.single.node.version, 2);
      expect(saved.executors.single.id, 52);
      expect(saved.executors.single.version, 1);
      expect(saved.attachments.map((item) => item.id), [91, -1, 92]);
      final payload = WorkFromHomeModel.encode(saved, WorkflowAction.submit);
      expect((payload['medias'] as List).map((media) => media['version']), [
        4,
        0,
      ]);
      expect(saved.customValues, {5: 'Remote'});
      expect(saved.customValueIds, {5: 61});
      expect(saved.customFieldDefinitions[5]?.name, 'Work category');
      expect(saved.customValueVersions, {5: 1});
    },
  );

  test(
    'WFH requires a reason for submit and permits an empty draft reason',
    () async {
      final repository = _Repository();
      final form = WorkFromHomeFormCubit(
        repository: repository,
        contextProvider: _Context(),
      );
      addTearDown(form.close);

      await form.prepare();
      await form.setWorkingLocation(
        const RequestReference(id: 3, label: 'Home'),
      );
      final today = DateTime(2026, 12, 13);
      final calculation = form.setDateRange(from: today, to: today);
      repository.durationRequests.single.complete(const Success(1));
      await calculation;

      expect(
        await form.save(action: WorkflowAction.submit, description: ' '),
        isA<FailureResult<void>>(),
      );
      expect(repository.saved, isEmpty);
      expect(
        await form.save(action: WorkflowAction.draft, description: ' '),
        isA<Success<void>>(),
      );
      expect(repository.saved.single.description, isEmpty);
    },
  );
}
