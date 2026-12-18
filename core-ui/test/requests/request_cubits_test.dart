import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

PageResult<int> _page(List<int> items, {int page = 0, int totalPages = 1}) =>
    PageResult(
      content: items,
      page: page,
      size: 10,
      totalElements: items.length,
      totalPages: totalPages,
    );
void main() {
  test(
    'new search ignores late responses and keeps separate mode queries',
    () async {
      final old = Completer<Result<PageResult<int>>>();
      final cubit = RequestListCubit<int>(
        initialQuery: RequestQuery(mode: RequestMode.submission),
        load: (query) async =>
            query.search.isEmpty ? old.future : Success(_page([2])),
      );
      addTearDown(cubit.close);
      final first = cubit.refresh();
      await cubit.setQuery(
        search: 'new',
        filters: {'status': 'approved'},
        sort: ['id,DESC'],
      );
      old.complete(Success(_page([1])));
      await first;
      expect(cubit.state.items, [2]);
      expect(cubit.state.query.search, 'new');
      expect(cubit.state.query.filters, {'status': 'approved'});
      expect(cubit.state.query.sort, ['id,DESC']);
    },
  );
  test('pagination failure keeps rows and retries the same page', () async {
    var failed = false;
    final pages = <int>[];
    final cubit = RequestListCubit<int>(
      initialQuery: RequestQuery(mode: RequestMode.approval),
      load: (query) async {
        pages.add(query.page);
        if (query.page == 0) return Success(_page([1], totalPages: 2));
        if (!failed) {
          failed = true;
          return const FailureResult(NetworkFailure());
        }
        return Success(_page([2], page: 1, totalPages: 2));
      },
    );
    addTearDown(cubit.close);
    await cubit.refresh();
    await cubit.nextPage();
    expect(cubit.state.items, [1]);
    expect(cubit.state.failure, isA<NetworkFailure>());
    await cubit.nextPage();
    expect(cubit.state.items, [1, 2]);
    expect(pages, [0, 1, 1]);
    expect(cubit.state.hasNext, false);
  });
  test('a repeated page keeps existing rows and reports failure', () async {
    final cubit = RequestListCubit<int>(
      initialQuery: RequestQuery(),
      load: (_) async => Success(_page([1], totalPages: 2)),
    );
    addTearDown(cubit.close);

    await cubit.refresh();
    await cubit.nextPage();
    expect(cubit.state.items, [1]);
    expect(cubit.state.failure, isA<InvalidResponseFailure>());
  });
  test('session clear invalidates pending reads immediately', () async {
    final pending = Completer<Result<PageResult<int>>>();
    final cubit = RequestListCubit<int>(
      initialQuery: RequestQuery(mode: RequestMode.submission),
      load: (_) => pending.future,
    );
    addTearDown(cubit.close);
    final result = cubit.refresh();
    cubit.clear();
    pending.complete(Success(_page([7])));
    await result;
    expect(cubit.state.items, isEmpty);
    expect(cubit.state.initialized, false);
  });
  test(
    'bulk prevents duplicate requests and retry excludes successful items',
    () async {
      final gate = Completer<void>();
      var failSecond = true;
      final calls = <int>[];
      final selection = RequestSelectionCubit<int>(
        idOf: (i) => i,
        canSelect: (i) => i != 3,
        canExecute: (item, action) => item != 4,
        execute: (item, action, remark) async {
          calls.add(item);
          await gate.future;
          return item == 2 && failSecond
              ? const FailureResult(NetworkFailure())
              : const Success<void>(null);
        },
      );
      addTearDown(selection.close);
      selection.selectAll([1, 2, 3, 4]);
      expect(selection.state.selectedIds, {1, 2, 4});
      final first = selection.run(WorkflowAction.approve);
      expect(selection.state.busy, isTrue);
      expect(identical(first, selection.run(WorkflowAction.approve)), true);
      gate.complete();
      final result = await first;
      expect(result.succeeded, {1});
      expect(result.failures.keys, {2, 4});
      expect(selection.state.result, same(result));
      expect(selection.state.busy, isFalse);
      expect(calls, [1, 2]);
      expect(selection.state.selectedIds, {2, 4});
      failSecond = false;
      await selection.run(WorkflowAction.reject);
      expect(calls, [1, 2, 2]);
      selection.done();
      expect(selection.state.selecting, false);
      expect(selection.state.selectedIds, isEmpty);
    },
  );
  test('session clear stops bulk before another item is sent', () async {
    final gate = Completer<Result<void>>();
    final calls = <int>[];
    final selection = RequestSelectionCubit<int>(
      idOf: (i) => i,
      canSelect: (_) => true,
      canExecute: (_, _) => true,
      execute: (item, _, _) {
        calls.add(item);
        return gate.future;
      },
    );
    addTearDown(selection.close);
    selection.selectAll([1, 2]);
    final pending = selection.run(WorkflowAction.approve);
    await Future<void>.delayed(Duration.zero);
    selection.clear();
    gate.complete(const Success<void>(null));
    await pending;
    expect(calls, [1]);
    expect(selection.state.selectedIds, isEmpty);
    expect(selection.state.result, isNull);
    expect(selection.state.busy, isFalse);
  });
}
