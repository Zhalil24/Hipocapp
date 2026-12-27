import 'package:easy_localization/easy_localization.dart';
import 'package:gen/gen.dart';
import 'package:hipocapp/feature/entry_list/view_model/state/entry_list_view_state.dart';
import 'package:hipocapp/product/init/language/locale_keys.g.dart';
import 'package:hipocapp/product/service/interface/entry_operation.dart';
import 'package:hipocapp/product/state/base/base_cuibt.dart';

/// Manage your home view business login-c
final class EntryListViewModel extends BaseCubit<EntryListViewState> {
  /// [LastEntryOperation] service
  EntryListViewModel({
    required EntryListOperation entryListOperation,
    required EntryOperation entryOperation,
  })  : _entryListOperation = entryListOperation,
        _entryOperation = entryOperation,
        super(EntryListViewState(
          isLoading: false,
          entryListModel: [],
        ));
  late final EntryListOperation _entryListOperation;
  late final EntryOperation _entryOperation;

  /// Clear service message
  void clearServiceMessage() {
    // copyWith cannot set null; without this the same message is not shown a second time.
    emit(
      EntryListViewState(
        isLoading: state.isLoading,
        entryListModel: state.entryListModel,
        entryModel: state.entryModel,
      ),
    );
  }

  /// Set service response
  void setServiceRespnonse(String? message) {
    emit(state.copyWith(serviceResponseMessage: message));
  }

  /// The entries of the title. [showLoading] is false for pull to refresh.
  Future<void> getEntryList(String name, {bool showLoading = true}) async {
    emit(state.copyWith(isLoading: showLoading));
    try {
      final entries = await _entryListOperation.getEntryList(name);
      emit(state.copyWith(entryListModel: entries));
    } finally {
      emit(state.copyWith(isLoading: false));
    }
  }

  /// Takes a deleted entry out of the list.
  void removeEntry(int? id) {
    emit(state.copyWith(entryListModel: state.entryListModel?.where((entry) => entry.id != id).toList()));
  }

  /// Sends an entry. Returns null when it was saved, otherwise what went wrong.
  Future<String?> createEntry(String title, String desc, int headerId, int userId) async {
    final response = await _entryOperation.createEntry(
      EntryModel(
        headerId: headerId,
        titleName: title,
        description: desc,
        isEntry: true,
        userId: userId,
      ),
    );
    final message = response?.message ?? '';
    if (response?.isSuccess != true) {
      return message.isEmpty ? LocaleKeys.entry_list_send_failed.tr() : message;
    }
    if (message.isNotEmpty) setServiceRespnonse(message);
    await getEntryList(title, showLoading: false);
    return null;
  }
}
