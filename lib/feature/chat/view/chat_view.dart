import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hipocapp/feature/chat/view/mixin/chat_view_mixin.dart';
import 'package:hipocapp/feature/chat/view/widget/chat_app_bar.dart';
import 'package:hipocapp/feature/chat/view/widget/chat_page_content_widget.dart';
import 'package:hipocapp/feature/chat/view/widget/chat_user_menu.dart';
import 'package:hipocapp/feature/chat/view_model/chat_view_model.dart';
import 'package:hipocapp/feature/chat/view_model/state/chat_view_state.dart';
import 'package:hipocapp/product/navigation/app_router.dart';
import 'package:hipocapp/product/state/base/base_state.dart';

@RoutePage()
class ChatView extends StatefulWidget {
  const ChatView({
    super.key,
    this.toUserId,
    this.toUserName,
    this.photoURL,
    this.isOnline,
    this.groupId,
    this.groupName,
    this.manageSignalRLifecycle = true,
  });

  final int? toUserId;
  final String? toUserName;
  final String? photoURL;
  final bool? isOnline;
  final int? groupId;
  final String? groupName;
  final bool manageSignalRLifecycle;

  @override
  State<ChatView> createState() => _ChatViewState();
}

class _ChatViewState extends BaseState<ChatView> with ChatViewMixin {
  @override
  Widget build(BuildContext context) {
    final isGroupConversation = widget.groupId != null;

    return BlocProvider(
      create: (context) => chatViewModel,
      child: BlocListener<ChatViewModel, ChatViewState>(
        // Only a new message at the end scrolls down, not older ones loaded at the top.
        listenWhen: (prev, curr) => prev.isLoading != curr.isLoading || prev.lastMessageKey != curr.lastMessageKey,
        listener: (context, state) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted || isReadingOlder) {
              return;
            }
            scrollToLatest(animated: !state.isLoading);
          });
        },
        child: Scaffold(
          appBar: ChatAppBar(
            photoURL: widget.photoURL,
            userName: widget.toUserName ?? '',
            groupName: widget.groupName,
            isOnline: widget.isOnline ?? false,
            showOnlineStatus: !isGroupConversation,
            onProfileTap: !isGroupConversation && widget.toUserId != null
                ? _openProfile
                : null,
            actions: !isGroupConversation && widget.toUserId != null
                ? [
                    ChatUserMenu(
                      userId: widget.toUserId!,
                      userName: widget.toUserName ?? '',
                    ),
                  ]
                : null,
          ),
          resizeToAvoidBottomInset: true,
          body: BlocBuilder<ChatViewModel, ChatViewState>(
            builder: (context, state) {
              return ChatPageContentWidget(
                state: state,
                isGroupConversation: isGroupConversation,
                controller: controller,
                focusNode: inputFocusNode,
                scrollController: scrollController,
                onSend: sendCurrentMessage,
                onTyping: chatViewModel.onTyping,
                onRetryPrivate: chatViewModel.retryPrivateMessage,
                onRetryGroup: chatViewModel.retryGroupMessage,
                onLoadOlder: chatViewModel.loadOlder,
                onRetryLoad: chatViewModel.retryLoad,
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _openProfile() async {
    final targetUserId = widget.toUserId;
    if (targetUserId == null || targetUserId <= 0) {
      return;
    }

    final currentUserId = productViewModel.state.currentUserId;
    if (currentUserId != null && currentUserId == targetUserId) {
      await context.router.push(ProfilRoute());
      return;
    }

    await context.router.push(
      ProfilRoute(
        userId: targetUserId,
        username: widget.toUserName,
      ),
    );
  }
}
