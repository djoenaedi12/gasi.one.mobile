import 'dart:convert';

import 'package:easy_localization/easy_localization.dart';
import 'package:epeoplecare/config.dart';
import 'package:epeoplecare/module/benefit/model/benefit_enrollment_history.dart';
import 'package:epeoplecare/provider/date_provider.dart';
import 'package:epeoplecare/provider/number_provider.dart';
import 'package:epeoplecare/view/shared/card_page.dart';
import 'package:flutter/material.dart';

class BenefitEnrollmentHistoryPage extends StatelessWidget {
  final List<BenefitEnrollmentHistory> histories;

  const BenefitEnrollmentHistoryPage({super.key, this.histories = const []});

  String _date(String value) {
    if (value.isEmpty) return "-";
    return DateProvider.convertDateStrFormat(
      value,
      "yyyy-MM-dd HH:mm:ss",
      "dd MMMM yyyy HH:mm",
    );
  }

  List<String> _selections(BenefitEnrollmentHistory history) {
    try {
      dynamic snapshot = jsonDecode(history.snapshot);
      if (snapshot is! Map || snapshot['selections'] is! List) return [];
      return (snapshot['selections'] as List).map((item) {
        String plan = item['planName'] ?? item['planCode'] ?? "";
        String option = item['optionName'] ?? item['optionCode'] ?? "";
        return "$plan: $option";
      }).toList();
    } catch (_) {
      return [];
    }
  }

  double? _totalCredit(BenefitEnrollmentHistory history) {
    try {
      dynamic snapshot = jsonDecode(history.snapshot);
      return (snapshot['totalCredit'] as num?)?.toDouble();
    } catch (_) {
      return null;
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
          "Change History".tr(),
          style: TextStyle(color: Config.DEFAULT_ACCENT_COLOR),
        ),
      ),
      body:
          histories.isEmpty
              ? Center(child: Text("No Data Found".tr()))
              : Padding(
                padding: const EdgeInsets.all(5.0),
                child: CardPage(
                  list: histories,
                  renderTitle: (data, index) {
                    BenefitEnrollmentHistory history = data;
                    return Expanded(
                      child: Text(
                        "${_date(history.actionAt)} ${history.actionBy} ${NumberProvider.decimalFormatDouble(_totalCredit(history))}",
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    );
                  },
                  renderBody: (data, index) {
                    BenefitEnrollmentHistory history = data;
                    List<String> selections = _selections(history);
                    return Padding(
                      padding: const EdgeInsets.all(10.0),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Text(
                                "${"Date".tr()}: ",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(_date(history.actionAt)),
                            ],
                          ),
                          const SizedBox(height: 5.0),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "${"By".tr()}: ",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Expanded(child: Text(history.actionBy)),
                            ],
                          ),
                          const SizedBox(height: 5.0),
                          Row(
                            children: [
                              Text(
                                "${"Total Flex Credit".tr()}: ",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Text(
                                NumberProvider.decimalFormatDouble(
                                  _totalCredit(history),
                                ),
                              ),
                            ],
                          ),
                          const SizedBox(height: 5.0),
                          Text(
                            "${"Option Changes".tr()}:",
                            style: const TextStyle(fontWeight: FontWeight.bold),
                          ),
                          const SizedBox(height: 3.0),
                          if (selections.isEmpty)
                            const Text("-")
                          else
                            for (String selection in selections)
                              Padding(
                                padding: const EdgeInsets.only(bottom: 5.0),
                                child: Text(selection),
                              ),
                          const SizedBox(height: 5.0),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text(
                                "${"Remark".tr()}: ",
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              Expanded(child: Text(history.remark ?? "")),
                            ],
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
    );
  }
}
