import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:flutter/material.dart';
import 'package:hipocapp/feature/introduction/view/introduction_view.dart';
import 'package:hipocapp/product/navigation/app_router.dart';
import 'package:hipocapp/product/service/push/push_permission.dart';
import 'package:hipocapp/product/state/base/base_state.dart';

mixin IntroductionMixin on BaseState<IntroductionView> {
  /// Discover, share, chat, notifications.
  static const pageCount = 4;
  static const _pageDuration = Duration(milliseconds: 350);

  final PageController pageController = PageController();
  int pageIndex = 0;

  /// Notifications are already on (always so before Android 13): the last page does not ask then.
  bool isPushAllowed = false;
  bool isBusy = false;

  bool get isLastPage => pageIndex == pageCount - 1;

  @override
  void initState() {
    super.initState();
    unawaited(_checkPushPermission());
  }

  @override
  void dispose() {
    pageController.dispose();
    super.dispose();
  }

  Future<void> _checkPushPermission() async {
    final allowed = await PushPermission.instance.isGranted();
    if (mounted) setState(() => isPushAllowed = allowed);
  }

  void onPageChanged(int index) => setState(() => pageIndex = index);

  void goToPage(int index) {
    if (MediaQuery.disableAnimationsOf(context)) {
      pageController.jumpToPage(index);
      return;
    }
    unawaited(pageController.animateToPage(index, duration: _pageDuration, curve: Curves.easeOutCubic));
  }

  /// "Continue" on the first pages; on the last one asks for permission, then leaves either way.
  Future<void> onPrimaryPressed() async {
    if (!isLastPage) {
      goToPage(pageIndex + 1);
      return;
    }
    if (isBusy) return;
    setState(() => isBusy = true);
    if (!isPushAllowed) await PushPermission.instance.request();
    await finish();
  }

  /// The home page is open to guests too.
  Future<void> finish() async {
    if (!mounted) return;
    await context.router.replace(const HomeRoute());
  }
}
