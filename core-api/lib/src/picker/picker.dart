/// A typed identifier for a picker contribution.
final class PickerKey<T> {
  const PickerKey(this.id);

  final String id;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is PickerKey<T> && other.id == id;

  @override
  int get hashCode => Object.hash(T, id);

  @override
  String toString() => 'PickerKey<$T>($id)';
}

/// Common selection type for lookup-style pickers.
final class PickerValue {
  const PickerValue({
    required this.id,
    required this.label,
    this.metadata = const {},
  });

  final Object id;
  final String label;
  final Map<String, Object?> metadata;

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is PickerValue && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

/// Values supplied by a consumer when opening a picker.
final class PickerRequest<T> {
  const PickerRequest({
    this.title,
    this.initialValue,
    this.arguments = const {},
  });

  final String? title;
  final T? initialValue;
  final Map<String, Object?> arguments;
}
