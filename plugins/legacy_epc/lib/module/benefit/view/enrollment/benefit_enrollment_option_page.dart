import 'package:easy_localization/easy_localization.dart';
import 'package:epeoplecare/config.dart';
import 'package:epeoplecare/module/benefit/model/benefit_enrollment_plan_options.dart';
import 'package:epeoplecare/provider/enum_provider.dart';
import 'package:epeoplecare/provider/number_provider.dart';
import 'package:flutter/material.dart';

class BenefitEnrollmentOptionPage extends StatefulWidget {
  final BenefitEnrollmentPlanOptions plan;
  final int? selectedOptionId;

  const BenefitEnrollmentOptionPage({
    super.key,
    required this.plan,
    this.selectedOptionId,
  });

  @override
  State<StatefulWidget> createState() => _BenefitEnrollmentOptionPageState();
}

class _BenefitEnrollmentOptionPageState extends State<BenefitEnrollmentOptionPage> {
  int? _selectedOptionId;

  @override
  void initState() {
    super.initState();
    _selectedOptionId = widget.selectedOptionId;
  }

  String _coverageUnit(BenefitEnrollmentOptionChoice option) {
    String value = EnumProvider.convertToString(option.coverageUnit) ?? "";
    return value.isEmpty ? "" : "BenefitPlanCoverageUnit.$value".tr();
  }

  String _coverageValue(BenefitEnrollmentOptionChoice option) {
    if (option.coverage == null) return "-";

    String unit = _coverageUnit(option);
    return "${NumberProvider.decimalFormatDouble(option.coverage)}${unit.isEmpty ? "" : " $unit"}";
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Config.DEFAULT_COLOR,
        iconTheme: IconThemeData(color: Config.DEFAULT_ACCENT_COLOR),
        title: Text(
          widget.plan.name,
          style: TextStyle(color: Config.DEFAULT_ACCENT_COLOR),
        ),
      ),
      body:
          widget.plan.options.isEmpty
              ? Center(
                child: Text(
                  "No Data Found".tr(),
                  style: const TextStyle(
                    color: Colors.grey,
                    fontSize: 16.0,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              )
              : ListView.builder(
                padding: const EdgeInsets.all(10.0),
                itemCount: widget.plan.options.length,
                itemBuilder: (context, index) {
                  BenefitEnrollmentOptionChoice option = widget.plan.options[index];
                  bool selected = option.optionId == _selectedOptionId;
                  return Container(
                    margin: const EdgeInsets.only(bottom: 10.0),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: const BorderRadius.all(
                        Radius.circular(5.0),
                      ),
                      border: Border.all(
                        color: selected ? Config.DEFAULT_COLOR : Colors.grey.shade300,
                        width: 1.0,
                      ),
                    ),
                    child: InkWell(
                      onTap: () {
                        setState(() {
                          _selectedOptionId = option.optionId;
                        });
                        Navigator.pop(context, option);
                      },
                      child: Padding(
                        padding: const EdgeInsets.all(15.0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Expanded(
                                  child: Text(
                                    option.defaultOption ? "${option.name} (${"Default".tr().toLowerCase()})" : option.name,
                                    style: TextStyle(
                                      color: selected ? Config.DEFAULT_COLOR : Colors.black,
                                      fontSize: 16.0,
                                      fontWeight: selected ? FontWeight.bold : FontWeight.normal,
                                    ),
                                  ),
                                ),
                                if (selected)
                                  Icon(
                                    Icons.check,
                                    color: Config.DEFAULT_COLOR,
                                    size: 22.0,
                                  ),
                              ],
                            ),
                            if (option.description != null && option.description!.isNotEmpty) ...[
                              const SizedBox(height: 5.0),
                              Text(
                                option.description!,
                                style: const TextStyle(color: Colors.grey),
                              ),
                            ],
                            const SizedBox(height: 15.0),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Max. Coverage".tr(),
                                  style: const TextStyle(color: Colors.grey),
                                ),
                                Text(_coverageValue(option)),
                              ],
                            ),
                            const SizedBox(height: 7.0),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Text(
                                  "Flex Credit".tr(),
                                  style: const TextStyle(color: Colors.grey),
                                ),
                                Text(
                                  NumberProvider.decimalFormatDouble(
                                    option.credit,
                                  ),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                },
              ),
    );
  }
}
