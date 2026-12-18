import 'package:flutter/widgets.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

final class _Resolver implements NotificationDestinationResolver {
  @override
  NotificationDestination? resolveNotification(
    NotificationInteraction interaction,
    ActiveBusinessContext context,
  ) => null;
}

void main() {
  test('registry combines independently contributed feature capabilities', () {
    const picker = PickerDefinition<String>(
      key: PickerKey('employee'),
      pageBuilder: _picker,
    );
    final resolver = _Resolver();
    final registry = AppFeatureRegistry([
      FeatureModule(
        id: 'attendance',
        routes: {'/attendance': (_) => const SizedBox.shrink()},
        publicRoutes: const {'/attendance'},
        pickers: const [picker],
        notificationResolvers: [resolver],
        supportedLocales: const [Locale('en'), Locale('id')],
      ),
      FeatureModule(
        id: 'leave',
        routes: {'/leave': (_) => const SizedBox.shrink()},
        supportedLocales: const [Locale('en')],
      ),
    ]);

    expect(registry.routes.keys, {'/attendance', '/leave'});
    expect(registry.publicRoutes, {'/attendance'});
    expect(registry.pickers, [picker]);
    expect(registry.notificationResolvers, [resolver]);
    expect(registry.supportedLocales, {const Locale('en'), const Locale('id')});
  });

  test(
    'registry rejects duplicate modules, routes, and invalid public routes',
    () {
      expect(
        () => AppFeatureRegistry(const [
          FeatureModule(id: 'attendance'),
          FeatureModule(id: 'attendance'),
        ]),
        throwsArgumentError,
      );
      expect(
        () => AppFeatureRegistry([
          FeatureModule(
            id: 'attendance',
            routes: {'/shared': (_) => const SizedBox.shrink()},
          ),
          FeatureModule(
            id: 'leave',
            routes: {'/shared': (_) => const SizedBox.shrink()},
          ),
        ]),
        throwsArgumentError,
      );
      expect(
        () => AppFeatureRegistry(const [
          FeatureModule(id: 'attendance', publicRoutes: {'/missing'}),
        ]),
        throwsArgumentError,
      );
      expect(
        () => AppFeatureRegistry([
          FeatureModule(
            id: 'attendance',
            routes: {'https://external.test': (_) => const SizedBox.shrink()},
          ),
        ]),
        throwsArgumentError,
      );
    },
  );
}

Widget _picker(BuildContext context, PickerRequest<String> request) =>
    const SizedBox.shrink();
