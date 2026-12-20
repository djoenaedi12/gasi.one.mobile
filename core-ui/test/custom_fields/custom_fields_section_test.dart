import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

Widget _app(Widget child, {Locale? locale}) => MaterialApp(
  theme: AppTheme.light(),
  locale: locale,
  supportedLocales: AppLocalizations.supportedLocales,
  localizationsDelegates: AppLocalizations.localizationsDelegates,
  home: child,
);

void main() {
  testWidgets(
    'custom fields validate impossible dates and preserve enumeration wire value',
    (tester) async {
      final key = GlobalKey<FormState>();
      final values = <int, String?>{1: '2026-02-31'};
      await tester.pumpWidget(
        _app(
          Scaffold(
            body: Form(
              key: key,
              child: CustomFieldsSection(
                fields: const [
                  CustomFieldDefinition(
                    id: 1,
                    name: 'Date',
                    type: 'DATE',
                    required: true,
                    editable: true,
                  ),
                  CustomFieldDefinition(
                    id: 2,
                    name: 'Choice',
                    type: 'ENUMERATION',
                    required: true,
                    editable: true,
                    defaultValue: '3',
                    options: [CustomFieldOption('3', 'First')],
                  ),
                ],
                values: values,
                onChanged: (id, value) => values[id] = value,
              ),
            ),
          ),
        ),
      );
      expect(key.currentState!.validate(), false);
      await tester.tap(find.byIcon(Icons.calendar_today_outlined));
      await tester.pumpAndSettle();
      expect(find.byType(AppDialog), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(key.currentState!.validate(), true);
      key.currentState!.save();
      expect(values, {
        1: DateTime.now().toIso8601String().substring(0, 10),
        2: '3',
      });
    },
  );

  testWidgets('time fields use the app picker and preserve wire values', (
    tester,
  ) async {
    final key = GlobalKey<FormState>();
    final values = <int, String?>{1: '13:45:22'};
    await tester.pumpWidget(
      _app(
        Scaffold(
          body: Form(
            key: key,
            child: CustomFieldsSection(
              fields: const [
                CustomFieldDefinition(
                  id: 1,
                  name: 'Time',
                  type: 'TIME',
                  required: true,
                  editable: true,
                ),
              ],
              values: values,
              onChanged: (id, value) => values[id] = value,
            ),
          ),
        ),
      ),
    );
    expect(key.currentState!.validate(), true);
    key.currentState!.save();
    expect(values[1], '13:45:22');
    await tester.tap(find.byIcon(Icons.schedule_outlined));
    await tester.pumpAndSettle();
    final picker = tester.widget<TimePickerDialog>(
      find.byType(TimePickerDialog),
    );
    expect(picker.initialEntryMode, TimePickerEntryMode.dial);
    expect(picker.initialTime, const TimeOfDay(hour: 13, minute: 45));
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();
    expect(values[1], '13:45');
  });

  testWidgets('custom fields use core inputs and choice dialogs', (
    tester,
  ) async {
    final key = GlobalKey<FormState>();
    final values = <int, String?>{};
    await tester.pumpWidget(
      _app(
        Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => Form(
              key: key,
              child: CustomFieldsSection(
                fields: const [
                  CustomFieldDefinition(
                    id: 1,
                    name: 'Notes',
                    type: 'TEXT_AREA',
                    required: true,
                    editable: true,
                    description: 'Describe the activity',
                    minLength: 3,
                    maxLength: 7,
                  ),
                  CustomFieldDefinition(
                    id: 2,
                    name: 'Category',
                    type: 'ENUMERATION',
                    required: false,
                    editable: true,
                    description: 'Choose a category',
                    defaultValue: '3',
                    options: [
                      CustomFieldOption('3', 'First'),
                      CustomFieldOption('4', 'Second'),
                    ],
                  ),
                  CustomFieldDefinition(
                    id: 3,
                    name: 'Locked',
                    type: 'STRING',
                    required: false,
                    editable: false,
                    defaultValue: 'Original',
                  ),
                ],
                values: values,
                onChanged: (id, value) => setState(() => values[id] = value),
              ),
            ),
          ),
        ),
      ),
    );
    expect(find.byType(AppTextFormField), findsNWidgets(2));
    expect(find.byType(AppPickerFormField<String>), findsOneWidget);
    expect(find.byTooltip('Describe the activity'), findsOneWidget);
    expect(find.byTooltip('Choose a category'), findsOneWidget);
    expect(
      tester
          .widget<AppTextFormField>(find.byType(AppTextFormField).first)
          .maxLength,
      7,
    );
    expect(
      tester
          .widget<AppTextFormField>(find.byType(AppTextFormField).last)
          .enabled,
      isFalse,
    );
    expect(key.currentState!.validate(), false);
    await tester.enterText(find.byType(TextFormField).first, 'Ex');
    expect(key.currentState!.validate(), false);
    await tester.pump();
    expect(find.text('Notes must be at least 3 characters.'), findsOneWidget);
    await tester.enterText(find.byType(TextFormField).first, 'Example extra');
    await tester.pump();
    expect(values[1], 'Example');
    expect(find.text('7/7'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.pumpAndSettle();
    expect(find.byType(AppDialog), findsOneWidget);
    await tester.tap(find.text('Second'));
    await tester.pumpAndSettle();
    expect(values[2], '4');
    await tester.tap(find.byTooltip('Clear'));
    await tester.pumpAndSettle();
    expect(values[2], isNull);
    expect(key.currentState!.validate(), true);
    await tester.pump();
    expect(find.text('Notes must be at least 3 characters.'), findsNothing);
    key.currentState!.save();
    expect(values, {1: 'Example', 2: null});
  });

  testWidgets('custom field length errors are localized', (tester) async {
    final key = GlobalKey<FormState>();
    await tester.pumpWidget(
      _app(
        Scaffold(
          body: Form(
            key: key,
            child: CustomFieldsSection(
              fields: const [
                CustomFieldDefinition(
                  id: 1,
                  name: 'Catatan',
                  type: 'STRING',
                  required: true,
                  editable: true,
                  minLength: 3,
                ),
                CustomFieldDefinition(
                  id: 2,
                  name: 'Kode',
                  type: 'STRING',
                  required: false,
                  editable: true,
                  maxLength: 3,
                ),
              ],
              values: const {1: 'AB', 2: 'ABCD'},
              onChanged: (_, _) {},
            ),
          ),
        ),
        locale: const Locale('id'),
      ),
    );
    expect(key.currentState!.validate(), false);
    await tester.pump();
    expect(find.text('Catatan minimal 3 karakter.'), findsOneWidget);
    expect(find.text('Kode maksimal 3 karakter.'), findsOneWidget);
  });

  testWidgets('noneditable choice fields are locked on a new form', (
    tester,
  ) async {
    final values = <int, String?>{1: '2'};
    await tester.pumpWidget(
      _app(
        Scaffold(
          body: CustomFieldsSection(
            fields: const [
              CustomFieldDefinition(
                id: 1,
                name: 'Category',
                type: 'ENUMERATION',
                required: true,
                editable: false,
                description: 'Set by the company',
                options: [CustomFieldOption('2', 'Default category')],
              ),
            ],
            values: values,
            onChanged: (id, value) => values[id] = value,
          ),
        ),
      ),
    );
    final picker = find.byType(AppPickerFormField<String>);
    expect(tester.widget<AppPickerFormField<String>>(picker).enabled, isFalse);
    expect(find.byTooltip('Set by the company'), findsOneWidget);
    expect(find.text('Default category'), findsOneWidget);
    await tester.tap(find.byIcon(Icons.chevron_right));
    await tester.pumpAndSettle();
    expect(find.byType(AppDialog), findsNothing);
    expect(values[1], '2');
  });

  testWidgets('read-only custom values use the shared detail style', (
    tester,
  ) async {
    await tester.pumpWidget(
      _app(
        Scaffold(
          body: CustomFieldsSection.readOnly(
            fields: const [
              CustomFieldDefinition(
                id: 1,
                name: 'Confirmation',
                type: 'BOOL',
                required: false,
                editable: true,
              ),
            ],
            values: const {1: '0', 2: 'Saved value'},
            savedLabels: const {2: 'Archived field'},
          ),
        ),
      ),
    );
    expect(find.byType(AppDetailValue), findsNWidgets(2));
    expect(find.text('No'), findsOneWidget);
    expect(find.text('Archived field'), findsOneWidget);
    expect(find.text('Saved value'), findsOneWidget);
  });
}
