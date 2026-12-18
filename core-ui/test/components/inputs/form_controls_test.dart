import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:gasione_core_api/gasione_core_api.dart';
import 'package:gasione_core_ui/gasione_core_ui.dart';

void main() {
  testWidgets('text field uses native Form validation error state', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);
    final formKey = GlobalKey<FormState>();

    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(useMaterial3: true),
        home: Scaffold(
          body: Form(
            key: formKey,
            child: AppTextFormField(
              controller: controller,
              label: 'Username',
              helperText: 'Use your work account',
              validator: (value) => value == null || value.isEmpty
                  ? 'Username is required'
                  : null,
            ),
          ),
        ),
      ),
    );

    expect(formKey.currentState!.validate(), isFalse);
    await tester.pumpAndSettle();
    expect(find.text('Username is required'), findsOneWidget);
    expect(find.text('Use your work account'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Use your work account')).dy,
      lessThan(tester.getTopLeft(find.text('Username is required')).dy),
    );
  });

  testWidgets('text field keeps its label above the input by default', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppTextFormField(
            controller: controller,
            label: 'Username',
            hint: 'Enter username',
          ),
        ),
      ),
    );

    final decorator = tester.widget<InputDecorator>(
      find.byType(InputDecorator),
    );
    expect(decorator.decoration.label, isNull);
    expect(find.text('Username'), findsOneWidget);
    expect(find.text('Enter username'), findsOneWidget);
  });

  testWidgets('text field can keep an accessible label visually hidden', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppTextFormField(
            controller: controller,
            label: 'Search requests',
            labelVisible: false,
            hint: 'Search requests',
            prefixIcon: const Icon(Icons.search),
          ),
        ),
      ),
    );

    final decorator = tester.widget<InputDecorator>(
      find.byType(InputDecorator),
    );
    expect(decorator.decoration.label, isNull);
    expect(find.text('Search requests'), findsOneWidget);
    expect(find.byIcon(Icons.search), findsOneWidget);
  });

  testWidgets('input labels expose tap tooltips and helper text', (
    tester,
  ) async {
    final controller = TextEditingController();
    addTearDown(controller.dispose);

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                AppTextFormField(
                  controller: controller,
                  label: 'Name',
                  tooltip: 'Name tooltip',
                  helperText: 'Name helper',
                  helperMaxLines: 2,
                ),
                AppSelectFormField<String>(
                  label: 'Category',
                  value: null,
                  options: const [AppChoiceOption(value: 'one', label: 'One')],
                  onChanged: (_) {},
                  tooltip: 'Category tooltip',
                  helperText: 'Category helper',
                  helperMaxLines: 2,
                ),
                AppDateFormField(
                  label: 'Date',
                  value: null,
                  firstDate: DateTime(2020),
                  lastDate: DateTime(2030),
                  onChanged: (_) {},
                  tooltip: 'Date tooltip',
                  helperText: 'Date helper',
                ),
                AppTimeFormField(
                  label: 'Time',
                  value: null,
                  onChanged: (_) {},
                  tooltip: 'Time tooltip',
                  helperText: 'Time helper',
                ),
                AppPickerFormField<String>(
                  label: 'Picker',
                  value: null,
                  labelOf: (value) => value,
                  onPick: (_) async => null,
                  onChanged: (_) {},
                  tooltip: 'Picker tooltip',
                  helperText: 'Picker helper',
                ),
                const AppValueField(
                  label: 'Value',
                  value: 'Read only',
                  tooltip: 'Value tooltip',
                  helperText: 'Value helper',
                ),
                AppCheckboxFormField(
                  label: 'Agreement',
                  value: false,
                  onChanged: (_) {},
                  tooltip: 'Agreement tooltip',
                  helperText: 'Agreement helper',
                ),
                AppRadioGroup<String>(
                  label: 'Priority',
                  value: null,
                  options: const [AppChoiceOption(value: 'low', label: 'Low')],
                  onChanged: (_) {},
                  tooltip: 'Priority tooltip',
                  helperText: 'Priority helper',
                ),
                AppSwitch(
                  label: 'Notifications',
                  value: false,
                  onChanged: (_) {},
                  tooltip: 'Notifications tooltip',
                  helperText: 'Notifications helper',
                ),
                AppSegmentedControl<String>(
                  label: 'View',
                  value: 'list',
                  options: const {'list': 'List', 'grid': 'Grid'},
                  onChanged: (_) {},
                  tooltip: 'View tooltip',
                  helperText: 'View helper',
                ),
              ],
            ),
          ),
        ),
      ),
    );

    for (final helper in const [
      'Name helper',
      'Category helper',
      'Date helper',
      'Time helper',
      'Picker helper',
      'Value helper',
      'Agreement helper',
      'Priority helper',
      'Notifications helper',
      'View helper',
    ]) {
      expect(find.text(helper), findsOneWidget);
    }

    final tooltipMessages = tester
        .widgetList<Tooltip>(find.byType(Tooltip))
        .map((tooltip) => tooltip.message)
        .toSet();
    expect(
      tooltipMessages,
      containsAll(const {
        'Name tooltip',
        'Category tooltip',
        'Date tooltip',
        'Time tooltip',
        'Picker tooltip',
        'Value tooltip',
        'Agreement tooltip',
        'Priority tooltip',
        'Notifications tooltip',
        'View tooltip',
      }),
    );

    final textDecoration = tester
        .widget<InputDecorator>(
          find.descendant(
            of: find.byType(AppTextFormField),
            matching: find.byType(InputDecorator),
          ),
        )
        .decoration;
    expect(textDecoration.helperMaxLines, 2);

    final selectDecoration = tester
        .widget<InputDecorator>(
          find.descendant(
            of: find.byWidgetPredicate(
              (widget) => widget is AppSelectFormField<String>,
            ),
            matching: find.byType(InputDecorator),
          ),
        )
        .decoration;
    expect(selectDecoration.helperMaxLines, 2);
  });

  testWidgets('checkbox integrates with Form validation', (tester) async {
    final formKey = GlobalKey<FormState>();
    var accepted = false;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => Form(
              key: formKey,
              child: AppCheckboxFormField(
                label: 'Accept terms',
                value: accepted,
                helperText: 'You must accept before continuing',
                requiredIndicator: true,
                onChanged: (value) => setState(() => accepted = value),
                validator: (value) => value == true ? null : 'Required',
              ),
            ),
          ),
        ),
      ),
    );

    expect(formKey.currentState!.validate(), isFalse);
    await tester.pump();
    expect(find.text('Required'), findsOneWidget);
    expect(find.text('You must accept before continuing'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('You must accept before continuing')).dy,
      lessThan(tester.getTopLeft(find.text('Required')).dy),
    );

    await tester.tap(find.byType(Checkbox));
    await tester.pump();

    expect(accepted, isTrue);
    expect(formKey.currentState!.validate(), isTrue);
  });

  testWidgets('radio group reports the selected generic value', (tester) async {
    String? selected;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) => AppRadioGroup<String>(
              label: 'Priority',
              value: selected,
              options: const [
                AppChoiceOption(value: 'low', label: 'Low'),
                AppChoiceOption(value: 'high', label: 'High'),
              ],
              onChanged: (value) => setState(() => selected = value),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('High'));
    await tester.pump();

    expect(selected, 'high');
  });

  testWidgets('select exposes generic options and selection callback', (
    tester,
  ) async {
    String? selected;

    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: AppSelectFormField<String>(
            label: 'Category',
            value: selected,
            options: const [
              AppChoiceOption(value: 'phone', label: 'Phone'),
              AppChoiceOption(value: 'laptop', label: 'Laptop'),
            ],
            onChanged: (value) => selected = value,
          ),
        ),
      ),
    );

    final field = tester.widget<DropdownMenuFormField<String>>(
      find.byWidgetPredicate(
        (widget) => widget is DropdownMenuFormField<String>,
      ),
    );
    expect(field.dropdownMenuEntries, hasLength(2));

    field.onSelected?.call('laptop');
    expect(selected, 'laptop');
  });

  testWidgets(
    'picker opens a new page callback and reports its selected value',
    (tester) async {
      PickerValue? selected;

      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: AppPickerFormField<PickerValue>(
              label: 'Category',
              value: selected,
              labelOf: (value) => value.label,
              onPick: (_) async =>
                  const PickerValue(id: 'office', label: 'Office'),
              onChanged: (value) => selected = value,
            ),
          ),
        ),
      );

      final picker = tester.widget<InkWell>(find.byType(InkWell));
      picker.onTap!();
      await tester.pump();

      expect(selected?.id, 'office');
      expect(selected?.label, 'Office');
    },
  );

  testWidgets(
    'date field confirms allowed dates and keeps the value on cancel',
    (tester) async {
      tester.view.devicePixelRatio = 1;
      tester.view.physicalSize = const Size(360, 640);
      addTearDown(tester.view.resetDevicePixelRatio);
      addTearDown(tester.view.resetPhysicalSize);

      DateTime? selectedDate;
      await tester.pumpWidget(
        MaterialApp(
          theme: AppTheme.light(),
          home: Scaffold(
            body: Column(
              children: [
                AppDateFormField(
                  label: 'Date',
                  value: DateTime(2026, 12, 15),
                  firstDate: DateTime(2026, 12, 14),
                  lastDate: DateTime(2026, 12, 17),
                  selectableDayPredicate: (day) => day.day != 16,
                  onChanged: (date) => selectedDate = date,
                ),
                AppTimeFormField(label: 'Time', value: null, onChanged: (_) {}),
              ],
            ),
          ),
        ),
      );

      await tester.tap(find.byIcon(Icons.calendar_today_outlined));
      await tester.pumpAndSettle();
      expect(find.byType(AppDialog), findsOneWidget);
      expect(find.textContaining('December'), findsOneWidget);

      await tester.tap(find.text('17'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('16'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('13'));
      await tester.pumpAndSettle();
      expect(selectedDate, isNull);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(selectedDate, DateTime(2026, 12, 17));

      await tester.tap(find.byIcon(Icons.calendar_today_outlined));
      await tester.pumpAndSettle();
      await tester.tap(find.text('14'));
      await tester.tap(find.text('Cancel'));
      await tester.pumpAndSettle();
      expect(selectedDate, DateTime(2026, 12, 17));

      await tester.tap(find.byIcon(Icons.schedule_outlined));
      await tester.pumpAndSettle();
      expect(find.byType(TimePickerDialog), findsOneWidget);
    },
  );

  testWidgets('date range requires both dates before applying', (tester) async {
    DateTimeRange? selectedRange;
    await tester.pumpWidget(
      MaterialApp(
        theme: AppTheme.light(),
        home: Scaffold(
          body: Builder(
            builder: (context) => AppButton.primary(
              label: 'Period',
              onPressed: () async {
                selectedRange = await showAppDateRangePicker(
                  context,
                  firstDate: DateTime(2026, 12, 1),
                  lastDate: DateTime(2026, 12, 31),
                );
              },
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Period'));
    await tester.pumpAndSettle();
    final confirmButton = find.widgetWithText(AppButton, 'OK');
    expect(tester.widget<AppButton>(confirmButton).onPressed, isNull);
    await tester.tap(find.text('18'));
    await tester.pumpAndSettle();
    expect(tester.widget<AppButton>(confirmButton).onPressed, isNull);
    await tester.tap(find.text('15'));
    await tester.pumpAndSettle();
    expect(tester.widget<AppButton>(confirmButton).onPressed, isNull);
    await tester.tap(find.text('18'));
    await tester.pumpAndSettle();
    await tester.tap(confirmButton);
    await tester.pumpAndSettle();
    expect(selectedRange?.start, DateTime(2026, 12, 15));
    expect(selectedRange?.end, DateTime(2026, 12, 18));
  });
}
