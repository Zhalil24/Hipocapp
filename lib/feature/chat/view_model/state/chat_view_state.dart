import 'package:equatable/equatable.dart';
import 'package:gen/gen.dart';

final class ChatViewState extends Equatable {
  const ChatViewState({
    required this.isLoading,
    this.serviceResponseMessage,
    this.messageList,
    this.currentUserId,
    this.groupMessageList,
    this.userName,
    this.typingUntil,
    this.isGroupClosed = false,
    this.hasOlder = false,
    this.isLoadFailed = false,
  });

  static const Object _sentinel = Object();

  final bool isLoading;
  final String? serviceResponseMessage;
  final List<MessageListModel>? messageList;
  final List<GroupMessageModel>? groupMessageList;
  final int? currentUserId;
  final String? userName;

  /// "typing…" is shown until this time.
  final DateTime? typingUntil;

  /// The user was removed from the open group or it was deleted.
  final bool isGroupClosed;

  /// There are messages before the first one on screen.
  final bool hasOlder;

  /// The messages could not be loaded; an empty list then does not mean "no messages".
  final bool isLoadFailed;

  bool get isPeerTyping => typingUntil != null && typingUntil!.isAfter(DateTime.now());

  /// Changes when a message is added at the end.
  Object? get lastMessageKey {
    final message = messageList?.lastOrNull;
    final groupMessage = groupMessageList?.lastOrNull;
    return message?.clientMessageId ?? message?.id ?? groupMessage?.clientMessageId ?? groupMessage?.id;
  }

  @override
  List<Object?> get props => [
        isLoading,
        serviceResponseMessage,
        messageList,
        currentUserId,
        groupMessageList,
        userName,
        typingUntil,
        isGroupClosed,
        hasOlder,
        isLoadFailed,
      ];

  ChatViewState copyWith({
    bool? isLoading,
    Object? serviceResponseMessage = _sentinel,
    List<MessageListModel>? messageList,
    List<GroupMessageModel>? groupMessageList,
    int? currentUserId,
    String? userName,
    Object? typingUntil = _sentinel,
    bool? isGroupClosed,
    bool? hasOlder,
    bool? isLoadFailed,
  }) {
    return ChatViewState(
      isLoading: isLoading ?? this.isLoading,
      serviceResponseMessage: identical(serviceResponseMessage, _sentinel)
          ? this.serviceResponseMessage
          : serviceResponseMessage as String?,
      messageList: messageList ?? this.messageList,
      currentUserId: currentUserId ?? this.currentUserId,
      groupMessageList: groupMessageList ?? this.groupMessageList,
      userName: userName ?? this.userName,
      typingUntil: identical(typingUntil, _sentinel) ? this.typingUntil : typingUntil as DateTime?,
      isGroupClosed: isGroupClosed ?? this.isGroupClosed,
      hasOlder: hasOlder ?? this.hasOlder,
      isLoadFailed: isLoadFailed ?? this.isLoadFailed,
    );
  }
}
