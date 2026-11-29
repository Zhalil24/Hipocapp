import 'package:json_annotation/json_annotation.dart';
import 'package:vexana/vexana.dart';
import 'package:equatable/equatable.dart';

part 'message_model.g.dart';

@JsonSerializable()
class MessageListModel extends INetworkModel<MessageListModel> with EquatableMixin {
  MessageListModel({
    this.id,
    this.fromUserId,
    this.toUserId,
    this.messageText,
    this.sentAt,
    this.isRead,
    this.clientMessageId,
    this.isPending = false,
    this.isFailed = false,
  });

  factory MessageListModel.fromJson(Map<String, dynamic> json) => _$MessageListModelFromJson(json);

  @JsonKey(name: 'Id')
  final int? id;

  @JsonKey(name: 'FromUserId')
  final int? fromUserId;

  @JsonKey(name: 'ToUserId')
  final int? toUserId;

  @JsonKey(name: 'MessageText')
  final String? messageText;

  @JsonKey(name: 'SentAt')
  final String? sentAt;

  @JsonKey(name: 'IsRead')
  final bool? isRead;

  /// Created on this device; a retried send with the same id is stored only once.
  @JsonKey(name: 'ClientMessageId')
  final String? clientMessageId;

  /// Shown dimmed until the server confirmed the message.
  @JsonKey(includeFromJson: false, includeToJson: false)
  final bool isPending;

  @JsonKey(includeFromJson: false, includeToJson: false)
  final bool isFailed;

  /// Builds a message from a SignalR event or a sync answer, which use camelCase names.
  static MessageListModel fromCamelCase(Map<String, dynamic> json) => MessageListModel(
        id: json['id'] as int?,
        fromUserId: json['fromUserId'] as int?,
        toUserId: json['toUserId'] as int?,
        messageText: json['messageText']?.toString(),
        sentAt: json['sentAt']?.toString(),
        isRead: json['isRead'] as bool?,
        clientMessageId: json['clientMessageId']?.toString(),
      );

  @override
  List<Object?> get props => [id, fromUserId, toUserId, messageText, sentAt, isRead, clientMessageId, isPending, isFailed];

  @override
  MessageListModel fromJson(Map<String, dynamic> json) => _$MessageListModelFromJson(json);

  @override
  Map<String, dynamic> toJson() => _$MessageListModelToJson(this);

  MessageListModel copyWith({
    int? id,
    int? fromUserId,
    int? toUserId,
    String? messageText,
    String? sentAt,
    bool? isRead,
    String? clientMessageId,
    bool? isPending,
    bool? isFailed,
  }) {
    return MessageListModel(
      id: id ?? this.id,
      fromUserId: fromUserId ?? this.fromUserId,
      toUserId: toUserId ?? this.toUserId,
      messageText: messageText ?? this.messageText,
      sentAt: sentAt ?? this.sentAt,
      isRead: isRead ?? this.isRead,
      clientMessageId: clientMessageId ?? this.clientMessageId,
      isPending: isPending ?? this.isPending,
      isFailed: isFailed ?? this.isFailed,
    );
  }

  void add(MessageListModel message) {}
}
