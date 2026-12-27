import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hipocapp/product/init/language/locale_keys.g.dart';
import 'package:hipocapp/product/service/entry_service.dart';
import 'package:hipocapp/product/state/container/product_satate_items.dart';
import 'package:hipocapp/product/utility/enums/app_permission.dart';

/// Removes an entry of any user. Only shown with [AppPermission.contentModerate].
class EntryDeleteButton extends StatefulWidget {
  const EntryDeleteButton({
    required this.entryId,
    required this.onDeleted,
    super.key,
  });

  final int entryId;

  /// Takes the entry out of the list on the page.
  final VoidCallback onDeleted;

  @override
  State<EntryDeleteButton> createState() => _EntryDeleteButtonState();
}

class _EntryDeleteButtonState extends State<EntryDeleteButton> {
  bool _isDeleting = false;

  Future<void> _delete() async {
    final messenger = ScaffoldMessenger.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(LocaleKeys.moderation_delete_entry_title.tr()),
        content: Text(LocaleKeys.moderation_delete_entry_message.tr()),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(LocaleKeys.general_button_cancel.tr()),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.error,
              foregroundColor: Theme.of(context).colorScheme.onError,
            ),
            onPressed: () => Navigator.pop(context, true),
            child: Text(LocaleKeys.general_button_delete.tr()),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    setState(() => _isDeleting = true);
    final response = await EntryService(ProductStateItems.productNetworkManager).deleteEntry(widget.entryId);
    final isDeleted = response?.isSuccess ?? false;
    messenger.showSnackBar(
      SnackBar(
        content: Text(
          isDeleted
              ? LocaleKeys.moderation_delete_entry_done.tr()
              : LocaleKeys.moderation_delete_entry_failed.tr(),
        ),
      ),
    );
    if (!mounted) return;
    setState(() => _isDeleting = false);
    if (isDeleted) widget.onDeleted();
  }

  @override
  Widget build(BuildContext context) {
    // The permissions arrive after the first entries when the app starts.
    return ValueListenableBuilder<Set<String>>(
      valueListenable: ProductStateItems.sessionManager.permissions,
      builder: (context, permissions, _) {
        if (!permissions.contains(AppPermission.contentModerate.value)) return const SizedBox.shrink();
        return IconButton(
          onPressed: _isDeleting ? null : _delete,
          tooltip: LocaleKeys.general_button_delete.tr(),
          icon: const Icon(Icons.delete_outline_rounded, size: 20),
          color: Theme.of(context).colorScheme.error,
        );
      },
    );
  }
}
