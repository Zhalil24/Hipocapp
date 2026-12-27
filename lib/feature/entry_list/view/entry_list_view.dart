import 'package:auto_route/auto_route.dart';
import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:hipocapp/feature/entry_list/view/mixin/entry_list_view_mixin.dart';
import 'package:hipocapp/feature/entry_list/view/widget/entry_list_background_widget.dart';
import 'package:hipocapp/feature/entry_list/view/widget/entry_list_composer_widget.dart';
import 'package:hipocapp/feature/entry_list/view/widget/entry_list_page_content_widget.dart';
import 'package:hipocapp/feature/entry_list/view_model/entry_list_view_model.dart';
import 'package:hipocapp/feature/entry_list/view_model/state/entry_list_view_state.dart';
import 'package:hipocapp/product/init/language/locale_keys.g.dart';
import 'package:hipocapp/product/navigation/app_router.dart';
import 'package:hipocapp/product/state/base/base_state.dart';
import 'package:hipocapp/product/utility/extension/service_snack_bar.dart';
import 'package:hipocapp/product/widget/appbar/custom_appbar_widget.dart';

@RoutePage()
class EntryListView extends StatefulWidget {
  const EntryListView({
    required this.titleName,
    required this.headerId,
    required this.userId,
    super.key,
  });

  final String titleName;
  final int headerId;
  final int userId;

  @override
  State<EntryListView> createState() => _EntryListViewState();
}

class _EntryListViewState extends BaseState<EntryListView>
    with EntryListViewMixin {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => entryListViewModel,
      child: BlocListener<EntryListViewModel, EntryListViewState>(
        listenWhen: (prev, curr) =>
            prev.serviceResponseMessage != curr.serviceResponseMessage &&
            curr.serviceResponseMessage != null,
        listener: (context, state) {
          final message = state.serviceResponseMessage;
          if (message != null) {
            ScaffoldMessenger.of(context).showSnackBar(
              createServiceSnackBar(message),
            );
            context.read<EntryListViewModel>().clearServiceMessage();
          }
        },
        child: Stack(
          children: [
            const Positioned.fill(
              child: EntryListBackgroundWidget(),
            ),
            Scaffold(
              backgroundColor: Colors.transparent,
              appBar: CustomAppBar(
                isDrawer: false,
                title: widget.titleName,
              ),
              // Without a category id (older server) an entry could not be saved.
              floatingActionButton: widget.headerId > 0
                  ? FloatingActionButton.extended(
                      onPressed: _openComposer,
                      icon: const Icon(Icons.edit_rounded),
                      label: Text(LocaleKeys.entry_list_write.tr()),
                    )
                  : null,
              body: BlocBuilder<EntryListViewModel, EntryListViewState>(
                builder: (context, state) {
                  return EntryListPageContentWidget(
                    entries: state.entryListModel ?? const [],
                    isLoading: state.isLoading,
                    isLoggedIn: productViewModel.state.isLogin,
                    userId: widget.userId,
                    onEntryDeleted: entryListViewModel.removeEntry,
                    onRefresh: () => entryListViewModel.getEntryList(widget.titleName, showLoading: false),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Guests are sent to the login page.
  Future<void> _openComposer() async {
    if (!productViewModel.state.isLogin) {
      await context.router.push(const LoginRoute());
      return;
    }
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => EntryListComposerWidget(
        controller: entryController,
        onSubmit: submitEntry,
      ),
    );
  }
}
