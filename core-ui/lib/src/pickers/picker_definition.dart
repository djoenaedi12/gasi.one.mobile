import 'package:flutter/widgets.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

typedef PickerPageBuilder<T> = Widget Function(
  BuildContext context,
  PickerRequest<T> request,
);

enum PickerPresentation { page, sheet, dialog }

/// Type-erased marker used to collect differently typed picker definitions.
abstract interface class PickerDefinitionBase {
  String get id;
}

/// A picker contributed by a feature. Existing registrations open as pages;
/// sheet/dialog registrations build bounded content without a Scaffold.
final class PickerDefinition<T> implements PickerDefinitionBase {
  const PickerDefinition({
    required this.key,
    required PickerPageBuilder<T> pageBuilder,
  }) : builder = pageBuilder,
       presentation = PickerPresentation.page,
       shrinkWrap = false;

  const PickerDefinition.sheet({
    required this.key,
    required PickerPageBuilder<T> contentBuilder,
  }) : builder = contentBuilder,
       presentation = PickerPresentation.sheet,
       shrinkWrap = false;

  const PickerDefinition.dialog({
    required this.key,
    required PickerPageBuilder<T> contentBuilder,
    this.shrinkWrap = false,
  }) : builder = contentBuilder,
       presentation = PickerPresentation.dialog;

  final PickerKey<T> key;
  final PickerPageBuilder<T> builder;
  final PickerPresentation presentation;
  final bool shrinkWrap;

  PickerPageBuilder<T> get pageBuilder => builder;

  @override
  String get id => key.id;
}

/// Narrow UI contract used by consumers that open a registered picker.
abstract interface class PickerLauncher {
  Future<T?> open<T>(
    BuildContext context,
    PickerKey<T> key, {
    PickerRequest<T>? request,
  });
}

final class PickerUnavailableException implements Exception {
  const PickerUnavailableException(this.pickerId);

  final String pickerId;

  @override
  String toString() => 'Picker "$pickerId" is not available.';
}

final class PickerTypeMismatchException implements Exception {
  const PickerTypeMismatchException(this.pickerId, this.expectedType);

  final String pickerId;
  final Type expectedType;

  @override
  String toString() =>
      'Picker "$pickerId" is not registered for $expectedType.';
}
