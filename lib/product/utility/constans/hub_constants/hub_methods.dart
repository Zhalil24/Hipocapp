class HubMethods {
  static const String receivePrivateMessage = 'ReceivePrivateMessage';
  static const String sendPrivateMessage = 'SendPrivateMessage';

  /// Like [sendPrivateMessage], with a client message id so a retry is never stored twice.
  static const String sendPrivate = 'SendPrivate';
  static const String userConnected = 'UserConnected';
  static const String userDisconnected = 'UserDisconnected';
  static const String getOnlineUsers = 'GetOnlineUsers';
  static const String sendGroupMessage = 'SendGroupMessage';

  /// Like [sendGroupMessage], with a client message id.
  static const String sendGroup = 'SendGroup';
  static const String receiveGroupMessage = 'ReceiveGroupMessage';
  static const String joinGroup = 'JoinGroup';
  static const String leaveGroup = 'LeaveGroup';
  static const String markRead = 'MarkRead';
  static const String markGroupRead = 'MarkGroupRead';
  static const String typing = 'Typing';
  static const String typingInGroup = 'TypingInGroup';
  static const String messagesRead = 'MessagesRead';
  static const String userTyping = 'UserTyping';
  static const String groupTyping = 'GroupTyping';
  static const String removedFromGroup = 'RemovedFromGroup';
  static const String addedToGroup = 'AddedToGroup';
  static const String groupUpdated = 'GroupUpdated';
  static const String groupDeleted = 'GroupDeleted';
  static const String hub = 'hubs/chat';
}
