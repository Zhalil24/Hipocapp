import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:gen/gen.dart';
import 'package:hipocapp/feature/chat/view/widget/message_container_widget.dart';
import 'package:hipocapp/product/init/language/locale_keys.g.dart';
import 'package:hipocapp/product/utility/date/chat_time.dart';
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
    this.isLoadFailed = false,
    this.onRetryPrivate,
    this.onRetryGroup,
    this.onLoadOlder,
    this.onRetryLoad,
  });

  /// Older messages start to load this far before the first one is reached.
  static const double _loadOlderExtent = 600;

  final bool isLoading;
  final bool isGroupConversation;
  final int? currentUserId;
  final List<MessageListModel> messageList;
  final List<GroupMessageModel> groupMessageList;
  final ScrollController scrollController;
  final bool isPeerTyping;
  final bool isLoadFailed;
  final ValueChanged<MessageListModel>? onRetryPrivate;
  final ValueChanged<GroupMessageModel>? onRetryGroup;
  final VoidCallback? onLoadOlder;
  final VoidCallback? onRetryLoad;

  @override
  Widget build(BuildContext context) {
    if (isLoading) return const _ChatSkeleton();

    final isEmpty = isGroupConversation ? groupMessageList.isEmpty : messageList.isEmpty;
    if (isEmpty && isLoadFailed) {
      return _ChatEmptyState(
        icon: Icons.wifi_off_rounded,
        title: LocaleKeys.home_load_failed_title.tr(),
        message: LocaleKeys.home_load_failed_message.tr(),
        actionLabel: LocaleKeys.general_button_retry.tr(),
        onAction: onRetryLoad,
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

    final items = isGroupConversation ? _groupItems() : _privateItems();
    // The list is reversed, so index 0 (the typing bubble) sits at the bottom.
    final typingOffset = isPeerTyping ? 1 : 0;

    final list = ListView.builder(
      controller: scrollController,
      reverse: true,
      padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
      itemCount: items.length + typingOffset,
      itemBuilder: (context, index) {
        if (isPeerTyping && index == 0) {
          return const _TypingBubble();
        }
        final position = items.length - 1 - (index - typingOffset);
        final item = items[position];
        final previous = position > 0 ? items[position - 1] : null;
        final time = item.time;
        final startsDay = time != null && !ChatTime.isSameDay(previous?.time, time);
        final startsSender = startsDay || previous?.senderId != item.senderId;

        return Column(
          key: ValueKey(item.id),
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            if (startsDay) _DaySeparator(label: ChatTime.day(time)) else if (startsSender) const SizedBox(height: 8),
            MessageContainerWidget(
              isMe: item.senderId == currentUserId,
              message: item.text,
              time: time == null ? '' : ChatTime.clock(time),
              senderName: startsSender ? item.senderName : null,
              isPending: item.isPending,
              isFailed: item.isFailed,
              isRead: item.isRead,
              onRetry: item.onRetry,
            ),
          ],
        );
      },
    );

    return NotificationListener<ScrollUpdateNotification>(
      onNotification: (notification) {
        if (notification.metrics.extentAfter < _loadOlderExtent) onLoadOlder?.call();
        return false;
      },
      child: list,
    );
  }

  List<_ChatItem> _privateItems() => [
        for (final message in messageList)
          (
            id: message.clientMessageId ?? 'p${message.id}',
            senderId: message.fromUserId,
            senderName: null,
            text: message.messageText ?? '',
            time: ChatTime.parse(message.sentAt),
            isPending: message.isPending,
            isFailed: message.isFailed,
            isRead: message.isRead ?? false,
            onRetry: () => onRetryPrivate?.call(message),
          ),
      ];

  List<_ChatItem> _groupItems() => [
        for (final message in groupMessageList)
          (
            id: message.clientMessageId ?? 'g${message.id}',
            senderId: message.fromUserId,
            senderName: message.fromUserName,
            text: message.messageText ?? '',
            time: ChatTime.parse(message.sentOn, isGroup: true),
            isPending: message.isPending,
            isFailed: message.isFailed,
            isRead: null,
            onRetry: () => onRetryGroup?.call(message),
          ),
      ];
}

/// What a bubble needs, the same for private and group messages.
typedef _ChatItem = ({
  String id,
  int? senderId,
  String? senderName,
  String text,
  DateTime? time,
  bool isPending,
  bool isFailed,
  bool? isRead,
  VoidCallback onRetry,
});

class _DaySeparator extends StatelessWidget {
  const _DaySeparator({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Center(
      child: Container(
        margin: const EdgeInsets.symmetric(vertical: 12),
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
        decoration: BoxDecoration(
          color: theme.colorScheme.surfaceContainerHigh,
          borderRadius: BorderRadius.circular(12),
        ),
        child: Text(
          label,
          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
        ),
      ),
    );
  }
}

class _ChatSkeleton extends StatelessWidget {
  const _ChatSkeleton();

  @override
  Widget build(BuildContext context) {
    final width = MediaQuery.sizeOf(context).width;

    return AppSkeletonShimmer(
      child: ListView.builder(
        reverse: true,
        physics: const NeverScrollableScrollPhysics(),
        padding: const EdgeInsets.fromLTRB(12, 12, 12, 8),
        itemCount: 8,
        itemBuilder: (context, index) => Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Align(
            alignment: index % 3 == 0 ? Alignment.centerRight : Alignment.centerLeft,
            child: AppSkeletonBox(width: width * (index.isEven ? 0.55 : 0.4), height: 44, radius: 18),
          ),
        ),
      ),
    );
  }
}

class _ChatEmptyState extends StatelessWidget {
  const _ChatEmptyState({
    required this.icon,
    required this.title,
    required this.message,
    this.actionLabel,
    this.onAction,
  });

  final IconData icon;
  final String title;
  final String message;
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.all(context.sized.normalValue),
        child: AppEmptyStateCard(
          icon: icon,
          title: title,
          message: message,
          actionLabel: actionLabel,
          onAction: onAction,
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
          color: colorScheme.surfaceContainerHighest,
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
