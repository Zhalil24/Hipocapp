import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hipocapp/product/init/application_initialize.dart';
import 'package:hipocapp/product/init/product_localization.dart';
import 'package:hipocapp/product/init/state_initialize.dart';
import 'package:hipocapp/product/init/theme/custom_dark_theme.dart';
import 'package:hipocapp/product/init/theme/custom_light_theme.dart';
import 'package:hipocapp/product/navigation/app_router.dart';
import 'package:hipocapp/product/service/push/push_permission.dart';
import 'package:hipocapp/product/state/container/product_satate_items.dart';
import 'package:hipocapp/product/state/view_model/product_view_model.dart';
import 'package:widgets/widgets.dart';

Future<void> main() async {
  await ApplicationInitialize().make();
  runApp(ProductLocalization(child: const StateInitialize(child: _MyApp())));
}

class _MyApp extends StatefulWidget {
  const _MyApp();

  @override
  State<_MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<_MyApp> with WidgetsBindingObserver {
  static final appRouter = AppRouter();

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    ProductStateItems.sessionManager.onSessionExpired = _onSessionExpired;
    _connectIfSignedIn();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// One live connection while signed in; it reconnects and resyncs when the app comes back.
  Future<void> _connectIfSignedIn() async {
    final user = await ProductStateItems.sessionManager.current();
    if (user != null && user.token.isNotEmpty) {
      unawaited(PushPermission.instance.registerDevice());
      await ProductStateItems.signalRService.startConnection();
      await ProductStateItems.sessionManager.loadPermissions();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      ProductStateItems.signalRService.onAppResumed();
    }
  }

  /// The refresh token was rejected: sign out and show the login page.
  Future<void> _onSessionExpired() async {
    await ProductStateItems.signalRService.stop();
    await ProductStateItems.productViewModel.onLogout(sessionExpired: true);
    await appRouter.replaceAll([const LoginRoute()]);
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: appRouter.config(),
      theme: CustomLightTheme().themedata,
      darkTheme: CustomDarkTheme().themedata,
      builder: CustomResponsive.build,
      themeMode: context.watch<ProductViewModel>().state.themeMode,
      localizationsDelegates: context.localizationDelegates,
      supportedLocales: context.supportedLocales,
      locale: context.locale,
      debugShowCheckedModeBanner: false,
    );
  }
}
