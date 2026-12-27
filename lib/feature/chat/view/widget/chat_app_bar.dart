import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hipocapp/product/init/language/locale_keys.g.dart';
import 'package:hipocapp/product/widget/circle_avatar/custom_circle_avatar.dart';

class ChatAppBar extends StatelessWidget implements PreferredSizeWidget {
  const ChatAppBar({
    super.key,
    this.userName,
    this.groupName,
    this.photoURL,
    this.isOnline,
    this.showOnlineStatus = true,
    this.onProfileTap,
    this.actions,
  });

  final String? userName;
  final String? groupName;
  final String? photoURL;
  final bool? isOnline;

  /// False in groups.
  final bool showOnlineStatus;
  final VoidCallback? onProfileTap;

  /// E.g. the block / report menu of a private chat.
  final List<Widget>? actions;

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final subtitle = _subtitle();

    return AppBar(
      backgroundColor: colorScheme.surface,
      foregroundColor: colorScheme.onSurface,
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
      titleSpacing: 0,
      shape: Border(bottom: BorderSide(color: colorScheme.outlineVariant)),
      leading: IconButton(
        onPressed: () => context.router.maybePop(),
        tooltip: MaterialLocalizations.of(context).backButtonTooltip,
        icon: const Icon(Icons.arrow_back_rounded),
      ),
      actions: actions,
      title: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onProfileTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: Row(
            children: [
              CustomCircleAvatar(
                imageURL: photoURL ?? '',
                radius: 20,
                icon: showOnlineStatus ? Icons.person_rounded : Icons.groups_rounded,
                backgroundColor: colorScheme.primaryContainer,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _title(),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                    ),
                    if (subtitle != null)
                      Text(
                        subtitle,
                        style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _title() {
    for (final name in [userName, groupName]) {
      if (name != null && name.trim().isNotEmpty) return name.trim();
    }
    return LocaleKeys.chat_fallback_title.tr();
  }

  String? _subtitle() {
    if (!showOnlineStatus) return LocaleKeys.general_status_group_chat.tr();
    return (isOnline ?? false) ? LocaleKeys.general_status_online.tr() : null;
  }
}
