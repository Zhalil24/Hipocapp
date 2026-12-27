import 'dart:async';

import 'package:auto_route/annotations.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:gen/gen.dart';
import 'package:hipocapp/feature/introduction/view/mixin/introduction_mixin.dart';
import 'package:hipocapp/feature/introduction/view/widget/introduction_notification_preview.dart';
import 'package:hipocapp/feature/introduction/view/widget/introduction_page.dart';
import 'package:hipocapp/product/init/language/locale_keys.g.dart';
import 'package:hipocapp/product/state/base/base_state.dart';

/// Shown once, on the first start: three pages about the app and one that asks for notifications.
@RoutePage()
class IntroductionView extends StatefulWidget {
  const IntroductionView({super.key});

  @override
  State<IntroductionView> createState() => _IntroductionViewState();
}

class _IntroductionViewState extends BaseState<IntroductionView> with IntroductionMixin {
  @override
  Widget build(BuildContext context) {
    final showLater = isLastPage && !isPushAllowed;

    return PopScope(
      canPop: pageIndex == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) goToPage(pageIndex - 1);
      },
      child: Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              _buildHeader(),
              Expanded(
                child: PageView(
                  controller: pageController,
                  onPageChanged: onPageChanged,
                  children: [
                    IntroductionPage(
                      illustration: Assets.images.intro1.image(package: 'gen', excludeFromSemantics: true),
                      title: LocaleKeys.introduction_page_discover_title.tr(),
                      body: LocaleKeys.introduction_page_discover_body.tr(),
                    ),
                    IntroductionPage(
                      illustration: Assets.images.intro2.image(package: 'gen', excludeFromSemantics: true),
                      title: LocaleKeys.introduction_page_share_title.tr(),
                      body: LocaleKeys.introduction_page_share_body.tr(),
                    ),
                    IntroductionPage(
                      illustration: Assets.images.intro3.image(package: 'gen', excludeFromSemantics: true),
                      title: LocaleKeys.introduction_page_connect_title.tr(),
                      body: LocaleKeys.introduction_page_connect_body.tr(),
                    ),
                    IntroductionPage(
                      illustration: IntroductionNotificationPreview(isActive: isLastPage),
                      title: LocaleKeys.introduction_page_notify_title.tr(),
                      body: LocaleKeys.introduction_page_notify_body.tr(),
                    ),
                  ],
                ),
              ),
              _IntroductionDots(count: IntroductionMixin.pageCount, index: pageIndex),
              Padding(
                padding: const EdgeInsets.fromLTRB(24, 24, 24, 0),
                child: SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: isBusy ? null : () => unawaited(onPrimaryPressed()),
                    style: FilledButton.styleFrom(
                      // onPrimary is black in the dark theme and hard to read on primary.
                      foregroundColor: Colors.white,
                      minimumSize: const Size.fromHeight(54),
                      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                      textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
                    ),
                    child: Text(_primaryLabel()),
                  ),
                ),
              ),
              // Keeps its place on every page so the button above does not move.
              // (Visibility.maintain would leave the hidden button tappable.)
              Visibility(
                visible: showLater,
                maintainSize: true,
                maintainAnimation: true,
                maintainState: true,
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 8),
                  child: _buildTextButton(LocaleKeys.introduction_notify_later.tr(), isBusy ? null : finish),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 12, 0),
      child: Row(
        children: [
          SizedBox.square(
            dimension: 48,
            child: Assets.images.logo.image(package: 'gen', excludeFromSemantics: true),
          ),
          const Spacer(),
          // Skips the tour, not the notification question.
          Visibility(
            visible: !isLastPage,
            maintainSize: true,
            maintainAnimation: true,
            maintainState: true,
            child: _buildTextButton(
              LocaleKeys.introduction_skip.tr(),
              () async => goToPage(IntroductionMixin.pageCount - 1),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTextButton(String label, Future<void> Function()? onPressed) {
    return TextButton(
      onPressed: onPressed == null ? null : () => unawaited(onPressed()),
      style: TextButton.styleFrom(
        foregroundColor: Theme.of(context).colorScheme.onSurfaceVariant,
        minimumSize: const Size(64, 48),
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
      ),
      child: Text(label),
    );
  }

  String _primaryLabel() {
    if (!isLastPage) return LocaleKeys.introduction_next.tr();
    return isPushAllowed ? LocaleKeys.introduction_done.tr() : LocaleKeys.introduction_notify_allow.tr();
  }
}

class _IntroductionDots extends StatelessWidget {
  const _IntroductionDots({required this.count, required this.index});

  final int count;
  final int index;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final activeColor = theme.brightness == Brightness.dark ? Colors.white : theme.colorScheme.primary;

    return Semantics(
      label: '${index + 1} / $count',
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          for (var i = 0; i < count; i++)
            AnimatedContainer(
              duration: const Duration(milliseconds: 250),
              curve: Curves.easeOut,
              margin: const EdgeInsets.symmetric(horizontal: 4),
              width: i == index ? 24 : 8,
              height: 8,
              decoration: BoxDecoration(
                color: i == index ? activeColor : activeColor.withValues(alpha: 0.25),
                borderRadius: BorderRadius.circular(4),
              ),
            ),
        ],
      ),
    );
  }
}
