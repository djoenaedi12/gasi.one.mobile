import 'dart:io';

import 'package:easy_localization/easy_localization.dart';
import 'package:epeoplecare/config.dart';
import 'package:epeoplecare/model/employee/employee.dart';
import 'package:epeoplecare/model/pagination.dart';
import 'package:epeoplecare/module/benefit/model/benefit_enrollment.dart';
import 'package:epeoplecare/module/benefit/model/benefit_enrollment_status.dart';
import 'package:epeoplecare/module/benefit/model/benefit_period.dart';
import 'package:epeoplecare/module/benefit/repository/benefit_enrollment_repository.dart';
import 'package:epeoplecare/module/benefit/repository/benefit_period_repository.dart';
import 'package:epeoplecare/module/benefit/view/enrollment/benefit_enrollment_detail_page.dart';
import 'package:epeoplecare/module/benefit/view/enrollment/benefit_enrollment_filter.dart';
import 'package:epeoplecare/module/benefit/view/enrollment/benefit_enrollment_form_page.dart';
import 'package:epeoplecare/provider/enum_provider.dart';
import 'package:epeoplecare/provider/number_provider.dart';
import 'package:epeoplecare/repository/repository.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_easyloading/flutter_easyloading.dart';
import 'package:pull_to_refresh/pull_to_refresh.dart';

class BenefitEnrollmentPage extends StatefulWidget {
  final String title;
  final IconData? icon;

  const BenefitEnrollmentPage({super.key, this.title = "", this.icon});

  @override
  State<StatefulWidget> createState() => _BenefitEnrollmentPageState();
}

class _BenefitEnrollmentPageState extends State<BenefitEnrollmentPage> {
  final BenefitEnrollmentRepository _benefitEnrollmentRepository = Repository().getBenefitEnrollmentRepository();
  final BenefitPeriodRepository _benefitPeriodRepository = Repository().getBenefitPeriodRepository();
  final RefreshController _refreshController = RefreshController(
    initialRefresh: false,
  );
  final TextEditingController _enrollmentNoController = TextEditingController();

