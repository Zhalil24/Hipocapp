import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hipocapp/product/init/language/locale_keys.g.dart';
import 'package:hipocapp/product/utility/validator/validator.dart';

/// The form for a new entry, shown in a bottom sheet above the keyboard.
class EntryListComposerWidget extends StatefulWidget {
  const EntryListComposerWidget({
    required this.controller,
    required this.onSubmit,
    super.key,
  });

  final TextEditingController controller;

  /// Returns null when the entry was sent (the sheet closes then), otherwise the error to show.
  final Future<String?> Function() onSubmit;

  @override
  State<EntryListComposerWidget> createState() => _EntryListComposerWidgetState();
}

class _EntryListComposerWidgetState extends State<EntryListComposerWidget> {
  final _formKey = GlobalKey<FormState>();
  bool _isSending = false;
  String? _error;

  Future<void> _submit() async {
    if (_isSending || !(_formKey.currentState?.validate() ?? false)) return;
    setState(() {
      _isSending = true;
      _error = null;
    });
    final error = await widget.onSubmit();
    if (!mounted) return;
    if (error == null) {
      Navigator.of(context).pop();
      return;
    }
    setState(() {
      _isSending = false;
      _error = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SingleChildScrollView(
      padding: EdgeInsets.fromLTRB(20, 0, 20, 20 + MediaQuery.viewInsetsOf(context).bottom),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              LocaleKeys.entry_list_composer_title.tr(),
              style: theme.textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: 16),
            TextFormField(
              controller: widget.controller,
              validator: Validators.notEmpty,
              autofocus: true,
              minLines: 4,
              maxLines: 8,
              textCapitalization: TextCapitalization.sentences,
              textInputAction: TextInputAction.newline,
              decoration: InputDecoration(
                hintText: LocaleKeys.entry_list_composer_hint.tr(),
                filled: true,
                fillColor: theme.colorScheme.surfaceContainerHigh,
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(16),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
            if (_error != null) ...[
              const SizedBox(height: 12),
              Text(
                _error!,
                style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.error),
              ),
            ],
            const SizedBox(height: 16),
            FilledButton(
              onPressed: _isSending ? null : _submit,
              style: FilledButton.styleFrom(minimumSize: const Size.fromHeight(50)),
              child: Text(
                _isSending ? LocaleKeys.general_button_sending.tr() : LocaleKeys.general_button_share.tr(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
