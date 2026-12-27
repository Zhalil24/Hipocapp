import 'package:equatable/equatable.dart';
import 'package:gen/gen.dart';

final class HomeViewState extends Equatable {
  HomeViewState(
      {required this.isLoading,
      this.lastEntries = const [],
      this.groupListModel,
      this.hasError = false,
      this.randomEntries = const [],
      this.isLastEntries = false,
      this.isRandomEntries = false,
      this.isLoadingSearchbar = false,
      this.contentType = 'Anasayfa',
      this.titleModel = const [],
      this.contentModel = const [],
      this.filteredContentModel = const [],
      this.contentSearchQuery = ''});

  final bool isLoading;
  final bool isLoadingSearchbar;

  /// The last request failed (e.g. no internet).
  final bool hasError;
  final bool isLastEntries;
  final bool isRandomEntries;
  final List<LastEntriesModel>? lastEntries;
  final List<RandomEntriesModel>? randomEntries;
  final List<ContentModel> contentModel;
  final List<ContentModel> filteredContentModel;
  final String contentSearchQuery;
  final List<TitleModel> titleModel;
  final String contentType;

  /// Null until loaded.
  final List<GroupListModel>? groupListModel;

  @override
  List<Object?> get props => [
        isLoading,
        hasError,
        lastEntries,
        isLastEntries,
        groupListModel,
        isRandomEntries,
        randomEntries,
        contentType,
        contentModel,
        filteredContentModel,
        contentSearchQuery,
        titleModel,
        isLoadingSearchbar,
      ];

  HomeViewState copyWith(
      {bool? isLoading,
      bool? hasError,
      List<LastEntriesModel>? lastEntries,
      List<RandomEntriesModel>? randomEntries,
      List<GroupListModel>? groupListModel,
      bool? isLastEntries,
      bool? isRandomEntries,
      List<ContentModel>? contentModel,
      List<ContentModel>? filteredContentModel,
      List<TitleModel>? titleModel,
      bool? isLoadingSearchbar,
      String? contentType,
      String? contentSearchQuery}) {
    return HomeViewState(
        isLoading: isLoading ?? this.isLoading,
        hasError: hasError ?? this.hasError,
        isLoadingSearchbar: isLoadingSearchbar ?? this.isLoadingSearchbar,
        lastEntries: lastEntries ?? this.lastEntries,
        contentType: contentType ?? this.contentType,
        isLastEntries: isLastEntries ?? this.isLastEntries,
        isRandomEntries: isRandomEntries ?? this.isRandomEntries,
        randomEntries: randomEntries ?? this.randomEntries,
        titleModel: titleModel ?? this.titleModel,
        groupListModel: groupListModel ?? this.groupListModel,
        contentModel: contentModel ?? this.contentModel,
        filteredContentModel: filteredContentModel ?? this.filteredContentModel,
        contentSearchQuery: contentSearchQuery ?? this.contentSearchQuery);
  }
}
