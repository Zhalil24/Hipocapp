import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hipocapp/product/init/language/locale_keys.g.dart';

class ChatComposerWidget extends StatelessWidget {
  const ChatComposerWidget({
    super.key,
    required this.controller,
    required this.focusNode,
    required this.isGroupConversation,
    required this.onSend,
    this.onChanged,
  });

  final TextEditingController controller;
  final FocusNode focusNode;
  final bool isGroupConversation;
  final Future<void> Function() onSend;

  /// Called while typing (the view model throttles the "typing…" signal).
  final VoidCallback? onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;

    return DecoratedBox(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        border: Border(top: BorderSide(color: colorScheme.outlineVariant)),
      ),
      child: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(12, 8, 8, 8),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: TextField(
                  controller: controller,
                  focusNode: focusNode,
                  minLines: 1,
                  maxLines: 5,
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (value) {
                    if (value.isNotEmpty) onChanged?.call();
                  },
                  decoration: InputDecoration(
                    hintText: isGroupConversation
                        ? LocaleKeys.chat_composer_hint_group.tr()
                        : LocaleKeys.chat_composer_hint_direct.tr(),
                    filled: true,
                    fillColor: colorScheme.surfaceContainerHigh,
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(24),
                      borderSide: BorderSide.none,
                    ),
                    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  ),
                  style: theme.textTheme.bodyLarge,
                ),
              ),
              const SizedBox(width: 6),
              IconButton.filled(
                onPressed: onSend,
                tooltip: LocaleKeys.general_button_send.tr(),
                iconSize: 22,
                style: IconButton.styleFrom(minimumSize: const Size.square(48)),
                icon: const Icon(Icons.send_rounded),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
