import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:kartal/kartal.dart';

class MessageContainerWidget extends StatelessWidget {
  const MessageContainerWidget({
    super.key,
    required this.isMe,
    required this.message,
    required this.date,
    this.senderName,
    this.isPending = false,
    this.isFailed = false,
    this.isRead = false,
    this.onRetry,
  });

  final bool isMe;
  final String message;
  final String date;
  final String? senderName;

  /// Waiting for the server: shown dimmed with a small spinner.
  final bool isPending;

  /// Not sent; tapping "Tekrar dene" sends it again without creating a duplicate.
  final bool isFailed;

  /// The other user read it (✓✓); only shown on my messages.
  final bool isRead;
  final VoidCallback? onRetry;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final normal = context.sized.normalValue;
    final low = context.sized.lowValue;

    return TweenAnimationBuilder<double>(
      tween: Tween(begin: 0, end: 1),
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      builder: (context, value, child) => Opacity(
        opacity: value * (isPending ? 0.7 : 1),
        child: Transform.translate(offset: Offset(0, (1 - value) * 8), child: child),
      ),
      child: Align(
      alignment: isMe ? Alignment.centerRight : Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: context.sized.width * 0.76,
        ),
        child: Container(
          margin: EdgeInsets.symmetric(vertical: low * 0.45),
          padding: EdgeInsets.fromLTRB(
            normal,
            low * 0.95,
            normal,
            low * 0.9,
          ),
          decoration: BoxDecoration(
            gradient: isMe
                ? LinearGradient(
                    colors: [
                      colorScheme.primary,
                      colorScheme.secondary.withValues(alpha: 0.84),
                    ],
                  )
                : null,
            color: isMe
                ? null
                : colorScheme.surfaceContainerHighest.withValues(alpha: 0.72),
            borderRadius: BorderRadius.only(
              topLeft: Radius.circular(normal * 1.25),
              topRight: Radius.circular(normal * 1.25),
              bottomLeft: Radius.circular(isMe ? normal * 1.25 : low * 0.4),
              bottomRight: Radius.circular(isMe ? low * 0.4 : normal * 1.25),
            ),
            border: Border.all(
              color: isMe
                  ? colorScheme.primary.withValues(alpha: 0.28)
                  : colorScheme.outline.withValues(alpha: 0.12),
            ),
            boxShadow: [
              BoxShadow(
                color: colorScheme.shadow.withValues(alpha: isMe ? 0.14 : 0.06),
                blurRadius: context.sized.height * 0.018,
                offset: Offset(0, low * 0.45),
              ),
            ],
          ),
          child: Column(
            crossAxisAlignment:
                isMe ? CrossAxisAlignment.end : CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if ((senderName?.trim().isNotEmpty ?? false) && !isMe) ...[
                Text(
                  senderName!.trim(),
                  style: theme.textTheme.labelLarge?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: colorScheme.primary,
                  ),
                ),
                SizedBox(height: low * 0.45),
              ],
              Text(
                message,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: isMe ? colorScheme.onPrimary : colorScheme.onSurface,
                  height: 1.45,
                ),
              ),
              SizedBox(height: low * 0.62),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    _formatDate(date),
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: isMe
                          ? colorScheme.onPrimary.withValues(alpha: 0.78)
                          : colorScheme.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                  if (isMe) ...[
                    SizedBox(width: low * 0.5),
                    _statusIcon(colorScheme),
                  ],
                ],
              ),
              if (isFailed)
                TextButton.icon(
                  onPressed: onRetry,
                  style: TextButton.styleFrom(
                    foregroundColor: colorScheme.onPrimary,
                    visualDensity: VisualDensity.compact,
                    padding: EdgeInsets.zero,
                  ),
                  icon: const Icon(Icons.refresh_rounded, size: 16),
                  label: const Text('Gönderilemedi · Tekrar dene'),
                ),
            ],
          ),
        ),
      ),
      ),
    );
  }

  Widget _statusIcon(ColorScheme colorScheme) {
    final color = colorScheme.onPrimary.withValues(alpha: 0.85);
    if (isFailed) return Icon(Icons.error_outline_rounded, size: 15, color: colorScheme.errorContainer);
    if (isPending) {
      return SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 1.6, color: color));
    }
    return Icon(isRead ? Icons.done_all_rounded : Icons.done_rounded, size: 15, color: isRead ? Colors.lightBlueAccent : color);
  }

  String _formatDate(String dateStr) {
    try {
      final dateTime = DateTime.parse(dateStr);
      return DateFormat('dd.MM.yyyy HH:mm').format(dateTime);
    } on FormatException {
      return dateStr;
    }
  }
}
