import 'package:flutter/material.dart';

/// Extracts an internal path; external URLs never match a local page.
String? appRoutePath(String? name) {
  final uri = name == null ? null : Uri.tryParse(name);
  return uri == null || uri.hasScheme || uri.hasAuthority ? null : uri.path;
}

bool isPublicFeatureRoute(String? name, Set<String> publicRoutes) =>
    publicRoutes.contains(appRoutePath(name));

Route<dynamic>? buildAppRoute(
  RouteSettings settings, {
  required Map<String, WidgetBuilder> pages,
  RouteFactory? fallback,
}) {
  final builder = pages[appRoutePath(settings.name)];
  if (builder == null) return fallback?.call(settings);
  return MaterialPageRoute<void>(settings: settings, builder: builder);
}
