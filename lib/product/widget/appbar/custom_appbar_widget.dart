import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hipocapp/product/init/language/locale_keys.g.dart';
import 'package:hipocapp/product/navigation/app_router.dart';
import 'package:hipocapp/product/service/chat/chat_inbox.dart';
import 'package:hipocapp/product/state/base/base_state.dart';
import 'package:hipocapp/product/state/container/product_satate_items.dart';
import 'package:hipocapp/product/state/view_model/prodcut_state.dart';
import 'package:hipocapp/product/state/view_model/product_view_model.dart';

class CustomAppBar extends StatefulWidget implements PreferredSizeWidget {
  const CustomAppBar({
    super.key,
    this.isDrawer = true,
    this.showLeading = true,
    this.title,
  });

  final bool isDrawer;
  final bool showLeading;
  final String? title;

  @override
  State<CustomAppBar> createState() => _CustomAppBarState();

  @override
  Size get preferredSize => const Size.fromHeight(kToolbarHeight);
}

class _CustomAppBarState extends BaseState<CustomAppBar> {
  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = theme.brightness == Brightness.dark;

    return AppBar(
      backgroundColor: Colors.transparent,
      elevation: 0,
      centerTitle: true,
      iconTheme: IconThemeData(color: colorScheme.onSurface),
      systemOverlayStyle:
          isDark ? SystemUiOverlayStyle.light : SystemUiOverlayStyle.dark,
      title: Text(
        widget.title ?? '',
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: colorScheme.onSurface,
        ),
      ),
      leading: widget.showLeading
          ? widget.isDrawer
              ? IconButton(
                  icon: const Icon(Icons.menu),
                  onPressed: () => Scaffold.of(context).openDrawer(),
                  color: colorScheme.onSurface,
                )
              : IconButton(
                  icon: const Icon(Icons.arrow_back),
                  onPressed: () => context.router.maybePop(),
                  color: colorScheme.onSurface,
                )
          : null,
      actions: [
        BlocBuilder<ProductViewModel, ProdcutState>(
          buildWhen: (prev, curr) => prev.isLogin != curr.isLogin,
          builder: (context, state) {
            if (state.isLogin) {
              return Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: ValueListenableBuilder<UnreadCounts>(
                      valueListenable: ProductStateItems.chatInbox.unread,
                      builder: (context, unread, child) => Badge.count(
                        count: unread.total,
                        isLabelVisible: unread.total > 0,
                        backgroundColor: colorScheme.primary,
                        textColor: colorScheme.onPrimary,
                        child: child,
                      ),
                      child: const Icon(Icons.chat),
                    ),
                    onPressed: () =>
                        context.router.navigate(ChatUserListRoute()),
                    color: colorScheme.onSurface,
                  ),
                  IconButton(
                    icon: const Icon(Icons.person),
                    onPressed: () =>
                        context.router.navigate(ProfilRoute()),
                    color: colorScheme.onSurface,
                  ),
                ],
              );
            }
            return Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                TextButton(
                  onPressed: () => context.router.navigate(const LoginRoute()),
                  child: Text(LocaleKeys.custom_app_bar_login.tr()),
                ),
                TextButton(
                  onPressed: () =>
                      context.router.navigate(const RegisterRoute()),
                  child: Text(LocaleKeys.custom_app_bar_register.tr()),
                ),
              ],
            );
          },
        ),
      ],
    );
  }
}
