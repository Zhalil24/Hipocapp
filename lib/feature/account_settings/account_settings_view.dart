import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hipocapp/feature/moderation/view/group_requests_view.dart';
import 'package:hipocapp/feature/moderation/view/reports_view.dart';
import 'package:hipocapp/product/init/language/locale_keys.g.dart';
import 'package:hipocapp/product/service/push/push_permission.dart';
import 'package:hipocapp/product/state/container/product_satate_items.dart';
import 'package:hipocapp/product/utility/enums/app_permission.dart';
import 'package:vexana/vexana.dart';

/// Notifications, privacy, blocked users, sessions and account deletion; for moderators also their pages.
///
/// Notifications are opt-in: the system permission is asked only when the user taps
/// "Bildirimlere izin ver", and the device is registered with the API only after that.
class AccountSettingsView extends StatefulWidget {
  const AccountSettingsView({super.key, required this.onLoggedOut});

  /// Called after logout-everywhere or account deletion (go to the home/login page).
  final Future<void> Function() onLoggedOut;

  @override
  State<AccountSettingsView> createState() => _AccountSettingsViewState();
}

class _AccountSettingsViewState extends State<AccountSettingsView> {
  final _dio = ProductStateItems.productNetworkManager;
  Map<String, dynamic>? _preferences;
  List<Map<String, dynamic>> _blocked = [];
  bool _pushAllowed = false;

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  Future<void> _load() async {
    try {
      final prefs = await _dio.get<Map<String, dynamic>>('api/notifications/preferences');
      final blocked = await _dio.get<Map<String, dynamic>>('api/moderation/blocks');
      final allowed = await PushPermission.instance.isGranted();
      // The role may have changed since the app started.
      await ProductStateItems.sessionManager.loadPermissions();
      if (!mounted) return;
      setState(() {
        _preferences = prefs.data?['data'] as Map<String, dynamic>?;
        _blocked = ((blocked.data?['data'] as List<dynamic>?) ?? []).cast<Map<String, dynamic>>();
        _pushAllowed = allowed;
      });
    } on DioException {
      _show(LocaleKeys.settings_load_failed.tr());
    }
  }

