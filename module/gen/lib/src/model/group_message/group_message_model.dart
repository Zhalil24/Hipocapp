import 'package:json_annotation/json_annotation.dart';
import 'package:vexana/vexana.dart';
import 'package:equatable/equatable.dart';

part 'group_message_model.g.dart';

@JsonSerializable()
class GroupMessageModel extends INetworkModel<GroupMessageModel> with EquatableMixin {
  GroupMessageModel({
    this.id,
    this.clientMessageId,
    this.groupId,
    this.fromUserId,
    this.messageText,
    this.sentOn,
    this.fromUserName,
    this.isPending = false,
    this.isFailed = false,
  });

  factory GroupMessageModel.fromJson(Map<String, dynamic> json) => _$GroupMessageModelFromJson(json);

  final int? id;

  /// Created on this device; a retried send with the same id is stored only once.
  final String? clientMessageId;
  final int? fromUserId;
  final int? groupId;
  final String? messageText;
  final String? sentOn;
  final String? fromUserName;

  @JsonKey(includeFromJson: false, includeToJson: false)
  final bool isPending;

  @JsonKey(includeFromJson: false, includeToJson: false)
  final bool isFailed;

  @override
  List<Object?> get props => [id, clientMessageId, groupId, fromUserId, messageText, sentOn, fromUserName, isPending, isFailed];

  @override
  GroupMessageModel fromJson(Map<String, dynamic> json) => _$GroupMessageModelFromJson(json);

  @override
  Map<String, dynamic> toJson() => _$GroupMessageModelToJson(this);

  GroupMessageModel copyWith({
    int? id,
    String? clientMessageId,
    bool? isPending,
    bool? isFailed,
    int? groupId,
    int? fromUserId,
    String? messageText,
    String? sentOn,
    String? fromUserName,
  }) {
    return GroupMessageModel(
      id: id ?? this.id,
      clientMessageId: clientMessageId ?? this.clientMessageId,
      isPending: isPending ?? this.isPending,
      isFailed: isFailed ?? this.isFailed,
      groupId: groupId ?? this.groupId,
      fromUserId: fromUserId ?? this.fromUserId,
      messageText: messageText ?? this.messageText,
      sentOn: sentOn ?? this.sentOn,
      fromUserName: fromUserName ?? this.fromUserName,
    );
  }
}
