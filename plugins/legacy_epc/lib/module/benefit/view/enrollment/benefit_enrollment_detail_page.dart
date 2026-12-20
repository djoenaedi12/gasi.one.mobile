import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:epeoplecare/config.dart';
import 'package:epeoplecare/module/benefit/model/benefit_enrollment.dart';
import 'package:epeoplecare/module/benefit/model/benefit_enrollment_detail.dart';
import 'package:epeoplecare/module/benefit/repository/benefit_enrollment_repository.dart';
import 'package:epeoplecare/module/benefit/view/enrollment/benefit_enrollment_history_page.dart';
import 'package:epeoplecare/provider/number_provider.dart';
import 'package:epeoplecare/repository/repository.dart';
import 'package:epeoplecare/view/shared/input_form.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';

class BenefitEnrollmentDetailPage extends StatefulWidget {
  final BenefitEnrollment enrollment;

  const BenefitEnrollmentDetailPage({super.key, required this.enrollment});

  @override
  State<StatefulWidget> createState() => _BenefitEnrollmentDetailPageState();
}

class _BenefitEnrollmentDetailPageState extends State<BenefitEnrollmentDetailPage> {
  final BenefitEnrollmentRepository _benefitEnrollmentRepository = Repository().getBenefitEnrollmentRepository();
  final TextEditingController _employeeController = TextEditingController();
  final TextEditingController _periodController = TextEditingController();

  BenefitEnrollment? _enrollment;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadEnrollment();
  }

  @override
  void dispose() {
    _employeeController.dispose();
    _periodController.dispose();
    super.dispose();
  }

  Future<void> _loadEnrollment() async {
    try {
      BenefitEnrollment? enrollment = widget.enrollment;
      if (widget.enrollment.id != null) {
        enrollment = await _benefitEnrollmentRepository.findById(
          id: widget.enrollment.id,
        );
      }
      if (mounted) {
        setState(() {
          _enrollment = enrollment;
          _employeeController.text = enrollment?.employee == null
              ? ""
              : "${enrollment!.employee!.code} ${enrollment.employee!.name}";
          _periodController.text = enrollment?.period?.name ?? "";
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _coverageUnit(BenefitEnrollmentDetail detail) {
    return detail.coverageUnit == null
        ? ""
        : detail.coverageUnit.toString().tr();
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
      body: _isLoading ? _buildLoading() : _buildData(),
      bottomNavigationBar: _isLoading || _enrollment == null
        ? null
        : SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(10.0),
            child: Row(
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
                  NumberProvider.decimalFormatDouble(
                    _enrollment!.totalCredit,
                  ),
                  style: const TextStyle(fontWeight: FontWeight.w500),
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

  Widget _buildData() {
    if (_enrollment == null) {
      return Center(child: Text("No Data Found".tr()));
    }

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
        if (_enrollment!.details.isEmpty)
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
            itemCount: _enrollment!.details.length,
            itemBuilder: (context, index) {
              return _buildDetailCard(_enrollment!.details[index]);
            },
          ),
        Text(
          "Total Flex Credit is an estimate. Your Flex Credit will be available from 01-01-2027 based on the last choices you confirm. If your choices are not confirmed, the system uses the default options.".tr(),
          style: const TextStyle(fontSize: 12.0, color: Colors.grey),
        ),
        if (_enrollment!.histories.isNotEmpty)
          InkWell(
            onTap: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => BenefitEnrollmentHistoryPage(
                    histories: _enrollment!.histories,
                  ),
                ),
              );
            },
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 15.0),
                  child: Row(
                    children: [
                      Expanded(child: Text("Change History".tr())),
                      Text(
                        "${_enrollment!.histories.length}",
                        style: const TextStyle(color: Colors.grey),
                      ),
                      const SizedBox(width: 10.0),
                      const Icon(
                        Icons.chevron_right,
                        size: 18.0,
                        color: Colors.grey,
                      ),
                    ],
                  ),
                ),
                Divider(height: 1.0, color: Colors.grey.shade300),
              ],
            ),
          ),
        const SizedBox(height: 20.0),
      ],
    );
  }

  Widget _buildPeriodInformation() {
    return Column(
      children: [
        InputForm().renderDetailField(
          title: "Enrollment No".tr(),
          content: _enrollment!.enrollmentNo ?? "-",
          padding: EdgeInsets.zero,
        ),
        InputForm().renderDetailField(
          title: "Status".tr(),
          content: _enrollment!.enrollmentStatus == null
              ? "-"
              : _enrollment!.enrollmentStatus.toString().tr(),
          padding: EdgeInsets.zero,
        ),
        InputForm().renderCustomField(
          controller: _employeeController,
          fieldName: "Employee".tr(),
          showArrow: false,
        ),
        InputForm().renderCustomField(
          controller: _periodController,
          fieldName: "Period".tr(),
          showArrow: false,
        ),
      ],
    );
  }

  Widget _buildDetailCard(BenefitEnrollmentDetail detail) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10.0),
      padding: const EdgeInsets.all(15.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.all(Radius.circular(5.0)),
        border: Border.all(color: Colors.grey.shade300),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(detail.option?.plan?.name ?? "-"),
          const SizedBox(height: 10.0),
          Text(
            detail.option?.name ?? "-",
            style: const TextStyle(fontWeight: FontWeight.w500),
          ),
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
              Text(
                detail.coverage == null
                    ? "-"
                    : "${NumberProvider.decimalFormatDouble(detail.coverage)} ${_coverageUnit(detail)}".trim(),
              ),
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
                "${detail.currencyCode ?? ""} ${NumberProvider.decimalFormatDouble(detail.credit)}"
                    .trim(),
                style: const TextStyle(fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
