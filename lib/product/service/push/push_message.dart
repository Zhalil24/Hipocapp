import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';
import 'package:hipocapp/product/navigation/app_router.dart';

/// A push notification about a new message, and the conversation it belongs to.
@immutable
final class PushMessage {
  const PushMessage({required this.title, required this.text, this.userId, this.groupId});

  factory PushMessage.fromRemote(RemoteMessage message) {
    final data = message.data;
    final isGroup = data['type'] == 'group';
    return PushMessage(
      title: message.notification?.title ?? '',
      text: message.notification?.body ?? '',
      userId: isGroup ? null : int.tryParse('${data['fromUserId']}'),
      groupId: isGroup ? int.tryParse('${data['groupId']}') : null,
    );
  }

  /// The sender's user name, or the name of the group.
  final String title;
  final String text;
  final int? userId;
  final int? groupId;

  /// The chat page; null when the notification is not about a conversation.
  ChatRoute? get route {
    if (groupId != null) return ChatRoute(groupId: groupId, groupName: title);
    if (userId != null) return ChatRoute(toUserId: userId, toUserName: title);
    return null;
  }
}
