/// A report by a user, as the moderation API sends it.
class ReportItem {
  const ReportItem({
    required this.id,
    required this.reporterUserName,
    required this.targetType,
    required this.targetId,
    required this.reason,
    required this.createdAt,
    required this.isResolved,
    this.targetUserId,
    this.targetUserName,
    this.targetText,
  });

  factory ReportItem.fromJson(Map<String, dynamic> json) => ReportItem(
        id: json['id'] as int,
        reporterUserName: json['reporterUserName'] as String? ?? '',
        targetType: json['targetType'] as String? ?? '',
        targetId: json['targetId'] as int? ?? 0,
        reason: json['reason'] as String? ?? '',
        createdAt: json['createdAt'] as String? ?? '',
        isResolved: json['resolvedAt'] != null,
        targetUserId: json['targetUserId'] as int?,
        targetUserName: json['targetUserName'] as String?,
        targetText: json['targetText'] as String?,
      );

  final int id;
  final String reporterUserName;

  /// "user", "message", "groupMessage" or "entry".
  final String targetType;
  final int targetId;
  final String reason;

  /// UTC, without a zone suffix.
  final String createdAt;
  final bool isResolved;

  /// Who was reported, or who wrote the reported entry.
  final int? targetUserId;
  final String? targetUserName;

  /// The reported entry.
  final String? targetText;

  ReportItem asResolved() => ReportItem(
        id: id,
        reporterUserName: reporterUserName,
        targetType: targetType,
        targetId: targetId,
        reason: reason,
        createdAt: createdAt,
        isResolved: true,
        targetUserId: targetUserId,
        targetUserName: targetUserName,
        targetText: targetText,
      );
}
