import 'package:gasione_core_api/gasione_core_api.dart';

/// Evaluates device access rules independently of native plugins and UI.
class DeviceSecurityPolicy {
  const DeviceSecurityPolicy();

  DeviceSecurity evaluate(DeviceSecurityReport report) => DeviceSecurity(
    unsafeDevice:
        report.jailbroken ||
        !report.realDevice ||
        report.developmentMode ||
        report.externalStorage,
    signatureValid: report.signatureValid,
    report: report,
  );
}
