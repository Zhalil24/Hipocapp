import 'package:flutter/material.dart';
import 'package:hipocapp/product/widget/circle_avatar/custom_circle_avatar.dart';

/// One row of the message lists: a person, a conversation or a channel.
class ChatListTileWidget extends StatelessWidget {
  const ChatListTileWidget({
    required this.title,
    required this.onTap,
    super.key,
    this.subtitle,
    this.time,
    this.photoURL,
    this.icon = Icons.person_rounded,
    this.isOnline = false,
    this.unreadCount = 0,
  });

  final String title;

  /// E.g. the last message.
  final String? subtitle;
  final String? time;
  final String? photoURL;

  /// Shown when there is no photo.
  final IconData icon;
  final bool isOnline;
  final int unreadCount;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isUnread = unreadCount > 0;
    final subtitle = this.subtitle?.trim() ?? '';

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        child: Row(
          children: [
            _buildAvatar(colorScheme),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.titleMedium?.copyWith(
                      fontWeight: isUnread ? FontWeight.w700 : FontWeight.w600,
                    ),
                  ),
                  if (subtitle.isNotEmpty) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: isUnread ? colorScheme.onSurface : colorScheme.onSurfaceVariant,
                        fontWeight: isUnread ? FontWeight.w600 : null,
                      ),
                    ),
                  ],
                ],
              ),
            ),
            if (time != null || isUnread) ...[
              const SizedBox(width: 12),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  if (time != null)
                    Text(
                      time!,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: isUnread ? colorScheme.primary : colorScheme.onSurfaceVariant,
                      ),
                    ),
                  if (isUnread) ...[
                    const SizedBox(height: 4),
                    Badge.count(
                      count: unreadCount,
                      backgroundColor: colorScheme.primary,
                      textColor: colorScheme.onPrimary,
                    ),
                  ],
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildAvatar(ColorScheme colorScheme) {
    return Stack(
      children: [
        CustomCircleAvatar(
          imageURL: photoURL ?? '',
          radius: 26,
          icon: icon,
          backgroundColor: colorScheme.primaryContainer,
        ),
        if (isOnline)
          Positioned(
            right: 0,
            bottom: 0,
            child: Container(
              width: 14,
              height: 14,
              decoration: BoxDecoration(
                color: const Color(0xFF2E9E5B),
                shape: BoxShape.circle,
                border: Border.all(color: colorScheme.surface, width: 2),
              ),
            ),
          ),
      ],
    );
  }
}
