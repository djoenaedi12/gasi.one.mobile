import 'package:flutter/widgets.dart';
import 'package:gasione_core_api/gasione_core_api.dart';

import '../pickers/picker_definition.dart';

/// Contributions owned by one independently developed application feature.
///
/// The host composes these modules; feature packages do not import each other
/// or the host application.
abstract interface class AppFeatureModule {
  String get id;
  Map<String, WidgetBuilder> get routes;
  Set<String> get publicRoutes;
  Iterable<PickerDefinitionBase> get pickers;
  Iterable<NotificationDestinationResolver> get notificationResolvers;
  Iterable<LocalizationsDelegate<dynamic>> get localizationsDelegates;
  Iterable<Locale> get supportedLocales;
}

/// A declarative module for features that do not need a custom module class.
final class FeatureModule implements AppFeatureModule {
  const FeatureModule({
    required this.id,
    this.routes = const {},
    this.publicRoutes = const {},
    this.pickers = const [],
    this.notificationResolvers = const [],
    this.localizationsDelegates = const [],
    this.supportedLocales = const [],
  });

  @override
  final String id;
  @override
  final Map<String, WidgetBuilder> routes;
  @override
  final Set<String> publicRoutes;
  @override
  final Iterable<PickerDefinitionBase> pickers;
  @override
  final Iterable<NotificationDestinationResolver> notificationResolvers;
  @override
  final Iterable<LocalizationsDelegate<dynamic>> localizationsDelegates;
  @override
  final Iterable<Locale> supportedLocales;
}

/// Validated, immutable contributions consumed by the application shell.
final class AppFeatureRegistry {
  AppFeatureRegistry(Iterable<AppFeatureModule> modules) {
    final ids = <String>{};
    final collectedRoutes = <String, WidgetBuilder>{};
    final collectedPublicRoutes = <String>{};
    final collectedPickers = <PickerDefinitionBase>[];
    final collectedNotificationResolvers = <NotificationDestinationResolver>[];
    final collectedLocalizationDelegates = <LocalizationsDelegate<dynamic>>[];
    final collectedSupportedLocales = <Locale>{};

    for (final module in modules) {
      final id = module.id.trim();
      if (id.isEmpty) throw ArgumentError('Feature module id cannot be empty.');
      if (!ids.add(id)) throw ArgumentError('Duplicate feature module: $id');

      for (final route in module.routes.entries) {
        _validateRoute(route.key, module: id);
        if (collectedRoutes.containsKey(route.key)) {
          throw ArgumentError('Duplicate feature route: ${route.key}');
        }
        collectedRoutes[route.key] = route.value;
      }
      for (final route in module.publicRoutes) {
        _validateRoute(route, module: id);
        if (!module.routes.containsKey(route)) {
          throw ArgumentError(
            'Public route "$route" is not registered by feature "$id".',
          );
        }
        collectedPublicRoutes.add(route);
      }
      collectedPickers.addAll(module.pickers);
      collectedNotificationResolvers.addAll(module.notificationResolvers);
      collectedLocalizationDelegates.addAll(module.localizationsDelegates);
      collectedSupportedLocales.addAll(module.supportedLocales);
    }

    routes = Map.unmodifiable(collectedRoutes);
    publicRoutes = Set.unmodifiable(collectedPublicRoutes);
    pickers = List.unmodifiable(collectedPickers);
    notificationResolvers = List.unmodifiable(collectedNotificationResolvers);
    localizationsDelegates = List.unmodifiable(collectedLocalizationDelegates);
    supportedLocales = Set.unmodifiable(collectedSupportedLocales);
  }

  late final Map<String, WidgetBuilder> routes;
  late final Set<String> publicRoutes;
  late final List<PickerDefinitionBase> pickers;
  late final List<NotificationDestinationResolver> notificationResolvers;
  late final List<LocalizationsDelegate<dynamic>> localizationsDelegates;
  late final Set<Locale> supportedLocales;

  static void _validateRoute(String route, {required String module}) {
    final uri = Uri.tryParse(route);
    if (uri == null ||
        !route.startsWith('/') ||
        uri.hasScheme ||
        uri.hasAuthority ||
        uri.hasQuery ||
        uri.hasFragment ||
        uri.path != route) {
      throw ArgumentError(
        'Feature "$module" has an invalid internal route: $route',
      );
    }
  }
}
