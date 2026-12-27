import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hipocapp/feature/moderation/model/report_item.dart';
import 'package:hipocapp/product/init/language/locale_keys.g.dart';
import 'package:hipocapp/product/navigation/app_router.dart';
import 'package:hipocapp/product/state/container/product_satate_items.dart';
import 'package:hipocapp/product/utility/date/chat_time.dart';
import 'package:vexana/vexana.dart';
import 'package:widgets/widgets.dart';

class ReportCardWidget extends StatefulWidget {
  const ReportCardWidget({
    required this.report,
    required this.onResolved,
    super.key,
  });

  final ReportItem report;
  final VoidCallback onResolved;

  @override
  State<ReportCardWidget> createState() => _ReportCardWidgetState();
}

class _ReportCardWidgetState extends State<ReportCardWidget> {
  bool _isSaving = false;

  Future<void> _resolve() async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isSaving = true);
    try {
      await ProductStateItems.productNetworkManager.post<Map<String, dynamic>>(
        'api/moderation/reports/${widget.report.id}/resolve',
      );
      messenger.showSnackBar(SnackBar(content: Text(LocaleKeys.moderation_resolved_done.tr())));
      widget.onResolved();
    } on DioException {
      messenger.showSnackBar(SnackBar(content: Text(LocaleKeys.moderation_action_failed.tr())));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  void _openProfile() {
    unawaited(
      context.router.push(
        ProfilRoute(userId: widget.report.targetUserId, username: widget.report.targetUserName),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final report = widget.report;
    final metaStyle = theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant);
    final createdAt = ChatTime.parse(report.createdAt);
    final userName = report.targetUserName ?? '';

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: AppSurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(child: Text(_targetLabel(report), style: metaStyle)),
                if (createdAt != null) Text(ChatTime.short(createdAt), style: metaStyle),
              ],
            ),
            if (userName.isNotEmpty)
              TextButton(
                onPressed: _openProfile,
                style: TextButton.styleFrom(padding: EdgeInsets.zero),
                child: Text('@$userName'),
              ),
            if (report.targetText != null)
              Container(
                width: double.infinity,
                margin: const EdgeInsets.only(bottom: 10),
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colorScheme.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  report.targetText!,
                  maxLines: 6,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodyMedium,
                ),
              ),
            const SizedBox(height: 4),
            Text(report.reason, style: theme.textTheme.bodyLarge?.copyWith(height: 1.4)),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: Text(
                    LocaleKeys.moderation_reported_by.tr(namedArgs: {'user': report.reporterUserName}),
                    style: metaStyle,
                  ),
                ),
                const SizedBox(width: 12),
                if (report.isResolved)
                  Text(LocaleKeys.moderation_resolved.tr(), style: metaStyle)
                else
                  FilledButton.tonal(
                    onPressed: _isSaving ? null : _resolve,
                    child: Text(LocaleKeys.moderation_resolve.tr()),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  String _targetLabel(ReportItem report) {
    final type = switch (report.targetType) {
      'user' => LocaleKeys.moderation_target_user.tr(),
      'entry' => LocaleKeys.moderation_target_entry.tr(),
      'message' => LocaleKeys.moderation_target_message.tr(),
      'groupMessage' => LocaleKeys.moderation_target_group_message.tr(),
      _ => report.targetType,
    };
    // The id helps only when there is no name to show.
    return report.targetUserName == null ? '$type #${report.targetId}' : type;
  }
}
