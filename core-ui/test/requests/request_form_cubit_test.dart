import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

class _Context implements BusinessContextProvider {
  @override
  final activeContext = ActiveBusinessContext(
    company: const CompanyIdentity(
      code: 'ACME',
      baseUrl: 'https://example.test',
    ),
    employee: const EmployeeIdentity(id: 7, name: 'Employee'),
    username: 'employee',
    serverTimezone: '+07:00',
    isManager: false,
    permissions: const {},
    sessionId: 'test',
  );

  @override
  Stream<ActiveBusinessContext?> get contextChanges => const Stream.empty();
}

class _AmountDraft extends WorkflowRequestDraft {
  _AmountDraft.fromCommon(super.draft, this.amount) : super.from();

  final int amount;
}

class _Repository extends Fake
    implements WorkflowRequestRepository<WorkflowRequest, _AmountDraft> {
  _AmountDraft? saved;

  @override
  Future<Result<List<CustomFieldDefinition>>> customFields() async =>
      const Success([
        CustomFieldDefinition(
          id: 9,
          name: 'Category',
          type: 'STRING',
          required: true,
          editable: false,
          defaultValue: 'Example',
          referenceData: {'id': 9, 'name': 'Category', 'version': 3},
        ),
      ]);

  @override
  Future<Result<List<WorkflowOverrideExecutor>>> overrideExecutors(
    int employeeId,
  ) async {
    expect(employeeId, 7);
    return Success([
      WorkflowOverrideExecutor(
        node: WorkflowNode(
          id: 51,
          name: 'Reviewer',
          editable: false,
          ownerType: 'EMPLOYEE',
          ownerIds: [8],
        ),
      ),
    ]);
  }

  @override
  Future<Result<WorkflowRequest>> create(
    _AmountDraft draft, {
    required WorkflowAction action,
  }) async {
    saved = draft;
    return Success(
      WorkflowRequest(
        metadata: RequestMetadata(
          id: 1,
          number: 'REQ-1',
          status: WorkflowStatus.submitted,
          employee: draft.employee,
        ),
        description: draft.description,
        assignment: draft.assignment,
        attachments: draft.attachments,
        customValues: draft.customValues,
        customValueIds: draft.customValueIds,
        executors: draft.executors,
        pendingApprovers: const [],
      ),
    );
  }
}

class _AmountFormCubit
    extends RequestFormCubit<WorkflowRequest, _AmountDraft, int> {
  _AmountFormCubit(_Repository repository)
    : super(
        repository: repository,
        contextProvider: _Context(),
        entityType: 'ExampleRequest',
        initialValues: 0,
      );

  @override
  List<RequestAttachmentRequirement> get attachmentRequirements => const [
    RequestAttachmentRequirement(document: 'Receipt', mandatory: true),
  ];

  @override
  bool get validValues => state.values > 0;

  @override
  _AmountDraft buildDraft(String description) => _AmountDraft.fromCommon(
    buildCommonDraft(description: description),
    state.values,
  );
}

void main() {
  test(
    'a feature with amount input reuses the shared request lifecycle',
    () async {
      final repository = _Repository();
      final cubit = _AmountFormCubit(repository);
      addTearDown(cubit.close);

      await cubit.prepare();
      expect(cubit.state.phase, RequestFormPhase.ready);
      expect(cubit.state.customValues[9], 'Example');
      cubit.setCustomValue(9, 'Changed');
      await cubit.setValues(100);
      cubit.setExecutor(51, const EmployeeIdentity(id: 8, name: 'Reviewer'));
      expect(
        await cubit.save(action: WorkflowAction.submit, description: 'Example'),
        isA<FailureResult<void>>(),
      );
      expect(repository.saved, isNull);

      cubit.setAttachments(const [
        RequestAttachment(
          id: 3,
          name: 'receipt.pdf',
          contentType: 'application/pdf',
          size: 20,
          property: {'documentType': 'Receipt'},
          referenceData: {'id': 3, 'version': 0},
        ),
      ]);
      expect(
        await cubit.save(action: WorkflowAction.submit, description: 'Example'),
        isA<Success<void>>(),
      );
      final draft = repository.saved!;
      expect(draft.amount, 100);
      expect(draft.customValues[9], 'Example');
      expect(draft.customFieldDefinitions[9]?.referenceData, {
        'id': 9,
        'name': 'Category',
        'version': 3,
      });
      expect(draft.executors.single.employee?.id, 8);
      expect(draft.attachments.single.documentType, 'Receipt');
      expect(draft.attachments.single.referenceData['version'], 0);
    },
  );
}
