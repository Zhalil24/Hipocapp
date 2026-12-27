/// What a role may do; the same names as in the API.
///
/// Which role has which permission is set on the role page of the web admin panel.
enum AppPermission {
  /// Delete the entries of others.
  contentModerate('content.moderate'),

  /// See and close reports.
  reportsManage('reports.manage'),

  /// Approve or reject requests to join a channel.
  chatGroupsManage('chat.groups.manage');

  const AppPermission(this.value);

  final String value;
}
