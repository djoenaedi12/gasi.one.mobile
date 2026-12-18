final class ResetLinkDestination {
  const ResetLinkDestination(this.token);
  final String token;
}

/// Tenant identity comes from validated company configuration, never the link.
final class AuthLinkResolver {
  const AuthLinkResolver();
  ResetLinkDestination? resolveReset(Uri link, {required Uri tenant}) {
    if (link.scheme != 'https' ||
        link.host != tenant.host ||
        link.port != tenant.port ||
        link.userInfo.isNotEmpty ||
        link.hasFragment ||
        link.hasQuery) {
      return null;
    }
    final prefix = [
      ...tenant.pathSegments.where((part) => part.isNotEmpty),
      'password',
      'reset',
    ];
    final segments = link.pathSegments;
    if (segments.length != prefix.length + 1) return null;
    for (var i = 0; i < prefix.length; i++) {
      if (segments[i] != prefix[i]) return null;
    }
    final token = segments.last;
    if (token.isEmpty ||
        token.length > 512 ||
        token.contains('/') ||
        token.contains('\\')) {
      return null;
    }
    return ResetLinkDestination(token);
  }
}
