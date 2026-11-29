import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:gen/gen.dart';
import 'package:hipocapp/feature/chat/view/widget/group_message_container_widget.dart';
import 'package:hipocapp/feature/chat/view/widget/message_container_widget.dart';
import 'package:hipocapp/product/init/language/locale_keys.g.dart';
import 'package:hipocapp/product/widget/skeleton/app_skeleton_box.dart';
import 'package:hipocapp/product/widget/skeleton/app_skeleton_shimmer.dart';
import 'package:kartal/kartal.dart';
import 'package:widgets/widgets.dart';

class ChatMessageListWidget extends StatelessWidget {
  const ChatMessageListWidget({
    super.key,
    required this.isLoading,
    required this.isGroupConversation,
    required this.currentUserId,
    required this.messageList,
    required this.groupMessageList,
    required this.scrollController,
    this.isPeerTyping = false,
    this.onRetryPrivate,
    this.onRetryGroup,
  });

  final bool isLoading;
  final bool isGroupConversation;
  final int? currentUserId;
  final List<MessageListModel> messageList;
  final List<GroupMessageModel> groupMessageList;
  final ScrollController scrollController;
  final bool isPeerTyping;
  final ValueChanged<MessageListModel>? onRetryPrivate;
  final ValueChanged<GroupMessageModel>? onRetryGroup;

