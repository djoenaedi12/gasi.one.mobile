import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

final class RequestSelectionState<T> {
  RequestSelectionState._({
    Map<int, T> selected = const {},
    this.selecting = false,
    this.busy = false,
    this.result,
  }) : _selected = Map.unmodifiable(selected),
       selectedIds = Set.unmodifiable(selected.keys);

  final Map<int, T> _selected;
  final Set<int> selectedIds;
  final bool selecting;
  final bool busy;
  final BulkActionResult? result;
}

/// Runs single-request actions sequentially and retains failed items for retry.
final class RequestSelectionCubit<T> extends Cubit<RequestSelectionState<T>> {
  RequestSelectionCubit({
    required this.idOf,
    required this.canSelect,
    required this.canExecute,
    required this.execute,
  }) : super(RequestSelectionState<T>._());

  final int Function(T) idOf;
  final bool Function(T) canSelect;
  final bool Function(T, WorkflowAction) canExecute;
  final Future<Result<void>> Function(T, WorkflowAction, String) execute;

  Future<BulkActionResult>? _pending;
  int _generation = 0;

  void toggle(T item) {
    if (isClosed || state.busy || !canSelect(item)) return;
    final selected = {...state._selected};
    final id = idOf(item);
    if (selected.containsKey(id)) {
      selected.remove(id);
    } else {
      selected[id] = item;
    }
    emit(RequestSelectionState<T>._(selected: selected, selecting: true));
  }

  void selectAll(Iterable<T> items) {
    if (isClosed || state.busy) return;
    emit(
      RequestSelectionState<T>._(
        selected: {
          ...state._selected,
          for (final item in items.where(canSelect)) idOf(item): item,
        },
        selecting: true,
      ),
    );
  }

  void deselectAll() {
    if (isClosed || state.busy || !state.selecting) return;
    emit(RequestSelectionState<T>._(selecting: true));
  }

  void done() {
    if (isClosed || state.busy) return;
    clear();
  }

  void clear() {
    if (isClosed) return;
    _generation++;
    emit(RequestSelectionState<T>._(busy: state.busy));
  }

  Future<BulkActionResult> run(WorkflowAction action, {String remark = ''}) {
    final pending = _pending;
    if (pending != null) return pending;
    if (action != WorkflowAction.approve && action != WorkflowAction.reject) {
      throw ArgumentError('Bulk supports approval and rejection only.');
    }
    if (isClosed) {
      return Future.value(BulkActionResult(succeeded: {}, failures: {}));
    }

    final generation = _generation;
    final snapshot = state._selected;
    final operation = Future<BulkActionResult>(() async {
      BulkActionResult? result;
      try {
        result = await _execute(snapshot, action, remark, generation);
        return result;
      } finally {
        _pending = null;
        if (!isClosed) {
          // A batch from an earlier session cannot update the current selection.
          final currentResult = generation == _generation ? result : null;
          final remaining = {...state._selected}
            ..removeWhere(
              (id, _) => currentResult?.succeeded.contains(id) == true,
            );
          emit(
            RequestSelectionState<T>._(
              selected: remaining,
              selecting: remaining.isNotEmpty,
              result: currentResult,
            ),
          );
        }
      }
    });
    _pending = operation;
    emit(
      RequestSelectionState<T>._(
        selected: snapshot,
        selecting: state.selecting,
        busy: true,
      ),
    );
    return operation;
  }

  Future<BulkActionResult> _execute(
    Map<int, T> snapshot,
    WorkflowAction action,
    String remark,
    int generation,
  ) async {
    final succeeded = <int>{};
    final failures = <int, Failure>{};
    for (final entry in snapshot.entries) {
      if (isClosed || generation != _generation) break;
      Result<void> result;
      try {
        result = canExecute(entry.value, action)
            ? await execute(entry.value, action, remark)
            : const FailureResult(ForbiddenFailure());
      } catch (_) {
        result = const FailureResult(UnknownFailure());
      }
      if (isClosed || generation != _generation) break;
      switch (result) {
        case Success<void>():
          succeeded.add(entry.key);
        case FailureResult<void>(:final failure):
          failures[entry.key] = failure;
      }
    }
    return BulkActionResult(succeeded: succeeded, failures: failures);
  }
}
