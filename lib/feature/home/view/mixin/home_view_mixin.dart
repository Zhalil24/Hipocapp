import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:hipocapp/feature/home/view/home_view.dart';
import 'package:hipocapp/feature/home/view_model/home_view_model.dart';
import 'package:hipocapp/product/service/content_service.dart';
import 'package:hipocapp/product/service/group_list_service.dart';
import 'package:hipocapp/product/service/last_entries_service.dart';
import 'package:hipocapp/product/service/manager/product_network_error_manager.dart';
import 'package:hipocapp/product/service/push/firebase_push.dart';
import 'package:hipocapp/product/service/push/push_permission.dart';
import 'package:hipocapp/product/service/random_entries_servise.dart';
import 'package:hipocapp/product/service/title_service.dart';
import 'package:hipocapp/product/service/update/app_update_checker.dart';
import 'package:hipocapp/product/state/base/base_state.dart';
import 'package:hipocapp/product/state/container/product_satate_items.dart';

mixin HomeViewMixin on BaseState<HomeView> {
  late final ProductNetworkErrorManager _productNetworkErrorManager;
  late final HomeViewModel _homeViewModel;
  late final TextEditingController textController;
  late final TextEditingController contentSearchController;
  late Timer? timer;

  HomeViewModel get homeViewModel => _homeViewModel;
  late final ScrollController scrollController = ScrollController();
  bool isBottomBarVisible = true;

  @override
  void initState() {
    super.initState();
    _productNetworkErrorManager = ProductNetworkErrorManager(context: context);
    ProductStateItems.productNetworkManager.listenErrorState(onErrorStatus: _productNetworkErrorManager.handleError);
    _homeViewModel = HomeViewModel(
        lastEntriesOperation: LastEntriesService(ProductStateItems.productNetworkManager),
        groupListOperation: GroupListService(ProductStateItems.productNetworkManager),
        randomEntryOperation: RandomEntriesService(ProductStateItems.productNetworkManager),
        contentOperation: ContentService(ProductStateItems.productNetworkManager),
        titleOperation: TitleService(ProductStateItems.productNetworkManager));
    _homeViewModel.changeEntries(true);
    textController = TextEditingController();
    contentSearchController = TextEditingController();
    // Groups are only for signed-in users.
    if (productViewModel.state.isLogin) unawaited(_homeViewModel.getGroupList());
    timer = null;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      unawaited(AppUpdateChecker.check(context));
      if (productViewModel.state.isLogin) unawaited(_startPush());
    });
  }

  /// Every signed-in start and every login ends here: opens the chat of a tapped notification
  /// and registers this phone for notifications.
  Future<void> _startPush() async {
    final route = (await FirebasePush.takeInitialMessage())?.route;
    if (route != null && mounted) unawaited(context.router.push(route));
    await PushPermission.instance.ensureRegistered();
  }

  @override
  void dispose() {
    textController.dispose();
    contentSearchController.dispose();
    scrollController.dispose();
    timer?.cancel();
    super.dispose();
  }
}
