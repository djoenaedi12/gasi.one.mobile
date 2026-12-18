import 'package:flutter/widgets.dart';

/// Recreates the application shell while keeping shared platform services alive.
class AppRestart extends StatefulWidget {
  const AppRestart({super.key, required this.child});

  final Widget child;

  static void restart(BuildContext context) {
    final state = context.findAncestorStateOfType<_AppRestartState>();
    if (state == null) throw StateError('AppRestart is missing.');
    state._restart();
  }

  @override
  State<AppRestart> createState() => _AppRestartState();
}

class _AppRestartState extends State<AppRestart> {
  Key _shellKey = UniqueKey();

  void _restart() => setState(() => _shellKey = UniqueKey());

  @override
  Widget build(BuildContext context) =>
      KeyedSubtree(key: _shellKey, child: widget.child);
}
