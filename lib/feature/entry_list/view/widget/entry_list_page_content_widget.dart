import 'package:flutter/material.dart';
import 'package:gen/gen.dart';
import 'package:hipocapp/feature/entry_list/view/widget/entry_list_feed_widget.dart';

class EntryListPageContentWidget extends StatelessWidget {
  const EntryListPageContentWidget({
    required this.entries,
    required this.isLoading,
    required this.isLoggedIn,
    required this.userId,
    required this.onRefresh,
    required this.onEntryDeleted,
    super.key,
  });

  final List<EntryListModel> entries;
  final bool isLoading;
  final bool isLoggedIn;
  final int userId;
  final Future<void> Function() onRefresh;
  final ValueChanged<int?> onEntryDeleted;

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: onRefresh,
      child: CustomScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        slivers: [
          const SliverPadding(padding: EdgeInsets.only(top: 6)),
          EntryListFeedWidget(
            isLoading: isLoading,
            entries: entries,
            isLoggedIn: isLoggedIn,
            userId: userId,
            onEntryDeleted: onEntryDeleted,
          ),
          // Room for the "write" button, so it never covers the last entry.
          const SliverPadding(padding: EdgeInsets.only(bottom: 80)),
        ],
      ),
    );
  }
}
