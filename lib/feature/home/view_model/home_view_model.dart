import 'dart:async';

import 'package:gen/gen.dart';
import 'package:hipocapp/feature/home/view_model/state/home_view_state.dart';
import 'package:hipocapp/product/service/interface/content_operarion.dart';
import 'package:hipocapp/product/service/interface/entry_operation.dart';
import 'package:hipocapp/product/service/interface/group_list_operation.dart';
import 'package:hipocapp/product/service/interface/title_operation.dart';
import 'package:hipocapp/product/state/base/base_cuibt.dart';
import 'package:hipocapp/product/utility/enums/content_type.dart';

/// Manage your home view business login-c
final class HomeViewModel extends BaseCubit<HomeViewState> {
  /// [LastEntryOperation] service
  HomeViewModel({
    required LastEntryOperation lastEntriesOperation,
    required GroupListOperation groupListOperation,
    required ContentOperarion contentOperation,
    required RandomEntryOperation randomEntryOperation,
    required TitleOperation titleOperation,
  })  : _lastEntriesOperation = lastEntriesOperation,
        _groupListOperation = groupListOperation,
        _randomEntryOperation = randomEntryOperation,
        _contentOperarion = contentOperation,
        _titleOperation = titleOperation,
        super(HomeViewState(isLoading: false));
  late final LastEntryOperation _lastEntriesOperation;
  late final GroupListOperation _groupListOperation;
  late final RandomEntryOperation _randomEntryOperation;
  late final ContentOperarion _contentOperarion;
  late final TitleOperation _titleOperation;

  /// Number of the newest request; an older answer must not end its loading state.
  int _requestId = 0;

  /// Change entries to last entries or random entries.
  Future<void> changeEntries(bool isChange) async {
    emit(state.copyWith(
      isLastEntries: isChange,
      isRandomEntries: !isChange,
    ));

    if (isChange) {
      await getLastEntries();
    } else {
      await getRandomEntries();
    }
  }

  Future<void> getLastEntries({bool showLoading = true}) => _load(showLoading, () async {
        final entries = await _lastEntriesOperation.getLastEntries();
        emit(state.copyWith(lastEntries: entries));
        return entries != null;
      });

  Future<void> getRandomEntries({bool showLoading = true}) => _load(showLoading, () async {
        final entries = await _randomEntryOperation.getRandomEntries();
        emit(state.copyWith(randomEntries: entries));
        return entries != null;
      });

  /// Takes a deleted entry out of both lists.
  void removeEntry(int? id) {
    emit(
      state.copyWith(
        lastEntries: state.lastEntries?.where((entry) => entry.id != id).toList(),
        randomEntries: state.randomEntries?.where((entry) => entry.id != id).toList(),
      ),
    );
  }

  /// Pull to refresh and "try again": loads what is on screen again.
  Future<void> refresh({bool showLoading = false}) {
    if (state.contentType != ContentTypeEnum.home.value) {
      return getContentList(state.contentType, showLoading: showLoading);
    }
    return state.isLastEntries
        ? getLastEntries(showLoading: showLoading)
        : getRandomEntries(showLoading: showLoading);
  }

  /// Runs [request], which returns false when it failed, and keeps the loading and error state.
  Future<void> _load(bool showLoading, Future<bool> Function() request) async {
    final requestId = ++_requestId;
    emit(state.copyWith(isLoading: showLoading, hasError: false));
    var succeeded = false;
    try {
      succeeded = await request();
    } finally {
      if (requestId == _requestId) emit(state.copyWith(isLoading: false, hasError: !succeeded));
    }
  }

  /// Change contet type
  void handleNavigation(int index) {
    final contentTypes = <ContentTypeEnum>[
      ContentTypeEnum.home,
      ContentTypeEnum.getCampains,
      ContentTypeEnum.getJobAdvertisements,
      ContentTypeEnum.getThesisConsultation,
      ContentTypeEnum.getDraws,
    ];

    final selectedContentType = contentTypes[index];

    if (selectedContentType == ContentTypeEnum.home) {
      emit(
        state.copyWith(
          contentType: selectedContentType.value,
          contentSearchQuery: '',
          filteredContentModel: const [],
        ),
      );
      unawaited(refresh());
      return;
    }

    emit(
      state.copyWith(
        contentType: selectedContentType.value,
        contentSearchQuery: '',
        contentModel: const [],
        filteredContentModel: const [],
      ),
    );
    unawaited(getContentList(selectedContentType.value));
  }

  Future<void> getContentList(String contentName, {bool showLoading = true}) => _load(showLoading, () async {
        final content = await _contentOperarion.getContentList(contentName);
        // Another tab was opened in the meantime.
        if (state.contentType != contentName) return true;
        emit(
          state.copyWith(
            contentModel: content,
            filteredContentModel: content,
            contentSearchQuery: '',
          ),
        );
        return content != null;
      });

  void filterContentList(String query) {
    final normalizedQuery = query.trim().toLowerCase();
    final source = state.contentModel;

    if (normalizedQuery.isEmpty) {
      emit(
        state.copyWith(
          filteredContentModel: source,
          contentSearchQuery: '',
        ),
      );
      return;
    }

    final filtered = source.where((item) {
      final title = item.title?.toLowerCase() ?? '';
      return title.contains(normalizedQuery);
    }).toList();

    emit(
      state.copyWith(
        filteredContentModel: filtered,
        contentSearchQuery: query,
      ),
    );
  }

  /// Searches for entries by title name.
  Future<void> searchEntriesByTitleName(String name) async {
    emit(state.copyWith(isLoadingSearchbar: true));
    final resp = await _titleOperation.searchEntriesByTitleName(name);
    emit(state.copyWith(titleModel: resp?.titles));
    emit(state.copyWith(isLoadingSearchbar: false));
  }

  /// Clears the list of titles that are the result of a search by title name.
  void clearTitleResults() {
    emit(state.copyWith(titleModel: []));
  }

  /// The user's channels; the section stays hidden when there are none.
  Future<void> getGroupList() async {
    final groups = await _groupListOperation.getGroupList();
    emit(state.copyWith(groupListModel: groups ?? const []));
  }
}
