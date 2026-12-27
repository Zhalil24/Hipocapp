import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hipocapp/feature/moderation/model/group_request_item.dart';
import 'package:hipocapp/product/init/language/locale_keys.g.dart';
import 'package:hipocapp/product/state/container/product_satate_items.dart';
import 'package:vexana/vexana.dart';
import 'package:widgets/widgets.dart';

class GroupRequestCardWidget extends StatefulWidget {
  const GroupRequestCardWidget({
    required this.request,
    required this.onAnswered,
    super.key,
  });

  final GroupRequestItem request;
  final VoidCallback onAnswered;

  @override
  State<GroupRequestCardWidget> createState() => _GroupRequestCardWidgetState();
}

class _GroupRequestCardWidgetState extends State<GroupRequestCardWidget> {
  bool _isSaving = false;

  Future<void> _answer({required bool isApproved}) async {
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _isSaving = true);
    try {
      final response = await ProductStateItems.productNetworkManager.put<Map<String, dynamic>>(
        'api/chat/UpdateToRequestGroup',
        data: widget.request.toAnswer(isApproved: isApproved),
      );
      final isSaved = response.data?['isSuccess'] == true;
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            !isSaved
                ? LocaleKeys.moderation_action_failed.tr()
                : isApproved
                    ? LocaleKeys.moderation_approved.tr()
                    : LocaleKeys.moderation_rejected.tr(),
          ),
        ),
      );
      if (isSaved) widget.onAnswered();
    } on DioException {
      messenger.showSnackBar(SnackBar(content: Text(LocaleKeys.moderation_action_failed.tr())));
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final request = widget.request;
    final requestedOn = DateTime.tryParse(request.requestedOn ?? '');

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: AppSurfaceCard(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '@${request.userName}',
                    style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700),
                  ),
                ),
                if (requestedOn != null)
                  Text(
                    DateFormat('dd.MM.yyyy').format(requestedOn),
                    style: theme.textTheme.bodySmall?.copyWith(color: colorScheme.onSurfaceVariant),
                  ),
              ],
            ),
            const SizedBox(height: 4),
            Text(
              LocaleKeys.moderation_wants_to_join.tr(namedArgs: {'group': request.groupName}),
              style: theme.textTheme.bodyMedium?.copyWith(color: colorScheme.onSurfaceVariant),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _isSaving ? null : () => _answer(isApproved: false),
                    child: Text(LocaleKeys.moderation_reject.tr()),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: FilledButton(
                    onPressed: _isSaving ? null : () => _answer(isApproved: true),
                    child: Text(LocaleKeys.moderation_approve.tr()),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
