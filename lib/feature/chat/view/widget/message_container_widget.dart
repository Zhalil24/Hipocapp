import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hipocapp/product/init/language/locale_keys.g.dart';

/// One message bubble, private or group.
class MessageContainerWidget extends StatelessWidget {
  const MessageContainerWidget({
    required this.isMe,
    required this.message,
    required this.time,
    super.key,
    this.senderName,
    this.isPending = false,
    this.isFailed = false,
    this.isRead,
    this.onRetry,
  });

  final bool isMe;
  final String message;

  /// Only the clock; the day is shown between the messages.
  final String time;

  /// Shown above the text; null when the previous message is from the same person.
  final String? senderName;

  /// Waiting for the server: shown dimmed with a small spinner.
  final bool isPending;

  /// Not sent; "try again" sends it again without creating a duplicate.
  final bool isFailed;

  /// Whether the other user read my message. Null in groups, which have no read receipts.
  final bool? isRead;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final textColor = isMe ? colorScheme.onPrimary : colorScheme.onSurface;
    final metaColor = isMe ? colorScheme.onPrimary.withValues(alpha: 0.85) : colorScheme.onSurfaceVariant;
    const corner = Radius.circular(18);
    const tail = Radius.circular(4);

    return Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: MediaQuery.sizeOf(context).width * 0.78),
        child: Column(
          crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            Opacity(
              opacity: isPending ? 0.7 : 1,
              child: Container(
                margin: const EdgeInsets.symmetric(vertical: 2),
                padding: const EdgeInsets.fromLTRB(14, 9, 12, 7),
                decoration: BoxDecoration(
                  color: isMe ? colorScheme.primary : colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.only(
                    topLeft: corner,
                    topRight: corner,
                    bottomLeft: isMe ? corner : tail,
                    bottomRight: isMe ? tail : corner,
                  ),
                ),
                child: Column(
                  crossAxisAlignment: isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    if (senderName != null && !isMe)
                      Text(
                        senderName!,
                        style: theme.textTheme.labelLarge?.copyWith(
                          color: colorScheme.primary,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    Text(
                      message,
                      style: theme.textTheme.bodyLarge?.copyWith(color: textColor, height: 1.35),
                    ),
                    const SizedBox(height: 2),
                    Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(time, style: theme.textTheme.bodySmall?.copyWith(color: metaColor)),
                        if (isMe) ...[
                          const SizedBox(width: 4),
                          _statusIcon(metaColor),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
            ),
            if (isFailed)
              TextButton.icon(
                onPressed: onRetry,
                style: TextButton.styleFrom(foregroundColor: colorScheme.error),
                icon: const Icon(Icons.refresh_rounded, size: 18),
                label: Text(LocaleKeys.chat_send_failed_retry.tr()),
              ),
          ],
        ),
      ),
    );
  }

  Widget _statusIcon(Color color) {
    if (isFailed) return Icon(Icons.error_outline_rounded, size: 16, color: color);
    if (isPending) {
      return SizedBox.square(
        dimension: 12,
        child: CircularProgressIndicator(strokeWidth: 1.6, color: color),
      );
    }
    return Icon((isRead ?? false) ? Icons.done_all_rounded : Icons.done_rounded, size: 16, color: color);
  }
}