  Pagination<BenefitEnrollment> _enrollments = Pagination();
  String? _enrollmentNo;
  BenefitEnrollmentStatus? _filterStatus;
  BenefitPeriod? _filterPeriod;
  Employee? _filterEmployee;
  int _currentPage = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _initData();
  }

  @override
  void dispose() {
    _enrollmentNoController.dispose();
    _refreshController.dispose();
    super.dispose();
  }

  Map<String, dynamic> _buildParameters() {
    Map<String, dynamic> parameters = {};
    if (_enrollmentNo != null) {
      parameters["enrollmentNo.like"] = _enrollmentNo;
    }
    if (_filterStatus != null) {
      parameters["enrollmentStatus"] = EnumProvider.convertToString(
        _filterStatus,
      );
    }
    if (_filterPeriod?.id != null) {
      parameters["period.id"] = _filterPeriod!.id;
    }
    if (_filterEmployee?.id != null) {
      parameters["employee.id"] = _filterEmployee!.id;
    }
    return parameters;
  }

  Future<void> _initData() async {
    try {
      Pagination<BenefitEnrollment> enrollments =
          await _benefitEnrollmentRepository.listPagination(
            page: _currentPage,
            parameters: _buildParameters(),
          );
      if (mounted) {
        setState(() {
          _enrollments = enrollments;
          _isLoading = false;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _isLoading = false;
        });
      }
    }
  }

  Future<void> _onRefresh() async {
    _currentPage = 0;
    await _initData();
    _refreshController.refreshCompleted();
  }

  Future<void> _onLoading() async {
    _currentPage++;
    try {
      Pagination<BenefitEnrollment> value = await _benefitEnrollmentRepository.listPagination(
        page: _currentPage, 
        parameters: _buildParameters(),
      );
      if (mounted) {
        setState(() {
          for (BenefitEnrollment enrollment in value.content) {
            _enrollments.add(enrollment);
          }
        });
      }
    } finally {
      _refreshController.loadComplete();
    }
  }

  Future<void> _openEnrollment(BenefitEnrollment enrollment) async {
    dynamic result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) =>
                enrollment.editable
                    ? BenefitEnrollmentFormPage(enrollment: enrollment)
                    : BenefitEnrollmentDetailPage(enrollment: enrollment),
      ),
    );
    if (result == true) {
      _currentPage = 0;
      _initData();
    }
  }

  Future<void> _createEnrollment() async {
    EasyLoading.show(status: "Please Wait".tr());
    try {
      Pagination<BenefitPeriod> periods = await _benefitPeriodRepository.listPaginationReference(
        size: -1,
        parameters: {"availableForEnrollment": true},
      );

      EasyLoading.dismiss();
      if (!mounted) return;

      dynamic result = await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) => BenefitEnrollmentFormPage(period: periods.content.isNotEmpty ? periods.content.first : null),
        ),
      );

      if (result == true) {
        _currentPage = 0;
        _initData();
      }
    } catch (error) {
      EasyLoading.dismiss();
      if (!mounted) return;
    }
  }

  Future<void> _searchEnrollmentNo(String value) async {
    String? enrollmentNo = value.trim().isEmpty ? null : value.trim();
    if (_enrollmentNo == enrollmentNo) return;

    setState(() {
      _enrollmentNo = enrollmentNo;
      _currentPage = 0;
      _isLoading = true;
    });
    await _initData();
  }

  Future<void> _openAdvancedFilter() async {
    Map<String, dynamic>? result =
        await showModalBottomSheet<Map<String, dynamic>>(
          context: context,
          isScrollControlled: true,
          builder:
              (context) => BenefitEnrollmentFilter(
                status: _filterStatus,
                period: _filterPeriod,
                employee: _filterEmployee,
              ),
        );
    if (!mounted || result == null) return;

    setState(() {
      _filterStatus = result["status"];
      _filterPeriod = result["period"];
      _filterEmployee = result["employee"];
      _currentPage = 0;
      _isLoading = true;
    });
    await _initData();
  }

  bool get _hasAdvancedFilter => _filterStatus != null || _filterPeriod != null || _filterEmployee != null;

  Color _statusColor(BenefitEnrollmentStatus? status) {
    switch (status) {
      case BenefitEnrollmentStatus.CONFIRMED:
        return Colors.green;
      case BenefitEnrollmentStatus.CANCELLED:
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.white,
      appBar: AppBar(
        backgroundColor: Config.DEFAULT_COLOR,
        iconTheme: IconThemeData(color: Config.DEFAULT_ACCENT_COLOR),
        title: Text(
          widget.title.isEmpty ? "Benefit Enrollment".tr() : widget.title,
          style: TextStyle(color: Config.DEFAULT_ACCENT_COLOR),
        ),
      ),
      body: Column(
        children: [
          _buildSearchBar(),
          Expanded(
            child: SmartRefresher(
              controller: _refreshController,
              enablePullDown: true,
              enablePullUp: _enrollments.totalPages - _currentPage > 1,
              onRefresh: _onRefresh,
              onLoading: _onLoading,
              header: const ClassicHeader(),
              footer: CustomFooter(
                builder: (context, mode) {
                  Widget? body;
                  if (mode == LoadStatus.loading) {
                    body = const CircularProgressIndicator();
                  }
                  return SizedBox(
                    height: body == null ? 0 : 50.0,
                    child: Center(child: body),
                  );
                },
              ),
              child: _buildData(),
            ),
          ),
        ],
      ),
      bottomNavigationBar:
          _isLoading
              ? null
              : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.all(10.0),
                  child: SizedBox(
                    height: 40.0,
                    child: ElevatedButton(
                      onPressed: _createEnrollment,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Config.DEFAULT_COLOR,
                        disabledBackgroundColor: Colors.grey.shade300,
                      ),
                      child: Text(
                        "Create New".tr(),
                        style: TextStyle(color: Config.DEFAULT_ACCENT_COLOR),
                      ),
                    ),
                  ),
                ),
              ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(10.0, 10.0, 10.0, 0.0),
      child: Container(
        height: 45.0,
        decoration: BoxDecoration(
          color: Colors.grey.shade100,
          borderRadius: const BorderRadius.all(Radius.circular(5.0)),
        ),
        child: TextField(
          controller: _enrollmentNoController,
          textInputAction: TextInputAction.search,
          onChanged: (_) => setState(() {}),
          onSubmitted: _searchEnrollmentNo,
          decoration: InputDecoration(
            border: InputBorder.none,
            hintText: "${"Search".tr()} ${"Enrollment No".tr()}",
            prefixIcon: Icon(Icons.search, color: Config.DEFAULT_COLOR),
            suffixIcon: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (_enrollmentNoController.text.isNotEmpty)
                  IconButton(
                    icon: const Icon(Icons.close, size: 18.0),
                    onPressed: () {
                      setState(() {
                        _enrollmentNoController.clear();
                      });
                      _searchEnrollmentNo("");
                    },
                  ),
                Stack(
                  children: [
                    IconButton(
                      icon: Icon(
                        Icons.tune,
                        color:
                            _hasAdvancedFilter
                                ? Config.DEFAULT_COLOR
                                : Colors.grey,
                      ),
                      onPressed: _openAdvancedFilter,
                    ),
                    if (_hasAdvancedFilter)
                      Positioned(
                        top: 8.0,
                        right: 8.0,
                        child: Container(
                          width: 8.0,
                          height: 8.0,
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildData() {
    if (_isLoading) {
      return Column(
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
      );
    }

    if (_enrollments.content.isEmpty) {
      return Center(
        child: Text(
          "No Data Found".tr(),
          style: const TextStyle(
            color: Colors.grey,
            fontSize: 16.0,
            fontWeight: FontWeight.w500,
          ),
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(10.0),
      itemCount: _enrollments.content.length,
      itemBuilder: (context, index) {
        return _buildEnrollmentCard(_enrollments.content[index]);
      },
    );
  }

  Widget _buildEnrollmentCard(BenefitEnrollment enrollment) {
    return Container(
      margin: const EdgeInsets.only(bottom: 10.0),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.all(Radius.circular(5.0)),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withValues(alpha: 0.25),
            spreadRadius: 1,
            blurRadius: 3,
          ),
        ],
      ),
      child: InkWell(
        onTap: () => _openEnrollment(enrollment),
        child: Padding(
          padding: const EdgeInsets.all(15.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      enrollment.period?.name ?? "-",
                      style: const TextStyle(
                        fontSize: 16.0,
                        fontWeight: FontWeight.w500,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8.0,
                      vertical: 3.0,
                    ),
                    decoration: BoxDecoration(
                      color: _statusColor(
                        enrollment.enrollmentStatus,
                      ).withValues(alpha: 0.1),
                      borderRadius: const BorderRadius.all(
                        Radius.circular(12.0),
                      ),
                    ),
                    child: Text(
                      enrollment.enrollmentStatus.toString().tr(),
                      style: TextStyle(
                        color: _statusColor(enrollment.enrollmentStatus),
                        fontSize: 11.0,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 5.0),
              Text(
                enrollment.enrollmentNo ?? "-",
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 3.0),
              Text(
                enrollment.employee == null
                    ? "-"
                    : "${enrollment.employee!.code} ${enrollment.employee!.name}",
                style: const TextStyle(color: Colors.grey),
              ),
              const SizedBox(height: 3.0),
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    "Total Flex Credit".tr(),
                    style: const TextStyle(color: Colors.grey),
                  ),
                  Row(
                    children: [
                      Text(
                        NumberProvider.decimalFormatDouble(
                          enrollment.totalCredit,
                        ),
                        style: TextStyle(fontWeight: FontWeight.w500),
                      ),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
