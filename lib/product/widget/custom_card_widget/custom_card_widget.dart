import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hipocapp/product/init/language/locale_keys.g.dart';
import 'package:hipocapp/product/navigation/app_router.dart';
import 'package:hipocapp/product/state/base/base_state.dart';
import 'package:hipocapp/product/widget/custom_card_widget/entry_delete_button.dart';

class CustomCardWidget extends StatefulWidget {
  const CustomCardWidget({
    super.key,
    required this.title,
    required this.description,
    this.userName,
    this.date,
    this.userId,
    this.onTap,
    this.entryId,
    this.onDeleted,
    required this.isHomeCard,
  });

  final String title;
  final String description;
  final String? userName;
  final String? date;
  final int? userId;
  final bool isHomeCard;

  /// E.g. opens the title of the entry.
  final VoidCallback? onTap;

  /// With both, moderators can delete the entry.
  final int? entryId;
  final VoidCallback? onDeleted;

  @override
  State<CustomCardWidget> createState() => _CustomCardWidgetState();
}

class _CustomCardWidgetState extends BaseState<CustomCardWidget> {
  static const _collapsedLines = 6;

  bool isExpanded = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return Card(
      elevation: 0,
      color: isDark ? colorScheme.surfaceContainer : colorScheme.surface,
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
        side: BorderSide(color: colorScheme.outlineVariant),
      ),
      child: InkWell(
        onTap: widget.onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 14, 8, 6),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              if (widget.title.trim().isNotEmpty) ...[
                Text(
                  widget.title,
                  style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700, height: 1.25),
                ),
                const SizedBox(height: 6),
              ],
              Padding(
                padding: const EdgeInsets.only(right: 8),
                child: _buildDescription(theme),
              ),
              _buildFooter(theme),
            ],
          ),
        ),
      ),
    );
  }

  /// The "show more" button appears only when the text does not fit in the collapsed lines.
  Widget _buildDescription(ThemeData theme) {
    final style = theme.textTheme.bodyMedium?.copyWith(height: 1.5);

    return LayoutBuilder(
      builder: (context, constraints) {
        final painter = TextPainter(
          text: TextSpan(text: widget.description, style: style),
          maxLines: _collapsedLines,
          textDirection: Directionality.of(context),
          textScaler: MediaQuery.textScalerOf(context),
        )..layout(maxWidth: constraints.maxWidth);
        final isLong = painter.didExceedMaxLines;
        painter.dispose();

        return Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              widget.description,
              maxLines: isExpanded ? null : _collapsedLines,
              overflow: isExpanded ? null : TextOverflow.ellipsis,
              style: style,
            ),
            if (isLong)
              TextButton(
                onPressed: () => setState(() => isExpanded = !isExpanded),
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                child: Text(
                  isExpanded ? LocaleKeys.custom_card_hide.tr() : LocaleKeys.custom_card_show_more.tr(),
                ),
              ),
          ],
        );
      },
    );
  }

  Widget _buildFooter(ThemeData theme) {
    final colorScheme = theme.colorScheme;
    final metaStyle = theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant);
    final userName = widget.userName?.trim() ?? '';
    final date = _formatDate(widget.date);

    return ConstrainedBox(
      constraints: const BoxConstraints(minHeight: 48),
      child: Row(
        children: [
          Expanded(
            child: Row(
              children: [
                if (userName.isNotEmpty)
                  Flexible(
                    child: InkWell(
                      onTap: _canOpenProfile ? _openUserProfile : null,
                      borderRadius: BorderRadius.circular(8),
                      child: Padding(
                        padding: const EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          userName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: metaStyle?.copyWith(
                            color: _canOpenProfile ? colorScheme.primary : null,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ),
                  ),
                if (userName.isNotEmpty && date.isNotEmpty) const SizedBox(width: 12),
                if (date.isNotEmpty) Text(date, style: metaStyle),
              ],
            ),
          ),
          if (_canSendMessage)
            IconButton(
              onPressed: _openDirectChat,
              tooltip: LocaleKeys.custom_card_send_message.tr(),
              icon: const Icon(Icons.chat_bubble_outline_rounded, size: 20),
              color: colorScheme.primary,
            ),
          if (widget.entryId != null && widget.onDeleted != null)
            EntryDeleteButton(entryId: widget.entryId!, onDeleted: widget.onDeleted!),
        ],
      ),
    );
  }

  String _formatDate(String? value) {
    final date = DateTime.tryParse(value ?? '');
    return date == null ? '' : DateFormat('dd.MM.yyyy').format(date);
  }

  bool get _canOpenProfile {
    final targetUserId = widget.userId;
    final targetUserName = widget.userName?.trim() ?? '';
    return productViewModel.state.isLogin &&
        targetUserId != null &&
        targetUserId > 0 &&
        targetUserName.isNotEmpty;
  }

  bool get _canSendMessage {
    final targetUserId = widget.userId;
    final targetUserName = widget.userName?.trim() ?? '';
    final currentUserId = productViewModel.state.currentUserId;

    return widget.isHomeCard &&
        productViewModel.state.isLogin &&
        targetUserId != null &&
        targetUserId > 0 &&
        targetUserId != currentUserId &&
        targetUserName.isNotEmpty;
  }

  Future<void> _openUserProfile() async {
    if (!productViewModel.state.isLogin) {
      return;
    }

    final targetUserId = widget.userId;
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
        username: widget.userName,
      ),
    );
  }

  Future<void> _openDirectChat() async {
    final targetUserId = widget.userId;
    if (targetUserId == null || targetUserId <= 0) {
      return;
    }

    await context.router.push(
      ChatRoute(
        toUserId: targetUserId,
        toUserName: widget.userName ?? '',
        isOnline: false,
      ),
    );
  }
}
