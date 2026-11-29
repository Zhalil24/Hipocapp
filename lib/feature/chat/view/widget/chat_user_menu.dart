import 'package:flutter/material.dart';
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
        title: const Text('Kullanıcıyı engelle'),
        content: Text('$userName engellensin mi? Birbirinize mesaj gönderemezsiniz.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Vazgeç')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Engelle')),
        ],
      ),
    );
    if (confirmed != true) return;
    try {
      await ProductStateItems.productNetworkManager.post<Map<String, dynamic>>('api/moderation/blocks/$userId');
      messenger.showSnackBar(const SnackBar(content: Text('Kullanıcı engellendi.')));
    } on DioException {
      messenger.showSnackBar(const SnackBar(content: Text('Kullanıcı engellenemedi.')));
    }
  }

  Future<void> _report(BuildContext context) async {
    final messenger = ScaffoldMessenger.of(context);
    final reasonController = TextEditingController();
    final send = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('$userName kullanıcısını şikâyet et'),
        content: TextField(
          controller: reasonController,
          maxLines: 4,
          maxLength: 1000,
          decoration: const InputDecoration(hintText: 'Kısaca ne olduğunu yazın'),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Vazgeç')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Gönder')),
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
      messenger.showSnackBar(const SnackBar(content: Text('Şikâyetiniz alındı, teşekkürler.')));
    } on DioException {
      messenger.showSnackBar(const SnackBar(content: Text('Şikâyet gönderilemedi.')));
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
        const PopupMenuItem(value: _ChatUserAction.report, child: Text('Şikâyet et')),
        PopupMenuItem(
          value: _ChatUserAction.block,
          child: Text('Engelle', style: TextStyle(color: Theme.of(context).colorScheme.error)),
        ),
      ],
    );
  }
}
