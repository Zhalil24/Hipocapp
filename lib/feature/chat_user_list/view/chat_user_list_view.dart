import 'dart:async';

import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:gen/gen.dart';
import 'package:hipocapp/feature/chat_user_list/view/mixin/chat_user_list_view_mixin.dart';
import 'package:hipocapp/feature/chat_user_list/view/widget/chat_user_list_background_widget.dart';
import 'package:hipocapp/feature/chat_user_list/view/widget/chat_user_list_page_content_widget.dart';
import 'package:hipocapp/feature/chat_user_list/view_model/chat_user_list_view_model.dart';
import 'package:hipocapp/feature/chat_user_list/view_model/state/chat_user_list_view_state.dart';
import 'package:hipocapp/product/init/language/locale_keys.g.dart';
import 'package:hipocapp/product/navigation/app_router.dart';
import 'package:hipocapp/product/service/chat/chat_inbox.dart';
import 'package:hipocapp/product/state/base/base_state.dart';
import 'package:hipocapp/product/state/container/product_satate_items.dart';
import 'package:hipocapp/product/utility/enums/chat_tab_type.dart';
import 'package:hipocapp/product/widget/appbar/custom_appbar_widget.dart';

@RoutePage()
class ChatUserListView extends StatefulWidget {
  const ChatUserListView({
    super.key,
    this.tab,
    this.query,
  });

  final ChatTabType? tab;
  final String? query;

  @override
  State<ChatUserListView> createState() => _ChatUserListViewState();
}

class _ChatUserListViewState extends BaseState<ChatUserListView>
    with ChatUserListViewMixin {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => chatUserListViewModel,
      child: Stack(
        children: [
          const Positioned.fill(
            child: ChatUserListBackgroundWidget(),
          ),
          Scaffold(
            backgroundColor: Colors.transparent,
            appBar: CustomAppBar(
              isDrawer: false,
              title: LocaleKeys.chat_user_list_title.tr(),
            ),
            body: BlocBuilder<ChatUserListViewModel, ChatUserListViewState>(
              builder: (context, state) {
                return ValueListenableBuilder<UnreadCounts>(
                  valueListenable: ProductStateItems.chatInbox.unread,
                  builder: (context, unread, _) => ChatUserListPageContentWidget(
                    state: state,
                    unread: unread,
                    onTabChanged: _handleTabChanged,
                    onUserSelected: _openChat,
                    onGroupSelected: _openGroupChat,
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }

  void _handleTabChanged(ChatTabType tab) {
    unawaited(chatUserListViewModel.changeTabAndLoad(tab));
  }

  Future<void> _openChat(ProfileModel profile) async {
    final targetUserId = profile.id;
    if (targetUserId == null || targetUserId <= 0) {
      return;
    }

    await context.router.push(
      ChatRoute(
        isOnline: profile.isOnline ?? false,
        toUserId: targetUserId,
        toUserName: profile.username ?? '',
        photoURL: profile.photoURL,
        manageSignalRLifecycle: false,
      ),
    );
    if (!mounted) return;
    // Messages sent from this phone do not come back as an event.
    unawaited(chatUserListViewModel.refreshLastMessages());
  }

  Future<void> _openGroupChat(GroupModel group) async {
    await context.router.push(
      ChatRoute(
        groupId: group.id,
        groupName: group.groupName,
        manageSignalRLifecycle: false,
      ),
    );
  }
}
