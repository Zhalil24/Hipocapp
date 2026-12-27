import 'package:gen/gen.dart';
import 'package:hipocapp/product/service/interface/message_operation.dart';
import 'package:hipocapp/product/service/manager/product_service_path.dart';
import 'package:vexana/vexana.dart';

final class MessageService extends MessageOperation {
  MessageService(INetworkManager<EmptyModel> networkManager) : _networkManager = networkManager;

  final INetworkManager<EmptyModel> _networkManager;
  @override
  Future<List<MessageModel>?> getLastMessageFromUserId(int userId) async {
    final response = await _networkManager.send<MessageResponseModel, MessageResponseModel>(ProductServicePath.lastMessageList.value,
        parseModel: MessageResponseModel(),
        method: RequestType.GET,
        queryParameters: {
          'userId': userId,
        });

    return response.data?.messages;
  }

  @override
  Future<List<MessageListModel>?> getConversation(int otherUserId, {int? beforeId}) async {
    final response = await _networkManager.send<MessageListResponseModel, MessageListResponseModel>(
      ProductServicePath.conversation.value,
      parseModel: MessageListResponseModel(),
      method: RequestType.GET,
      queryParameters: {
        'otherUserId': otherUserId,
        'take': MessageOperation.pageSize,
        if (beforeId != null) 'beforeId': beforeId,
      },
    );
    return response.data?.messages;
  }

  @override
  Future<GroupResponseModel?> getGroups(int userId) async {
    final response = await _networkManager.send<GroupResponseModel, GroupResponseModel>(
      ProductServicePath.groups.value,
      parseModel: GroupResponseModel(),
      method: RequestType.GET,
      queryParameters: {
        'userId': userId,
      },
    );
    return response.data;
  }

  @override
  Future<List<GroupMessageModel>?> getGroupMessages(int groupId, {int? beforeId}) async {
    final response = await _networkManager.send<GroupMessageListResponseModel, GroupMessageListResponseModel>(
      ProductServicePath.groupMessages.value,
      parseModel: GroupMessageListResponseModel(),
      method: RequestType.GET,
      queryParameters: {
        'groupId': groupId,
        'take': MessageOperation.pageSize,
        if (beforeId != null) 'beforeId': beforeId,
      },
    );
    return response.data?.groupMessageModel;
  }
}
