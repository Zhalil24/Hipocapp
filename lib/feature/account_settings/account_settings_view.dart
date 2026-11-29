import 'dart:async';

import 'package:flutter/material.dart';
import 'package:hipocapp/product/service/push/push_permission.dart';
import 'package:hipocapp/product/state/container/product_satate_items.dart';
import 'package:vexana/vexana.dart';

/// Notifications, privacy, blocked users, sessions and account deletion.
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
      if (!mounted) return;
      setState(() {
        _preferences = prefs.data?['data'] as Map<String, dynamic>?;
        _blocked = ((blocked.data?['data'] as List<dynamic>?) ?? []).cast<Map<String, dynamic>>();
        _pushAllowed = allowed;
      });
    } on DioException {
      _show('Ayarlar yüklenemedi.');
    }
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
      _show('Ayar kaydedilemedi.');
    }
  }

  Future<void> _askPushPermission() async {
    final granted = await PushPermission.instance.request();
    if (!mounted) return;
    setState(() => _pushAllowed = granted);
    _show(granted ? 'Bildirimler açıldı.' : 'İzin verilmedi. Telefon ayarlarından açabilirsiniz.');
  }

  Future<void> _unblock(int userId) async {
    try {
      await _dio.delete<Map<String, dynamic>>('api/moderation/blocks/$userId');
      setState(() => _blocked.removeWhere((b) => b['userId'] == userId));
    } on DioException {
      _show('Engel kaldırılamadı.');
    }
  }

  Future<void> _logoutEverywhere() async {
    final confirmed = await _confirm('Tüm cihazlardan çıkış', 'Bütün cihazlardaki oturumlar kapatılsın mı?');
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
        title: const Text('Hesabı sil'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Kişisel bilgileriniz silinir ve hesabınız kapatılır. Yazdıklarınız "Silinmiş Kullanıcı" adıyla kalır. Bu işlem geri alınamaz.'),
            const SizedBox(height: 12),
            TextField(
              controller: passwordController,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Onay için şifreniz'),
            ),
          ],
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Vazgeç')),
          FilledButton(
            style: FilledButton.styleFrom(backgroundColor: Theme.of(context).colorScheme.error),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Kalıcı olarak sil'),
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
      _show((response.data?['message'] as String?) ?? 'Hesap silinemedi.');
    } on DioException catch (error) {
      final data = error.response?.data;
      _show(data is Map<String, dynamic> ? (data['message'] as String? ?? 'Hesap silinemedi.') : 'Hesap silinemedi.');
    }
  }

  Future<bool> _confirm(String title, String message) async =>
      await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: Text(title),
          content: Text(message),
          actions: [
            TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('Vazgeç')),
            FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Evet')),
          ],
        ),
      ) ??
      false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final prefs = _preferences;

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
      appBar: AppBar(title: const Text('Hesap ayarları')),
      body: AnimatedSwitcher(
        duration: const Duration(milliseconds: 250),
        child: prefs == null
            ? const Center(child: CircularProgressIndicator())
            : ListView(
                key: const ValueKey('settings'),
                children: [
                  section('Bildirimler'),
                  if (!_pushAllowed)
                    ListTile(
                      leading: const Icon(Icons.notifications_active_outlined),
                      title: const Text('Yeni mesajlarda bildirim almak ister misiniz?'),
                      trailing: FilledButton(onPressed: _askPushPermission, child: const Text('İzin ver')),
                    ),
                  toggle('notifyPrivateMessages', 'Özel mesaj bildirimleri'),
                  toggle('notifyGroupMessages', 'Grup mesajı bildirimleri'),
                  toggle('notificationPreview', 'Bildirimde mesaj içeriğini göster', "Kapalıyken sadece 'Yeni mesajınız var' yazar"),
                  section('Gizlilik'),
                  toggle('showOnlineStatus', 'Çevrimiçi durumumu göster'),
                  section('Engellenen kullanıcılar'),
                  if (_blocked.isEmpty)
                    const ListTile(title: Text('Engellediğiniz kimse yok.'))
                  else
                    ..._blocked.map(
                      (b) => ListTile(
                        leading: const Icon(Icons.block_rounded),
                        title: Text('@${b['userName']}'),
                        trailing: TextButton(onPressed: () => _unblock(b['userId'] as int), child: const Text('Engeli kaldır')),
                      ),
                    ),
                  section('Oturumlar'),
                  ListTile(
                    leading: const Icon(Icons.devices_other_rounded),
                    title: const Text('Tüm cihazlardan çıkış yap'),
                    onTap: _logoutEverywhere,
                  ),
                  section('Hesap'),
                  ListTile(
                    leading: Icon(Icons.delete_forever_rounded, color: theme.colorScheme.error),
                    title: Text('Hesabımı sil', style: TextStyle(color: theme.colorScheme.error)),
                    onTap: _deleteAccount,
                  ),
                  const SizedBox(height: 32),
                ],
              ),
      ),
    );
  }
}
