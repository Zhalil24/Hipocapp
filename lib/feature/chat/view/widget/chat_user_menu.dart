import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hipocapp/product/init/language/locale_keys.g.dart';
import 'package:hipocapp/product/state/container/product_satate_items.dart';
import 'package:vexana/vexana.dart';

enum _ChatUserAction { report, block }

/// "⋮" menu in a private chat: report or block the other user.
class ChatUserMenu extends StatelessWidget {
  const ChatUserMenu({super.key, required this.userId, required this.userName});

  final int userId;
  final String userName;

  Future<void> _block(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(LocaleKeys.chat_block_title.tr()),
        content: Text(LocaleKeys.chat_block_message.tr(namedArgs: {'user': userName})),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(LocaleKeys.general_button_cancel.tr())),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(LocaleKeys.chat_block.tr())),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ProductStateItems.productNetworkManager.post<Map<String, dynamic>>('api/moderation/blocks/$userId');
      messenger.showSnackBar(SnackBar(content: Text(LocaleKeys.chat_blocked.tr())));
    } on DioException {
      messenger.showSnackBar(SnackBar(content: Text(LocaleKeys.chat_block_failed.tr())));
    }
  }

  Future<void> _report(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final reasonController = TextEditingController();
    final send = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(LocaleKeys.chat_report_title.tr(namedArgs: {'user': userName})),
        content: TextField(
          controller: reasonController,
          maxLines: 4,
          maxLength: 1000,
          decoration: InputDecoration(hintText: LocaleKeys.chat_report_hint.tr()),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(LocaleKeys.general_button_cancel.tr())),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(LocaleKeys.general_button_send.tr())),
        ],
      ),
    );
    final reason = reasonController.text.trim();
    reasonController.dispose();
    if (send != true || reason.length < 3) return;
    try {
      await ProductStateItems.productNetworkManager.post<Map<String, dynamic>>(
        'api/moderation/reports',
        data: {'targetType': 'user', 'targetId': userId, 'reason': reason},
      );
      messenger.showSnackBar(SnackBar(content: Text(LocaleKeys.chat_report_sent.tr())));
    } on DioException {
      messenger.showSnackBar(SnackBar(content: Text(LocaleKeys.chat_report_failed.tr())));
    }
  }

  @override
  Widget build(BuildContext context) {
    return PopupMenuButton<_ChatUserAction>(
      icon: const Icon(Icons.more_vert_rounded),
      onSelected: (action) => switch (action) {
        _ChatUserAction.report => _report(context),
        _ChatUserAction.block => _block(context),
      },
      itemBuilder: (context) => [
        PopupMenuItem(value: _ChatUserAction.report, child: Text(LocaleKeys.chat_report.tr())),
        PopupMenuItem(
          value: _ChatUserAction.block,
          child: Text(LocaleKeys.chat_block.tr(), style: TextStyle(color: Theme.of(context).colorScheme.error)),
        ),
      ],
    );
  }
}
