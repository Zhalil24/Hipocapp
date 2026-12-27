import 'package:flutter/material.dart';
import 'package:gen/gen.dart';
import 'package:hipocapp/feature/chat/view/widget/chat_composer_widget.dart';
import 'package:hipocapp/feature/chat/view/widget/chat_message_list_widget.dart';
import 'package:hipocapp/feature/chat/view_model/state/chat_view_state.dart';
import 'package:hipocapp/product/widget/connection_banner.dart';

class ChatPageContentWidget extends StatelessWidget {
  const ChatPageContentWidget({
    super.key,
    required this.state,
    required this.isGroupConversation,
    required this.controller,
    required this.focusNode,
    required this.scrollController,
    required this.onSend,
    this.onTyping,
    this.onRetryPrivate,
    this.onRetryGroup,
    this.onLoadOlder,
    this.onRetryLoad,
  });

  final ChatViewState state;
  final bool isGroupConversation;
  final TextEditingController controller;
  final FocusNode focusNode;
  final ScrollController scrollController;
  final Future<void> Function() onSend;
  final VoidCallback? onTyping;
  final ValueChanged<MessageListModel>? onRetryPrivate;
  final ValueChanged<GroupMessageModel>? onRetryGroup;
  final VoidCallback? onLoadOlder;
  final VoidCallback? onRetryLoad;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        const ConnectionBanner(),
        Expanded(
          child: ChatMessageListWidget(
            isLoading: state.isLoading,
            isLoadFailed: state.isLoadFailed,
            isGroupConversation: isGroupConversation,
            currentUserId: state.currentUserId,
            messageList: state.messageList ?? <MessageListModel>[],
            groupMessageList: state.groupMessageList ?? <GroupMessageModel>[],
            scrollController: scrollController,
            isPeerTyping: state.isPeerTyping,
            onRetryPrivate: onRetryPrivate,
            onRetryGroup: onRetryGroup,
            onLoadOlder: onLoadOlder,
            onRetryLoad: onRetryLoad,
          ),
        ),
        ChatComposerWidget(
          controller: controller,
          focusNode: focusNode,
          isGroupConversation: isGroupConversation,
          onSend: onSend,
          onChanged: onTyping,
        ),
      ],
    );
  }
}
