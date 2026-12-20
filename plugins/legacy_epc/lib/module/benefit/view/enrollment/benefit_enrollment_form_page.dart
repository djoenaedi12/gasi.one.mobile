import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:epeoplecare/config.dart';
import 'package:epeoplecare/model/dropdown.dart';
import 'package:epeoplecare/model/employee/employee.dart';
import 'package:epeoplecare/module/benefit/model/benefit_enrollment.dart';
import 'package:epeoplecare/module/benefit/model/benefit_enrollment_detail.dart';
import 'package:epeoplecare/module/benefit/model/benefit_enrollment_plan_options.dart';
import 'package:epeoplecare/module/benefit/model/benefit_enrollment_source.dart';
import 'package:epeoplecare/module/benefit/model/benefit_enrollment_status.dart';
import 'package:epeoplecare/module/benefit/model/benefit_entitlement_rule.dart';
import 'package:epeoplecare/module/benefit/model/benefit_period.dart';
import 'package:epeoplecare/module/benefit/model/benefit_plan.dart';
import 'package:epeoplecare/module/benefit/model/benefit_plan_option.dart';
import 'package:epeoplecare/module/benefit/repository/benefit_enrollment_repository.dart';
import 'package:epeoplecare/module/benefit/repository/benefit_period_repository.dart';
import 'package:epeoplecare/module/benefit/view/enrollment/benefit_enrollment_option_page.dart';
import 'package:epeoplecare/provider/date_provider.dart';
import 'package:epeoplecare/provider/number_provider.dart';
import 'package:epeoplecare/repository/repository.dart';
import 'package:epeoplecare/view/shared/employee_picker.dart';
import 'package:epeoplecare/view/shared/input_form.dart';
import 'package:epeoplecare/view/shared/message.dart';
import 'package:epeoplecare/view/shared/model_picker.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';

class BenefitEnrollmentFormPage extends StatefulWidget {
  final BenefitPeriod? period;
  final BenefitEnrollment? enrollment;

  const BenefitEnrollmentFormPage({super.key, this.period, this.enrollment});

  @override
  State<StatefulWidget> createState() => _BenefitEnrollmentFormPageState();
}

class _BenefitEnrollmentFormPageState extends State<BenefitEnrollmentFormPage> {
  final BenefitEnrollmentRepository _benefitEnrollmentRepository = Repository().getBenefitEnrollmentRepository();
  final BenefitPeriodRepository _benefitPeriodRepository = Repository().getBenefitPeriodRepository();
  final TextEditingController _employeeController = TextEditingController();
  final TextEditingController _periodController = TextEditingController();
  final TextEditingController _remarkController = TextEditingController();
  final Map<int, BenefitEnrollmentOptionChoice> _selectedOptions = {};

