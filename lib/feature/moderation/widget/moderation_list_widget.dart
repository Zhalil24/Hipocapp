import 'dart:async';

import 'package:easy_localization/easy_localization.dart';
import 'package:flutter/material.dart';
import 'package:hipocapp/product/init/language/locale_keys.g.dart';
import 'package:vexana/vexana.dart';
import 'package:widgets/widgets.dart';

/// Changes an item in the list; null takes it out.
typedef ItemUpdater<T> = void Function(T? updated);

/// The list of the moderation pages: loads the next page at the end, pull to refresh, empty and error state.
class ModerationListWidget<T> extends StatefulWidget {
  const ModerationListWidget({
    required this.loadPage,
    required this.pageSize,
    required this.idOf,
    required this.itemBuilder,
    required this.emptyMessage,
    super.key,
  });

  /// Pages start at 0. May throw a [DioException].
  final Future<List<T>> Function(int page) loadPage;
  final int pageSize;
  final int Function(T item) idOf;
  final Widget Function(T item, ItemUpdater<T> update) itemBuilder;
  final String emptyMessage;

  @override
  State<ModerationListWidget<T>> createState() => _ModerationListWidgetState<T>();
}

class _ModerationListWidgetState<T> extends State<ModerationListWidget<T>> {
  List<T> _items = [];
  bool _hasMore = true;
  bool _hasError = false;
  bool _isLoading = false;

  Future<void> _load({bool restart = false}) async {
    if (_isLoading) return;
    _isLoading = true;
    try {
      // Handled items leave the list on the server too, so the next page follows from what is left here.
      final page = await widget.loadPage(restart ? 0 : _items.length ~/ widget.pageSize);
      if (!mounted) return;
      final known = restart ? <T>[] : _items;
      final knownIds = known.map(widget.idOf).toSet();
      final added = page.where((item) => !knownIds.contains(widget.idOf(item))).toList();
      setState(() {
        _items = [...known, ...added];
        _hasMore = page.length == widget.pageSize && added.isNotEmpty;
        _hasError = false;
      });
    } on DioException {
      if (mounted) setState(() => _hasError = true);
    } finally {
      _isLoading = false;
    }
  }

  void _update(T item, T? updated) {
    if (!mounted) return;
    final id = widget.idOf(item);
    setState(() {
      _items = [
        for (final current in _items)
          if (widget.idOf(current) != id) current else if (updated != null) updated,
      ];
    });
  }

  @override
  Widget build(BuildContext context) {
    return RefreshIndicator(
      onRefresh: () => _load(restart: true),
      child: ListView.builder(
        physics: const AlwaysScrollableScrollPhysics(),
        padding: const EdgeInsets.symmetric(vertical: 8),
        itemCount: _items.length + 1,
        itemBuilder: (context, index) {
          if (index == _items.length) return _buildEnd();
          final item = _items[index];
          return KeyedSubtree(
            key: ValueKey(widget.idOf(item)),
            child: widget.itemBuilder(item, (updated) => _update(item, updated)),
          );
        },
      ),
    );
  }

  /// Below the last item: the next page, an error or the empty state.
  Widget _buildEnd() {
    if (_hasError) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: AppEmptyStateCard(
          icon: Icons.wifi_off_rounded,
          title: LocaleKeys.home_load_failed_title.tr(),
          message: LocaleKeys.home_load_failed_message.tr(),
          actionLabel: LocaleKeys.general_button_retry.tr(),
          onAction: () => setState(() {
            _hasError = false;
            _hasMore = true;
          }),
        ),
      );
    }
    if (_hasMore) {
      unawaited(_load());
      return const Padding(
        padding: EdgeInsets.all(32),
        child: Center(child: CircularProgressIndicator()),
      );
    }
    if (_items.isEmpty) {
      return Padding(
        padding: const EdgeInsets.all(20),
        child: AppEmptyStateCard(
          icon: Icons.task_alt_rounded,
          title: LocaleKeys.moderation_empty_title.tr(),
          message: widget.emptyMessage,
        ),
      );
    }
    return const SizedBox.shrink();
  }
}
