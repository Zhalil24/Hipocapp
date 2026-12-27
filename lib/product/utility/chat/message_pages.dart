/// Puts a loaded page into the messages on screen: every message once, oldest first,
/// and messages the server does not have yet (still sending or failed) at the end.
///
/// [isNewest]: the page is the end of the conversation. When the newest message on screen is older
/// than a full page, messages between them are missing; then only the page is kept.
List<T> mergeMessages<T>({
  required List<T> current,
  required List<T> page,
  required int? Function(T message) idOf,
  required String? Function(T message) clientIdOf,
  required int pageSize,
  bool isNewest = true,
}) {
  final ids = page.map(idOf).toSet();
  final clientIds = page.map(clientIdOf).whereType<String>().toSet();
  final others = current.where((message) => !ids.contains(idOf(message)) && !clientIds.contains(clientIdOf(message)));
  final unsent = others.where((message) => idOf(message) == null);
  var saved = others.where((message) => idOf(message) != null);

  final firstId = page.isEmpty ? null : idOf(page.first);
  if (isNewest && firstId != null && page.length >= pageSize) {
    final overlaps = current.any((message) => (idOf(message) ?? 0) >= firstId);
    if (!overlaps) saved = const [];
  }

  final merged = [...saved, ...page]..sort((a, b) => idOf(a)!.compareTo(idOf(b)!));
  return [...merged, ...unsent];
}
