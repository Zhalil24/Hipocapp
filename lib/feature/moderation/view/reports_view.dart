import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hipocapp/feature/moderation/model/report_item.dart';
import 'package:hipocapp/feature/moderation/widget/moderation_list_widget.dart';
import 'package:hipocapp/feature/moderation/widget/report_card_widget.dart';
import 'package:hipocapp/product/init/language/locale_keys.g.dart';
import 'package:hipocapp/product/state/container/product_satate_items.dart';

/// Reports by users; a moderator closes them after looking.
class ReportsView extends StatefulWidget {
  const ReportsView({super.key});

  @override
  State<ReportsView> createState() => _ReportsViewState();
}

class _ReportsViewState extends State<ReportsView> {
  static const _pageSize = 20;

  bool _includeResolved = false;

  Future<List<ReportItem>> _loadPage(int page) async {
    final response = await ProductStateItems.productNetworkManager.get<Map<String, dynamic>>(
      'api/moderation/reports',
      queryParameters: {'includeResolved': _includeResolved, 'page': page, 'pageSize': _pageSize},
    );
    final data = response.data?['data'] as List<dynamic>? ?? const [];
    return data.map((item) => ReportItem.fromJson(item as Map<String, dynamic>)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(LocaleKeys.moderation_reports.tr())),
      body: Column(
        children: [
          SwitchListTile.adaptive(
            title: Text(LocaleKeys.moderation_show_resolved.tr()),
            value: _includeResolved,
            onChanged: (value) => setState(() => _includeResolved = value),
          ),
          Expanded(
            child: ModerationListWidget<ReportItem>(
              // A new list for each filter.
              key: ValueKey(_includeResolved),
              loadPage: _loadPage,
              pageSize: _pageSize,
              idOf: (report) => report.id,
              emptyMessage: LocaleKeys.moderation_no_reports.tr(),
              itemBuilder: (report, update) => ReportCardWidget(
                report: report,
                onResolved: () => update(_includeResolved ? report.asResolved() : null),
              ),
            ),
          ),
        ],
      ),
    );
  }
}
