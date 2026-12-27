import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hipocapp/feature/moderation/model/group_request_item.dart';
import 'package:hipocapp/feature/moderation/widget/group_request_card_widget.dart';
import 'package:hipocapp/feature/moderation/widget/moderation_list_widget.dart';
import 'package:hipocapp/product/init/language/locale_keys.g.dart';
import 'package:hipocapp/product/state/container/product_satate_items.dart';

/// Users who want to join a channel.
class GroupRequestsView extends StatelessWidget {
  const GroupRequestsView({super.key});

  /// Fixed on the server.
  static const _pageSize = 10;

  Future<List<GroupRequestItem>> _loadPage(int page) async {
    final response = await ProductStateItems.productNetworkManager.get<Map<String, dynamic>>(
      'api/chat/GetPendingGroupsByUsers',
      queryParameters: {'page': page},
    );
    // Without any request "data" is null.
    final data = response.data?['data'] as Map<String, dynamic>?;
    final items = data?['items'] as List<dynamic>? ?? const [];
    return items.map((item) => GroupRequestItem.fromJson(item as Map<String, dynamic>)).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(LocaleKeys.moderation_group_requests.tr())),
      body: ModerationListWidget<GroupRequestItem>(
        loadPage: _loadPage,
        pageSize: _pageSize,
        idOf: (request) => request.id,
        emptyMessage: LocaleKeys.moderation_no_group_requests.tr(),
        itemBuilder: (request, update) => GroupRequestCardWidget(
          request: request,
          onAnswered: () => update(null),
        ),
      ),
    );
  }
}
