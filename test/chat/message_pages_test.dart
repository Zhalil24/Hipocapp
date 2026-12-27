import 'package:flutter_test/flutter_test.dart';
import 'package:gen/gen.dart';
import 'package:hipocapp/product/utility/chat/message_pages.dart';

MessageListModel _saved(int id, {String? clientId}) => MessageListModel(id: id, clientMessageId: clientId);

MessageListModel _sending(String clientId) => MessageListModel(clientMessageId: clientId, isPending: true);

List<MessageListModel> _merge(List<MessageListModel> current, List<MessageListModel> page, {bool isNewest = true}) => mergeMessages(
      current: current,
      page: page,
      idOf: (message) => message.id,
      clientIdOf: (message) => message.clientMessageId,
      pageSize: 3,
      isNewest: isNewest,
    );

void main() {
  test('a message from the API keeps its text, sender and read state', () {
    final message = MessageListModel.fromJson(const {
      'id': 7,
      'fromUserId': 1,
      'toUserId': 2,
      'messageText': 'Merhaba',
      'sentAt': '2026-12-28T10:00:00Z',
      'isRead': true,
      'clientMessageId': null,
    });

    expect(message.id, 7);
    expect(message.fromUserId, 1);
    expect(message.messageText, 'Merhaba');
    expect(message.isRead, true);
  });

  test('older messages go to the front and nothing is shown twice', () {
    final merged = _merge([_saved(4), _saved(5)], [_saved(2), _saved(3), _saved(4)], isNewest: false);

    expect(merged.map((message) => message.id), [2, 3, 4, 5]);
  });

  test('a message that is still being sent stays at the end', () {
    final merged = _merge([_saved(1), _sending('a')], [_saved(1), _saved(2)]);

    expect(merged.map((message) => message.id), [1, 2, null]);
  });

  test('a sent message replaces its own copy', () {
    final merged = _merge([_sending('a')], [_saved(1, clientId: 'a')]);

    expect(merged.map((message) => message.id), [1]);
  });

  test('after missing more than a page only the newest page is kept', () {
    final merged = _merge([_saved(1), _saved(2)], [_saved(10), _saved(11), _saved(12)]);

    expect(merged.map((message) => message.id), [10, 11, 12]);
  });
}
