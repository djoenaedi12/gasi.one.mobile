import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';

import 'app_dependencies.dart';
import 'app_restart.dart';
import 'app_shell.dart';

/// The host owns the application shell; features provide pages and routes.
class GasioneApp extends StatefulWidget {
  const GasioneApp({super.key, this.dependencies, this.initialize});

  final AppDependencies? dependencies;
  final Future<AppDependencies> Function(GlobalKey<NavigatorState>)? initialize;

  @override
  State<GasioneApp> createState() => _GasioneAppState();
}

class _GasioneAppState extends State<GasioneApp> {
  late final _navigatorKey =
      widget.dependencies?.navigatorKey ?? GlobalKey<NavigatorState>();
  Future<AppDependencies>? _preparation;

  Future<AppDependencies> _loadDependencies() => _preparation ??=
      Future<AppDependencies>.sync(
        () =>
            widget.dependencies ??
            widget.initialize?.call(_navigatorKey) ??
            AppDependencies.initialize(navigatorKey: _navigatorKey),
      ).onError<Object>((error, stack) {
        _preparation = null;
        Error.throwWithStackTrace(error, stack);
      });

  @override
  void dispose() {
    final preparation = _preparation;
    if (preparation != null) {
      unawaited(
        preparation.then<void>(
          (dependencies) => dependencies.dispose(),
          onError: (Object _, StackTrace _) {},
        ),
      );
    } else {
      unawaited(widget.dependencies?.dispose());
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) =>
      // TRANSITION[LEGACY-LOCALIZATION]: remove this wrapper when EPC .tr()
      // callers migrate to ARB. AppRestart and the application shell remain.
      EasyLocalization(
        supportedLocales: const [Locale('en'), Locale('id')],
        path: 'packages/epeoplecare/assets/i18n',
        startLocale: widget.dependencies?.initialLocale,
        saveLocale: false,
        fallbackLocale: const Locale('en'),
        child: AppRestart(
          child: AppShell(
            loadDependencies: _loadDependencies,
            navigatorKey: _navigatorKey,
          ),
        ),
      );
}
