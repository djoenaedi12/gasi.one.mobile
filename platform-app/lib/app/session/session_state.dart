import 'package:flutter/foundation.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

/// Navigation state of the primary application session.
enum SessionPhase {
  restoring,
  companyRequired,
  loginRequired,
  verificationRequired,
  verificationSetupRequired,
  authenticated,
}

/// Readiness of the adapter for pages that have not been migrated yet.
enum LegacyBridgePhase { detached, installing, ready, recovering, unavailable }

@immutable
final class SessionState {
  const SessionState({
    required this.phase,
    required this.legacyBridge,
    this.businessSessionVersion,
  });

  const SessionState.initial()
    : this(
        phase: SessionPhase.restoring,
        legacyBridge: LegacyBridgePhase.detached,
      );

  final SessionPhase phase;
  final LegacyBridgePhase legacyBridge;
  final int? businessSessionVersion;

  bool get isAuthenticated => phase == SessionPhase.authenticated;

  AuthStatus get authStatus {
    switch (phase) {
      case SessionPhase.restoring:
        throw StateError('Session is still restoring.');
      case SessionPhase.companyRequired:
        return AuthStatus.companyRequired;
      case SessionPhase.loginRequired:
        return AuthStatus.loginRequired;
      case SessionPhase.verificationRequired:
        return AuthStatus.verificationRequired;
      case SessionPhase.verificationSetupRequired:
        return AuthStatus.verificationSetupRequired;
      case SessionPhase.authenticated:
        return AuthStatus.authenticated;
    }
  }
}