  void _open(Widget page) {
    unawaited(Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page)));
  }

  void _show(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(message)));
  }

  Future<void> _savePreference(String key, bool value) async {
    final next = {...?_preferences, key: value};
    setState(() => _preferences = next);
    try {
      await _dio.put<Map<String, dynamic>>('api/notifications/preferences', data: next);
    } on DioException {
      _show(LocaleKeys.settings_save_failed.tr());
    }
  }

  Future<void> _askPushPermission() async {
    final granted = await PushPermission.instance.request();
    if (!mounted) return;
    setState(() => _pushAllowed = granted);
    _show(granted ? LocaleKeys.settings_push_on.tr() : LocaleKeys.settings_push_denied.tr());
  }

  Future<void> _unblock(int userId) async {
    try {
      await _dio.delete<Map<String, dynamic>>('api/moderation/blocks/$userId');
      setState(() => _blocked.removeWhere((b) => b['userId'] == userId));
    } on DioException {
      _show(LocaleKeys.settings_unblock_failed.tr());
    }
  }

  Future<void> _logoutEverywhere() async {
    final confirmed = await _confirm(LocaleKeys.settings_logout_all_title.tr(), LocaleKeys.settings_logout_all_message.tr());
    if (!confirmed) return;
    try {
      await _dio.post<Map<String, dynamic>>('api/user/LogoutAll');
    } on DioException {
      // Signing out here is still done below.
    }
    await ProductStateItems.productViewModel.onLogout();
    await widget.onLoggedOut();
  }

  Future<void> _deleteAccount() async {
    final passwordController = TextEditingController();
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(LocaleKeys.settings_delete_title.tr()),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(LocaleKeys.settings_delete_message.tr()),
            const SizedBox(height: 12),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: InputDecoration(labelText: LocaleKeys.settings_delete_password.tr()),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: Text(LocaleKeys.general_button_cancel.tr())),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
            onPressed: () => Navigator.pop(context, true),
            child: Text(LocaleKeys.settings_delete_confirm.tr()),
          ),
        ],
      ),
    );
    final password = passwordController.text;
    passwordController.dispose();
    if (confirmed != true) return;

    try {
      final response = await _dio.delete<Map<String, dynamic>>('api/user/me', data: {'password': password});
      if (response.data?['isSuccess'] == true) {
        await ProductStateItems.productViewModel.onLogout();
        await widget.onLoggedOut();
        return;
      }
      _show((response.data?['message'] as String?) ?? LocaleKeys.settings_delete_failed.tr());
    } on DioException catch (error) {
      final data = error.response?.data;
      _show(data is Map<String, dynamic> ? (data['message'] as String? ?? LocaleKeys.settings_delete_failed.tr()) : LocaleKeys.settings_delete_failed.tr());
    }
  }

  Future<bool> _confirm(String title, String message) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: Text(LocaleKeys.general_button_cancel.tr())),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: Text(LocaleKeys.settings_yes.tr())),
          ],
        ),
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final prefs = _preferences;
    final session = ProductStateItems.sessionManager;
    final canManageReports = session.hasPermission(AppPermission.reportsManage);
    final canManageGroups = session.hasPermission(AppPermission.chatGroupsManage);

    Widget section(String title) => Padding(
          padding: const EdgeInsets.fromLTRB(16, 24, 16, 8),
          child: Text(title, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w800, color: theme.colorScheme.primary)),
        );

    SwitchListTile toggle(String key, String title, [String? subtitle]) => SwitchListTile.adaptive(
          title: Text(title),
          subtitle: subtitle == null ? null : Text(subtitle),
          value: (prefs?[key] as bool?) ?? false,
          onChanged: prefs == null ? null : (value) => _savePreference(key, value),
        );

    return Scaffold(
      appBar: AppBar(title: Text(LocaleKeys.settings_title.tr())),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: prefs == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                key: const ValueKey('settings'),
                children: [
                  if (canManageReports || canManageGroups) section(LocaleKeys.moderation_title.tr()),
                  if (canManageReports)
                    ListTile(
                      leading: const Icon(Icons.flag_outlined),
                      title: Text(LocaleKeys.moderation_reports.tr()),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _open(const ReportsView()),
                    ),
                  if (canManageGroups)
                    ListTile(
                      leading: const Icon(Icons.group_add_outlined),
                      title: Text(LocaleKeys.moderation_group_requests.tr()),
                      trailing: const Icon(Icons.chevron_right_rounded),
                      onTap: () => _open(const GroupRequestsView()),
                    ),
                  section(LocaleKeys.settings_section_notifications.tr()),
                  if (!_pushAllowed)
                    ListTile(
                      leading: const Icon(Icons.notifications_active_outlined),
                      title: Text(LocaleKeys.settings_push_question.tr()),
                      trailing: FilledButton(onPressed: _askPushPermission, child: Text(LocaleKeys.settings_push_allow.tr())),
                    ),
                  toggle('notifyPrivateMessages', LocaleKeys.settings_notify_private.tr()),
                  toggle('notifyGroupMessages', LocaleKeys.settings_notify_group.tr()),
                  toggle('notificationPreview', LocaleKeys.settings_notify_preview.tr(), LocaleKeys.settings_notify_preview_hint.tr()),
                  section(LocaleKeys.settings_section_privacy.tr()),
                  toggle('showOnlineStatus', LocaleKeys.settings_show_online.tr()),
                  section(LocaleKeys.settings_section_blocked.tr()),
                  if (_blocked.isEmpty)
                    ListTile(title: Text(LocaleKeys.settings_nobody_blocked.tr()))
                  else
                    ..._blocked.map(
                      (b) => ListTile(
                        leading: const Icon(Icons.block_rounded),
                        title: Text('@${b['userName']}'),
                        trailing: TextButton(onPressed: () => _unblock(b['userId'] as int), child: Text(LocaleKeys.settings_unblock.tr())),
                      ),
                    ),
                  section(LocaleKeys.settings_section_sessions.tr()),
                  ListTile(
                    leading: const Icon(Icons.devices_other_rounded),
                    title: Text(LocaleKeys.settings_logout_all.tr()),
                    onTap: _logoutEverywhere,
                  ),
                  section(LocaleKeys.settings_section_account.tr()),
                  ListTile(
                    leading: Icon(Icons.delete_forever_rounded, color: theme.colorScheme.error),
                    title: Text(LocaleKeys.settings_delete_account.tr(), style: TextStyle(color: theme.colorScheme.error)),
                    onTap: _deleteAccount,
                  ),
                  const SizedBox(height: 32),
                ],
              ),
      ),
    );
  }
}