  @override
  Widget build(BuildContext context) {
    final normal = context.sized.normalValue;
    final low = context.sized.lowValue;
    final itemCount =
        isGroupConversation ? groupMessageList.length : messageList.length;

    return AppSurfaceCard(
      padding: EdgeInsets.zero,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(normal * 1.6),
        child: DecoratedBox(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [
                Theme.of(context).colorScheme.surface.withValues(alpha: 0.92),
                Theme.of(context).colorScheme.surface.withValues(alpha: 0.82),
              ],
            ),
          ),
          child: Column(
            children: [
              Padding(
                padding:
                    EdgeInsets.fromLTRB(normal, normal, normal, low * 0.85),
                child: Row(
                  children: [
                    Text(
                      isGroupConversation
                          ? LocaleKeys.chat_group_flow.tr()
                          : LocaleKeys.chat_message_flow.tr(),
                      style: Theme.of(context).textTheme.titleMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                    ),
                    const Spacer(),
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: normal * 0.75,
                        vertical: low * 0.72,
                      ),
                      decoration: BoxDecoration(
                        color: Theme.of(context)
                            .colorScheme
                            .primary
                            .withValues(alpha: 0.10),
                        borderRadius: BorderRadius.circular(normal * 1.2),
                      ),
                      child: Text(
                        LocaleKeys.general_count_message.tr(
                          namedArgs: {'count': '$itemCount'},
                        ),
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: Theme.of(context).colorScheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                      ),
                    ),
                  ],
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: _buildBody(context),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildBody(BuildContext context) {
    final normal = context.sized.normalValue;
    final low = context.sized.lowValue;

    if (isLoading) {
      return AppSkeletonShimmer(
        child: ListView.builder(
          padding: EdgeInsets.fromLTRB(normal, normal, normal, low * 1.2),
          itemCount: 6,
          itemBuilder: (context, index) {
            final isOutgoing = index.isEven;
            return Padding(
              padding: EdgeInsets.only(bottom: low * 0.8),
              child: Align(
                alignment:
                    isOutgoing ? Alignment.centerRight : Alignment.centerLeft,
                child: Container(
                  constraints: BoxConstraints(
                    maxWidth: context.sized.width * 0.6,
                  ),
                  padding: EdgeInsets.all(normal * 0.8),
                  decoration: BoxDecoration(
                    color: Theme.of(context)
                        .colorScheme
                        .surfaceContainerHighest
                        .withValues(alpha: 0.22),
                    borderRadius: BorderRadius.circular(normal * 1.1),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AppSkeletonBox(
                        width: context.sized.width * (isOutgoing ? 0.24 : 0.3),
                        height: context.sized.height * 0.015,
                      ),
                      SizedBox(height: low * 0.45),
                      AppSkeletonBox(
                        width: context.sized.width * (isOutgoing ? 0.34 : 0.4),
                        height: context.sized.height * 0.015,
                      ),
                      SizedBox(height: low * 0.7),
                      Align(
                        alignment: Alignment.centerRight,
                        child: AppSkeletonBox(
                          width: context.sized.width * 0.12,
                          height: context.sized.height * 0.013,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      );
    }

    if (isGroupConversation && groupMessageList.isEmpty) {
      return _ChatEmptyState(
        icon: Icons.groups_outlined,
        title: LocaleKeys.chat_empty_group_title.tr(),
        message: LocaleKeys.chat_empty_group_message.tr(),
      );
    }

    if (!isGroupConversation && messageList.isEmpty) {
      return _ChatEmptyState(
        icon: Icons.chat_bubble_outline_rounded,
        title: LocaleKeys.chat_empty_direct_title.tr(),
        message: LocaleKeys.chat_empty_direct_message.tr(),
      );
    }

    final messageCount = isGroupConversation ? groupMessageList.length : messageList.length;
    // The list is reversed, so index 0 (the typing bubble) sits at the bottom.
    final typingOffset = isPeerTyping ? 1 : 0;

    return ListView.builder(
      controller: scrollController,
      reverse: true,
      padding: EdgeInsets.fromLTRB(normal, normal, normal, low * 1.2),
      itemCount: messageCount + typingOffset,
      itemBuilder: (context, index) {
        if (isPeerTyping && index == 0) {
          return const _TypingBubble();
        }
        final itemIndex = index - typingOffset;
        if (isGroupConversation) {
          final message = groupMessageList[groupMessageList.length - 1 - itemIndex];
          final isMe = message.fromUserId == currentUserId;
          return GroupMessageContainerWidget(
            key: ValueKey(message.clientMessageId ?? 'g${message.id}-$itemIndex'),
            userName: message.fromUserName ?? '',
            isMe: isMe,
            date: message.sentOn ?? '',
            message: message.messageText ?? '',
            isPending: message.isPending,
            isFailed: message.isFailed,
            onRetry: () => onRetryGroup?.call(message),
          );
        }

        final message = messageList[messageList.length - 1 - itemIndex];
        final isMe = message.fromUserId == currentUserId;
        return MessageContainerWidget(
          key: ValueKey(message.clientMessageId ?? 'p${message.id}-$itemIndex'),
          isMe: isMe,
          date: message.sentAt ?? '',
          message: message.messageText ?? '',
          isPending: message.isPending,
          isFailed: message.isFailed,
          isRead: message.isRead ?? false,
          onRetry: () => onRetryPrivate?.call(message),
        );
      },
    );
  }
}

class _ChatEmptyState extends StatelessWidget {
  const _ChatEmptyState({
    required this.icon,
    required this.title,
    required this.message,
  });

  final IconData icon;
  final String title;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(context.sized.normalValue),
        child: AppEmptyStateCard(
          icon: icon,
          title: title,
          message: message,
        ),
      ),
    );
  }
}

/// Three dots bouncing while the other side types.
class _TypingBubble extends StatefulWidget {
  const _TypingBubble();

  @override
  State<_TypingBubble> createState() => _TypingBubbleState();
}

class _TypingBubbleState extends State<_TypingBubble> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: const Duration(milliseconds: 900))..repeat();

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    return Align(
      alignment: Alignment.centerLeft,
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 4),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        decoration: BoxDecoration(
          color: colorScheme.surfaceContainerHighest.withValues(alpha: 0.72),
          borderRadius: BorderRadius.circular(16),
        ),
        child: AnimatedBuilder(
          animation: _controller,
          builder: (context, _) => Row(
            mainAxisSize: MainAxisSize.min,
            children: List.generate(3, (i) {
              final phase = (_controller.value - i * 0.2) % 1.0;
              final lift = phase < 0.5 ? phase * 2 : (1 - phase) * 2;
              return Padding(
                padding: const EdgeInsets.symmetric(horizontal: 2),
                child: Transform.translate(
                  offset: Offset(0, -4 * lift),
                  child: CircleAvatar(radius: 3.5, backgroundColor: colorScheme.onSurfaceVariant),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}
