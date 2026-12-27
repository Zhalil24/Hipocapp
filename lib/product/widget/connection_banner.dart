import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hipocapp/product/hub/signalr_service.dart';
import 'package:hipocapp/product/init/language/locale_keys.g.dart';
import 'package:hipocapp/product/state/container/product_satate_items.dart';

/// A thin bar while the live connection is down. Waits two seconds before showing,
/// so a quick reconnect does not flash on screen.
class ConnectionBanner extends StatefulWidget {
  const ConnectionBanner({super.key});

  @override
  State<ConnectionBanner> createState() => _ConnectionBannerState();
}

class _ConnectionBannerState extends State<ConnectionBanner> {
  bool _visible = false;
  Future<void>? _pending;

  @override
  Widget build(BuildContext context) {
    final service = ProductStateItems.signalRService;
    return StreamBuilder<ChatConnectionStatus>(
      stream: service.statusStream,
      initialData: service.status,
      builder: (context, snapshot) {
        final down = snapshot.data == ChatConnectionStatus.reconnecting;
        if (!down) {
          _visible = false;
          _pending = null;
        } else if (!_visible && _pending == null) {
          _pending = Future<void>.delayed(const Duration(seconds: 2), () {
            if (mounted && service.status == ChatConnectionStatus.reconnecting) setState(() => _visible = true);
            _pending = null;
          });
        }
        final colorScheme = Theme.of(context).colorScheme;
        return AnimatedSize(
          duration: const Duration(milliseconds: 250),
          curve: Curves.easeOut,
          child: _visible && down
              ? Container(
                  width: double.infinity,
                  color: colorScheme.tertiaryContainer,
                  padding: const EdgeInsets.symmetric(vertical: 6, horizontal: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      SizedBox(width: 12, height: 12, child: CircularProgressIndicator(strokeWidth: 1.8, color: colorScheme.onTertiaryContainer)),
                      const SizedBox(width: 8),
                      Text(
                        LocaleKeys.chat_reconnecting.tr(),
                        style: Theme.of(context).textTheme.labelMedium?.copyWith(color: colorScheme.onTertiaryContainer),
                      ),
                    ],
                  ),
                )
              : const SizedBox.shrink(),
        );
      },
    );
  }
}
