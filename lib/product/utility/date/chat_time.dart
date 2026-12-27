import 'package:easy_localization/easy_localization.dart';
import 'package:hipocapp/product/init/language/locale_keys.g.dart';

/// Reads and writes message times.
///
/// The API stores private messages in UTC and group messages in Turkey time, and sends both
/// without a zone suffix. Times created on this device are UTC with a suffix.
final class ChatTime {
  ChatTime._();

  static final _zone = RegExp(r'(Z|[+-]\d\d:\d\d)$');

  /// Local time of a message, or null when the value cannot be read.
  static DateTime? parse(String? value, {bool isGroup = false}) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    final suffix = _zone.hasMatch(text) ? '' : (isGroup ? '+03:00' : 'Z');
    return DateTime.tryParse('$text$suffix')?.toLocal();
  }

  static String now() => DateTime.now().toUtc().toIso8601String();

  static String clock(DateTime time) => DateFormat('HH:mm').format(time);

  static bool isSameDay(DateTime? a, DateTime? b) =>
      a != null && b != null && a.year == b.year && a.month == b.month && a.day == b.day;

  /// "Today", "Yesterday" or the date.
  static String day(DateTime time) {
    final now = DateTime.now();
    if (isSameDay(time, now)) return LocaleKeys.chat_today.tr();
    if (isSameDay(time, DateTime(now.year, now.month, now.day - 1))) return LocaleKeys.chat_yesterday.tr();
    return DateFormat('dd.MM.yyyy').format(time);
  }

  /// For conversation lists: the clock for today, otherwise the day.
  static String short(DateTime time) => isSameDay(time, DateTime.now()) ? clock(time) : day(time);
}
