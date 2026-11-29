import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hipocapp/feature/chat/view/mixin/chat_view_mixin.dart';
import 'package:hipocapp/feature/chat/view/widget/chat_app_bar.dart';
import 'package:hipocapp/feature/chat/view/widget/chat_background_widget.dart';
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
    this.isOnline,
    this.groupId,
    this.groupName,
    this.manageSignalRLifecycle = true,
  });

  final int? toUserId;
  final String? toUserName;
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
        listenWhen: (prev, curr) =>
            prev.isLoading != curr.isLoading ||
            (prev.messageList?.length ?? 0) !=
                (curr.messageList?.length ?? 0) ||
            (prev.groupMessageList?.length ?? 0) !=
                (curr.groupMessageList?.length ?? 0),
        listener: (context, state) {
          WidgetsBinding.instance.addPostFrameCallback((_) {
            if (!mounted) {
              return;
            }
            scrollToLatest(animated: !state.isLoading);
          });
        },
        child: Stack(
          children: [
            const Positioned.fill(
              child: ChatBackgroundWidget(),
            ),
            Scaffold(
              backgroundColor: Colors.transparent,
              appBar: ChatAppBar(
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
                  );
                },
              ),
            ),
          ],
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
