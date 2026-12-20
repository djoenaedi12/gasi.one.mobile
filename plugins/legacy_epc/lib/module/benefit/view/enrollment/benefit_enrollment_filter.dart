import 'package:easy_localization/easy_localization.dart';
import 'package:epeoplecare/config.dart';
import 'package:epeoplecare/model/dropdown.dart';
import 'package:epeoplecare/model/employee/employee.dart';
import 'package:epeoplecare/module/benefit/model/benefit_enrollment_status.dart';
import 'package:epeoplecare/module/benefit/model/benefit_period.dart';
import 'package:epeoplecare/module/benefit/repository/benefit_period_repository.dart';
import 'package:epeoplecare/provider/date_provider.dart';
import 'package:epeoplecare/repository/repository.dart';
import 'package:epeoplecare/view/shared/employee_picker.dart';
import 'package:epeoplecare/view/shared/input_form.dart';
import 'package:epeoplecare/view/shared/model_picker.dart';
import 'package:flutter/material.dart';

class BenefitEnrollmentFilter extends StatefulWidget {
  final BenefitEnrollmentStatus? status;
  final BenefitPeriod? period;
  final Employee? employee;

  const BenefitEnrollmentFilter({
    super.key,
    this.status,
    this.period,
    this.employee,
  });

  @override
  State<BenefitEnrollmentFilter> createState() => _BenefitEnrollmentFilterState();
}

class _BenefitEnrollmentFilterState extends State<BenefitEnrollmentFilter> {
  final BenefitPeriodRepository _benefitPeriodRepository = Repository().getBenefitPeriodRepository();
  final TextEditingController _periodController = TextEditingController();
  final TextEditingController _employeeController = TextEditingController();

  BenefitEnrollmentStatus? _status;
  BenefitPeriod? _period;
  Employee? _employee;

  @override
  void initState() {
    super.initState();
    _status = widget.status;
    _period = widget.period;
    _employee = widget.employee;
    _periodController.text = _period?.name ?? "";
    _employeeController.text = _employee == null ? "" : "${_employee!.code} ${_employee!.name}";
  }

  @override
  void dispose() {
    _periodController.dispose();
    _employeeController.dispose();
    super.dispose();
  }

  void _reset() {
    setState(() {
      _status = null;
      _period = null;
      _employee = null;
      _periodController.clear();
      _employeeController.clear();
    });
  }

  String _date(String value) {
    if (value.isEmpty) return "-";
    return DateProvider.convertDateStrFormat(
      value,
      "yyyy-MM-dd",
      "dd MMMM yyyy",
    );
  }

  Future<void> _selectPeriod() async {
    BenefitPeriod? period = await Navigator.push<BenefitPeriod>(
      context,
      MaterialPageRoute(
        builder: (context) => ModelPicker(
          data: _period,
          repository: _benefitPeriodRepository,
          title: "Period".tr(),
          itemBuilder: (selected, data) {
            BenefitPeriod period = data;
            bool isSelected = selected?.id == period.id;

            return Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        period.name,
                        style: const TextStyle(
                          fontSize: 16.0,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 3.0),
                      Text(
                        "${"Benefit Period".tr()}: ${_date(period.startDate)} - ${_date(period.endDate)}",
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12.0,
                        ),
                      ),
                      const SizedBox(height: 2.0),
                      Text(
                        "${"Enrollment Window".tr()}: ${_date(period.enrollmentStartDate)} - ${_date(period.enrollmentEndDate)}",
                        style: const TextStyle(
                          color: Colors.grey,
                          fontSize: 12.0,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(
                  Icons.check,
                  color: isSelected ? Config.DEFAULT_COLOR : Colors.transparent,
                ),
              ],
            );
          },
        ),
      ),
    );
    if (!mounted || period == null) return;

    setState(() {
      _period = period;
      _periodController.text = period.name;
    });
  }

  Future<void> _selectEmployee() async {
    Employee? employee = await Navigator.push<Employee>(
      context,
      MaterialPageRoute(
        builder: (context) => EmployeePicker(employee: _employee),
      ),
    );
    if (!mounted || employee == null) return;

    setState(() {
      _employee = employee;
      _employeeController.text = "${employee.code} ${employee.name}";
    });
  }

  @override
  Widget build(BuildContext context) {
    List<Dropdown> statuses = [
      Dropdown(value: "ALL", label: "All".tr()),
      for (BenefitEnrollmentStatus status in BenefitEnrollmentStatus.values)
        Dropdown(value: status, label: status.toString().tr()),
    ];

    return Padding(
      padding: MediaQuery.of(context).viewInsets,
      child: Container(
        padding: const EdgeInsets.all(10.0),
        color: Colors.white,
        child: Wrap(
          children: [
            _buildHeader(),
            const SizedBox(height: 25.0),
            InputForm().renderDropdownField(
              fieldName: "Status".tr(),
              listItem: statuses,
              value: _status ?? "ALL",
              onChanged: (value) {
                setState(() {
                  _status = value == "ALL" ? null : value as BenefitEnrollmentStatus;
                });
              },
            ),
            InputForm().renderCustomField(
              controller: _periodController,
              fieldName: "Period".tr(),
              onTap: _selectPeriod,
            ),
            InputForm().renderCustomField(
              controller: _employeeController,
              fieldName: "Employee".tr(),
              onTap: _selectEmployee,
            ),
            _buildButtonApply(),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Row(
          children: [
            GestureDetector(
              onTap: () => Navigator.pop(context),
              child: const Icon(Icons.close, size: 20.0),
            ),
            const SizedBox(width: 5.0),
            Text(
              "Filter".tr(),
              style: const TextStyle(
                fontSize: 14.0,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
        GestureDetector(
          onTap: _reset,
          child: Text("Reset".tr(), style: const TextStyle(color: Colors.blue)),
        ),
      ],
    );
  }

  Widget _buildButtonApply() {
    return Container(
      margin: const EdgeInsets.only(top: 15.0),
      width: MediaQuery.of(context).size.width,
      height: 40.0,
      child: ElevatedButton(
        onPressed: () {
          Navigator.pop(context, {
            "status": _status,
            "period": _period,
            "employee": _employee,
          });
        },
        child: Text(
          "Apply".tr(),
          style: TextStyle(color: Config.DEFAULT_ACCENT_COLOR),
        ),
      ),
    );
  }
}
