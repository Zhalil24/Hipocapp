import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hipocapp/feature/entry_list/view/entry_list_view.dart';
import 'package:hipocapp/feature/entry_list/view_model/entry_list_view_model.dart';
import 'package:hipocapp/product/init/language/locale_keys.g.dart';
import 'package:hipocapp/product/service/entry_list_service.dart';
import 'package:hipocapp/product/service/entry_service.dart';
import 'package:hipocapp/product/service/manager/product_network_error_manager.dart';
import 'package:hipocapp/product/state/base/base_state.dart';
import 'package:hipocapp/product/state/container/product_satate_items.dart';

mixin EntryListViewMixin on BaseState<EntryListView> {
  late final ProductNetworkErrorManager _productNetworkErrorManager;
  late final EntryListViewModel _entryListViewModel;
  late final TextEditingController entryController;

  EntryListViewModel get entryListViewModel => _entryListViewModel;

  @override
  void initState() {
    super.initState();
    _productNetworkErrorManager = ProductNetworkErrorManager(context: context);
    ProductStateItems.productNetworkManager.listenErrorState(
      onErrorStatus: _productNetworkErrorManager.handleError,
    );
    _entryListViewModel = EntryListViewModel(
      entryListOperation:
          EntryListService(ProductStateItems.productNetworkManager),
      entryOperation: EntryService(ProductStateItems.productNetworkManager),
    );
    entryController = TextEditingController();
    unawaited(_entryListViewModel.getEntryList(widget.titleName));
  }

  /// Returns null when the entry was sent, otherwise the message to show in the form.
  Future<String?> submitEntry() async {
    final currentUserId = productViewModel.state.currentUserId;
    if (currentUserId == null) return LocaleKeys.entry_list_send_failed.tr();

    final error = await entryListViewModel.createEntry(
      widget.titleName,
      entryController.text.trim(),
      widget.headerId,
      currentUserId,
    );
    if (error == null && mounted) entryController.clear();
    return error;
  }

  @override
  void dispose() {
    entryController.dispose();
    super.dispose();
  }
}
