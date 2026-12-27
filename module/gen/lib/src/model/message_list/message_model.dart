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

  final int? id;

  final int? fromUserId;

  final int? toUserId;

  final String? messageText;

  final String? sentAt;

  final bool? isRead;

  /// Created on this device; a retried send with the same id is stored only once.
  final String? clientMessageId;

  /// Shown dimmed until the server confirmed the message.
  @JsonKey(includeFromJson: false, includeToJson: false)
  final bool isPending;

  @JsonKey(includeFromJson: false, includeToJson: false)
  final bool isFailed;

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
}
