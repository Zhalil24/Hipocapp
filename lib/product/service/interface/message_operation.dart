import 'package:gen/gen.dart';

abstract class MessageOperation {
  /// How many messages one page has.
  static const pageSize = 50;

  Future<List<MessageModel>?> getLastMessageFromUserId(int userId);

  /// One page of a conversation, oldest first; null when it could not be loaded.
  /// [beforeId] is the smallest message id on screen, to get the messages before it.
  Future<List<MessageListModel>?> getConversation(int otherUserId, {int? beforeId});

  /// Like [getConversation], for a group.
  Future<List<GroupMessageModel>?> getGroupMessages(int groupId, {int? beforeId});

  Future<GroupResponseModel?> getGroups(int userId);
}
