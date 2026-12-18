import 'dart:io';

import 'package:flutter/material.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

import 'official_store.dart';

/// Shows the device-access decision inside the application's MaterialApp.
/// Startup checks [allows] before creating auth services or restoring a session.
/// Native inspection and policy evaluation have already completed at startup.
class DeviceAccessGate extends StatelessWidget {
  const DeviceAccessGate({
    super.key,
    required this.security,
    required this.child,
  });

  final DeviceSecurity security;
  final Widget child;

  static bool allows(DeviceSecurity security) =>
      security.signatureValid && !security.unsafeDevice;

  @override
  Widget build(BuildContext context) {
    // An invalid application signature takes precedence over device settings.
    if (allows(security)) return child;

    return AppDeviceAccessDeniedPage(
      security: security,
      onExit: () => exit(0),
      onGetOfficialApp: openOfficialStore,
    );
  }
}