  BenefitEnrollment? _enrollment;
  Employee? _employee;
  BenefitPeriod? _period;
  List<BenefitEnrollmentPlanOptions> _plans = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initData();
  }

  @override
  void dispose() {
    _employeeController.dispose();
    _periodController.dispose();
    _remarkController.dispose();
    super.dispose();
  }

  Future<void> _initData() async {
    try {
      _enrollment = widget.enrollment;
      if (_enrollment?.id != null) {
        _enrollment = await _benefitEnrollmentRepository.findById(id: _enrollment!.id);
      }

      _period = widget.period ?? _enrollment?.period;
      _employee = _enrollment?.employee ?? Config.user?.employee;
      _employeeController.text = _employee == null ? "" : "${_employee!.code} ${_employee!.name}";
      _periodController.text = _period?.name ?? "";
      _remarkController.text = _enrollment?.remark ?? "";
      if (_period?.id == null || _employee?.id == null) {
        if (mounted) setState(() => _isLoading = false);
        return;
      }

      await _loadEnrollmentOptions(setEnrollmentOptions: true);
    } catch (error) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
        _showError(error.toString());
      }
    }
  }

  Future<void> _loadEnrollmentOptions({bool setEnrollmentOptions = false}) async {
    if (_period?.id == null || _employee?.id == null) return;

    if (mounted) setState(() => _isLoading = true);
    try {
      List<BenefitEnrollmentPlanOptions> plans = await _benefitEnrollmentRepository.getEnrollmentOptions(_period!.id!,_employee!.id!);
      if (!mounted) return;

      setState(() {
        _plans = plans;
        _setDefaultOptions();
        if (setEnrollmentOptions) _setEnrollmentOptions();
        _isLoading = false;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _plans = [];
        _selectedOptions.clear();
        _isLoading = false;
      });
      _showError(error.toString());
    }
  }

  void _setDefaultOptions() {
    _selectedOptions.clear();
    for (BenefitEnrollmentPlanOptions plan in _plans) {
      BenefitEnrollmentOptionChoice? selected;
      for (BenefitEnrollmentOptionChoice option in plan.options) {
        if (option.optionId == plan.selectedOptionId) {
          selected = option;
          break;
        }
      }
      if (selected == null && plan.options.length == 1) {
        selected = plan.options.first;
      }
      if (selected != null && plan.planId != null) {
        _selectedOptions[plan.planId!] = selected;
      }
    }
  }

  void _setEnrollmentOptions() {
    if (_enrollment == null) return;

    for (BenefitEnrollmentDetail detail in _enrollment!.details) {
      int? planId = detail.option?.plan?.id;
      int? optionId = detail.option?.id;
      if (planId == null || optionId == null) continue;

      BenefitEnrollmentPlanOptions? plan;
      for (BenefitEnrollmentPlanOptions item in _plans) {
        if (item.planId == planId) {
          plan = item;
          break;
        }
      }
      if (plan == null) continue;

      for (BenefitEnrollmentOptionChoice option in plan.options) {
        if (option.optionId == optionId) {
          _selectedOptions[planId] = option;
          break;
        }
      }
    }
  }

  double get _totalCredit {
    double result = 0;
    for (BenefitEnrollmentOptionChoice option in _selectedOptions.values) {
      result += option.credit ?? 0;
    }
    return result;
  }

  Future<void> _selectOption(BenefitEnrollmentPlanOptions plan) async {
    if (plan.planId == null) return;

    BenefitEnrollmentOptionChoice? option = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BenefitEnrollmentOptionPage(
          plan: plan,
          selectedOptionId: _selectedOptions[plan.planId!]?.optionId,
        ),
      ),
    );

    if (option != null && mounted) {
      setState(() {
        _selectedOptions[plan.planId!] = option;
      });
    }
  }

  void _resetToDefault() {
    setState(() {
      _setDefaultOptions();
    });
  }

  Future<void> _showEnrollmentProcess() async {
    if (_period == null || _employee == null) return;
    if (_plans.isEmpty) {
      _showError("No Data Found".tr());
      return;
    }
    if (_selectedOptions.length != _plans.length) {
      _showError("Select an option for every benefit plan".tr());
      return;
    }

    final form = GlobalKey<FormState>();
    BenefitEnrollmentStatus status = BenefitEnrollmentStatus.CONFIRMED;
    List<Dropdown> statuses = [
      Dropdown(
        value: BenefitEnrollmentStatus.DRAFT,
        label: BenefitEnrollmentStatus.DRAFT.toString().tr(),
      ),
      Dropdown(
        value: BenefitEnrollmentStatus.CONFIRMED,
        label: BenefitEnrollmentStatus.CONFIRMED.toString().tr(),
      ),
      Dropdown(
        value: BenefitEnrollmentStatus.CANCELLED,
        label: BenefitEnrollmentStatus.CANCELLED.toString().tr(),
      ),
    ];

    BenefitEnrollmentStatus? result = await showModalBottomSheet<BenefitEnrollmentStatus>(
      isScrollControlled: true,
      context: context,
      builder: (BuildContext bottomSheetContext) {
        return StatefulBuilder(
          builder: (context, setModalState) {
            return Padding(
              padding: MediaQuery.of(context).viewInsets,
              child: Form(
                key: form,
                child: Wrap(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(10.0),
                      color: Colors.grey[200],
                      height: 45.0,
                      width: MediaQuery.of(context).size.width,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Text(
                            "Process".tr(),
                            style: const TextStyle(
                              fontSize: 16.0,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                          GestureDetector(
                            onTap: () => Navigator.pop(bottomSheetContext),
                            child: Text(
                              "Close".tr(),
                              style: TextStyle(color: Config.DEFAULT_COLOR),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0),
                      child: InputForm().renderDropdownField(
                        fieldName: "Status".tr(),
                        listItem: statuses,
                        value: status,
                        onChanged: (value) {
                          setModalState(() {
                            status = value as BenefitEnrollmentStatus;
                          });
                        },
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 10.0),
                      child: InputForm().renderTextField(
                        controller: _remarkController,
                        fieldName: "Remark".tr(),
                        maxLength: 255,
                        maxLines: 3,
                        textInputType: TextInputType.multiline,
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10.0,
                        vertical: 10.0,
                      ),
                      child: InputForm().renderButton(
                        text: "Process".tr(),
                        onPressed: () {
                          if (form.currentState!.validate()) {
                            Navigator.pop(bottomSheetContext, status);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );

    if (result == null || !mounted) return;

    await _submit(result);
  }

  Future<void> _submit(BenefitEnrollmentStatus status) async {
    if (_period == null || _employee == null) return;
    if (_plans.isEmpty) {
      _showError("No Data Found".tr());
      return;
    }
    if (_selectedOptions.length != _plans.length) {
      _showError("Select an option for every benefit plan".tr());
      return;
    }

    List<BenefitEnrollmentDetail> details = [];
    for (BenefitEnrollmentPlanOptions plan in _plans) {
      BenefitEnrollmentOptionChoice? choice = _selectedOptions[plan.planId];
      if (choice == null) continue;

      BenefitPlan benefitPlan = BenefitPlan(
        plan.planId,
        null,
        null,
        null,
        null,
        null,
        null,
        null,
        plan.code,
        plan.name,
        plan.description,
        plan.sequence,
        choice.coverageUnit,
      );
      BenefitPlanOption option = BenefitPlanOption(
        choice.optionId,
        null,
        null,
        null,
        null,
        null,
        null,
        null,
        benefitPlan,
        choice.code,
        choice.name,
        choice.description,
        choice.sequence,
        choice.defaultOption,
        plan.referenceOption?.optionId == choice.optionId,
      );

      details.add(
        BenefitEnrollmentDetail(
          null,
          null,
          null,
          null,
          null,
          null,
          null,
          null,
          option,
          BenefitEntitlementRule(choice.ruleId),
          plan.referenceOption?.ruleId == null
              ? null
              : BenefitEntitlementRule(plan.referenceOption!.ruleId),
          choice.credit,
          choice.coverage,
          choice.coverageUnit,
          choice.currencyCode,
        ),
      );
    }

    BenefitEnrollment enrollment =
        _enrollment ??
        BenefitEnrollment(
          null,
          null,
          null,
          null,
          null,
          null,
          null,
          null,
          _period,
          _employee,
          null,
          BenefitEnrollmentSource.EMPLOYEE,
          null,
          status,
          details,
          [],
          _remarkController.text,
          _totalCredit,
          true,
          false,
        );

    enrollment.period = _period;
    enrollment.employee = _employee;
    enrollment.source = BenefitEnrollmentSource.EMPLOYEE;
    enrollment.enrollmentStatus = status;
    enrollment.details = details;
    enrollment.remark = _remarkController.text;
    enrollment.totalCredit = _totalCredit;

    EasyLoading.show(status: "Please Wait".tr());
    try {
      if (enrollment.id == null) {
        await _benefitEnrollmentRepository.save(entity: enrollment);
      } else {
        await _benefitEnrollmentRepository.update(
          id: enrollment.id!,
          entity: enrollment,
        );
      }
      EasyLoading.dismiss();

      if (!mounted) return;
      await Navigator.push(
        context,
        MaterialPageRoute(
          builder:
              (context) => MessagePage(
                icon: const Icon(
                  Icons.check_circle,
                  size: 100,
                  color: Colors.green,
                ),
                title: "Success".tr(),
                subTitle: "Data has been saved".tr(),
              ),
        ),
      );
      if (mounted) Navigator.pop(context, true);
    } catch (error) {
      EasyLoading.dismiss();
      if (mounted) _showError(error.toString());
    }
  }

  void _showError(String message) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => MessagePage(
              icon: const Icon(Icons.error, size: 100, color: Colors.red),
              title: "Error".tr(),
              subTitle: message,
            ),
      ),
    );
  }

  String _date(String value) {
    if (value.isEmpty) return "-";
    return DateProvider.convertDateStrFormat(
      value,
      "yyyy-MM-dd",
      "dd MMMM yyyy",
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Config.DEFAULT_COLOR,
        iconTheme: IconThemeData(color: Config.DEFAULT_ACCENT_COLOR),
        title: Text(
          "Enrollment".tr(),
          style: TextStyle(color: Config.DEFAULT_ACCENT_COLOR),
        ),
      ),
      body: _isLoading ? _buildLoading() : _buildForm(),
      bottomNavigationBar: _isLoading
        ? null
        : SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(10.0),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text("Total Flex Credit".tr()),
                        const SizedBox(width: 5.0),
                        Tooltip(
                          message: "Total Flex Credit tooltip".tr(),
                          triggerMode: TooltipTriggerMode.tap,
                          child: const Icon(
                            Icons.help_outline,
                            size: 16.0,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                    
                    Text(
                      NumberProvider.decimalFormatDouble(_totalCredit),
                      style: TextStyle(
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 10.0),
                InputForm().renderButton(
                  text: "Proceed".tr(),
                  onPressed: _showEnrollmentProcess,
                ),
              ],
            ),
          ),
        ),
    );
  }

  Widget _buildLoading() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Platform.isAndroid
              ? CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Config.DEFAULT_COLOR),
              )
              : const CupertinoActivityIndicator(),
          const SizedBox(height: 15.0),
          Text("Please Wait".tr(), style: const TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }

  Widget _buildForm() {
    return ListView(
      padding: const EdgeInsets.all(10.0),
      children: [
        _buildPeriodInformation(),
        const SizedBox(height: 15.0),
        Text(
          "Benefit Plan".tr(),
          style: const TextStyle(fontSize: 16.0),
        ),
        Text(
          "Select an option for each plan. Your Total Flex Credit follows your choices.".tr(),
          style: const TextStyle(fontSize: 12.0, color: Colors.grey),
        ),
        const SizedBox(height: 5.0),
        if (_plans.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 25.0),
            child: Center(
              child: Text(
                "No Data Found".tr(),
                style: const TextStyle(color: Colors.grey),
              ),
            ),
          )
        else
          ListView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: _plans.length,
            itemBuilder: (context, index) {
              return _buildPlan(_plans[index]);
            },
          ),
        Text(
          "Total Flex Credit is an estimate. Your Flex Credit will be available from 01-01-2027 based on the last choices you confirm. If your choices are not confirmed, the system uses the default options.".tr(),
          style: const TextStyle(fontSize: 12.0, color: Colors.grey),
        ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton(
            onPressed: _resetToDefault,
            style: TextButton.styleFrom(
              padding: EdgeInsets.zero,
            ),
            child: Text(
              "Reset to default options".tr(),
              style: TextStyle(color: Config.DEFAULT_COLOR),
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildPeriodInformation() {
    return Column(
      children: [
        InputForm().renderDetailField(
          title: "Enrollment No".tr(),
          content: _enrollment?.enrollmentNo ?? "-",
          padding: EdgeInsets.zero,
        ),
        InputForm().renderDetailField(
          title: "Status".tr(),
          content: _enrollment?.enrollmentStatus == null
              ? "-"
              : _enrollment!.enrollmentStatus.toString().tr(),
          padding: EdgeInsets.zero,
        ),
        InputForm().renderCustomField(
          controller: _employeeController,
          fieldName: "Employee".tr(),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => EmployeePicker(employee: _employee),
              ),
            ).then((value) async {
              if(value == null) return;

              setState(() {
                _employee = value;
                _employeeController.text = "${_employee!.code} ${_employee!.name}";
              });
              await _loadEnrollmentOptions();
            });
          },
        ),
        InputForm().renderCustomField(
          controller: _periodController,
          fieldName: "Period".tr(),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => ModelPicker(
                  data: _period,
                  repository: _benefitPeriodRepository,
                  title: "Period".tr(),
                  paramaters: const {"availableForEnrollment": true},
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
            ).then((value) async {
              if(value == null) return;

              setState(() {
                _period = value;
                _periodController.text = _period!.name;
              });
              await _loadEnrollmentOptions();
            });
          },
        ),
      ],
    );
  }

  Widget _buildPlan(BenefitEnrollmentPlanOptions plan) {
    BenefitEnrollmentOptionChoice? selected = _selectedOptions[plan.planId];
    return Container(
      margin: const EdgeInsets.only(bottom: 10.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.all(Radius.circular(5.0)),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: InkWell(
        onTap: () => _selectOption(plan),
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(plan.name),
              const SizedBox(height: 10.0),
              Row(
                children: [
                  Expanded(
                    child: Text(
                      selected?.name ?? "Select Option".tr(),
                      style: TextStyle(
                        color: selected == null ? Colors.grey : Colors.black,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  const Icon(Icons.arrow_right, color: Colors.grey),
                ],
              ),
              if (selected != null) ...[
                const SizedBox(height: 5.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(
                          "Max. Coverage".tr(),
                          style: const TextStyle(color: Colors.grey),
                        ),
                        const SizedBox(width: 5.0),
                        Tooltip(
                          message: "Max. Coverage tooltip".tr(),
                          triggerMode: TooltipTriggerMode.tap,
                          child: const Icon(
                            Icons.help_outline,
                            size: 16.0,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                    Text("${NumberProvider.decimalFormatDouble(selected.coverage)} ${selected.coverageUnit.toString().tr()}"),
                  ],
                ),
                const SizedBox(height: 5.0),
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Row(
                      children: [
                        Text(
                          "Flex Credit".tr(),
                          style: const TextStyle(color: Colors.grey),
                        ),
                        const SizedBox(width: 5.0),
                        Tooltip(
                          message: "Flex Credit tooltip".tr(),
                          triggerMode: TooltipTriggerMode.tap,
                          child: const Icon(
                            Icons.help_outline,
                            size: 16.0,
                            color: Colors.grey,
                          ),
                        ),
                      ],
                    ),
                    Text(
                      "${selected.currencyCode ?? ""} ${NumberProvider.decimalFormatDouble(selected.credit)}".trim(),
                      style: TextStyle(fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
