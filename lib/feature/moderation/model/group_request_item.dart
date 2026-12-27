/// A user who wants to join a channel, as the chat API sends it.
class GroupRequestItem {
  const GroupRequestItem({
    required this.id,
    required this.userId,
    required this.groupId,
    required this.userName,
    required this.groupName,
    required this.requestedOn,
  });

  factory GroupRequestItem.fromJson(Map<String, dynamic> json) => GroupRequestItem(
        id: json['id'] as int,
        userId: json['userId'] as int? ?? 0,
        groupId: json['groupId'] as int? ?? 0,
        userName: json['userName'] as String? ?? '',
        groupName: json['groupName'] as String? ?? '',
        requestedOn: json['requestedOn'] as String?,
      );

  static const _approved = 2;
  static const _rejected = 3;

  final int id;
  final int userId;
  final int groupId;
  final String userName;
  final String groupName;
  final String? requestedOn;

  /// The answer to send back; the API expects the whole request with the new status.
  Map<String, dynamic> toAnswer({required bool isApproved}) => {
        'id': id,
        'userId': userId,
        'groupId': groupId,
        'requestedOn': requestedOn,
        'status': isApproved ? _approved : _rejected,
      };
}
