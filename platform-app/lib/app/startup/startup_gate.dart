import 'dart:async';

import 'package:flutter/material.dart';
import 'package:gasione_core_starter/gasione_core_starter.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

/// One splash for the complete startup, inside the application's MaterialApp.
/// Preparation and session restoration share the same minimum two-second timer.
class StartupGate<T> extends StatefulWidget {
  const StartupGate({
    super.key,
    required this.initialize,
    required this.builder,
    this.appVersion,
  });

  /// Called once per attempt (initial mount or explicit retry).
  /// The shell prepares services, checks device access, then restores the session.
  final Future<T> Function() initialize;

  /// Opens the application only after initialization succeeds.
  final Widget Function(T) builder;
  final String? appVersion;

  @override
  State<StartupGate<T>> createState() => _StartupGateState<T>();
}

class _StartupGateState<T> extends State<StartupGate<T>> {
  late Future<T> _initialization;
  bool _initializing = false;
  bool _minimumSplashElapsed = false;
  Timer? _splashTimer;

  Future<T> _start() {
    _initializing = true;
    _minimumSplashElapsed = false;
    _splashTimer?.cancel();
    // Count visible time from the first splash frame, including retry attempts.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _splashTimer = Timer(const Duration(seconds: 2), () {
        if (mounted) setState(() => _minimumSplashElapsed = true);
      });
    });
    return Future<T>.sync(widget.initialize).whenComplete(() {
      _initializing = false;
    });
  }

  @override
  void initState() {
    super.initState();
    _initialization = _start();
  }

  void _retry() {
    if (_initializing || !_minimumSplashElapsed) return;
    final attempt = _start();
    setState(() {
      _initialization = attempt;
    });
  }

  @override
  void dispose() {
    _splashTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => FutureBuilder<T>(
    future: _initialization,
    builder: (context, snapshot) {
      final prepared = snapshot.connectionState == ConnectionState.done;
      if (!_minimumSplashElapsed || !prepared) {
        return AppSplashPage.loading(version: widget.appVersion);
      }
      if (!snapshot.hasError) return widget.builder(snapshot.data as T);
      final strings = AppLocalizations.of(context);
      final message = switch (snapshot.error) {
        ApiException(type: ApiExceptionType.network) => strings.networkError,
        ApiException(type: ApiExceptionType.timeout) => strings.timeoutError,
        ApiException(statusCode: 403) => strings.forbiddenError,
        _ => null,
      };
      return AppSplashPage.failure(
        version: widget.appVersion,
        failureMessage: message,
        onRetry: _retry,
      );
    },
  );
}
