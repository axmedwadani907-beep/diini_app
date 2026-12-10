import '../data/islamic_data.dart';
import '../models/islamic_models.dart';
import 'package:hijri/hijri_calendar.dart';

const List<String> gregorianMonths = [
  'January',
  'February',
  'March',
  'April',
  'May',
  'June',
  'July',
  'August',
  'September',
  'October',
  'November',
  'December',
];

String dateKey(DateTime d) =>
    '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

int dayOfYear(DateTime d) => d.difference(DateTime(d.year, 1, 1)).inDays;

String fmtDate(DateTime d) =>
    '${d.day} ${gregorianMonths[d.month - 1].substring(0, 3)} ${d.year}';

String fmtTime(DateTime d) {
  final hour = d.hour % 12 == 0 ? 12 : d.hour % 12;
  final min = d.minute.toString().padLeft(2, '0');
  final period = d.hour >= 12 ? 'PM' : 'AM';
  return '$hour:$min $period';
}

String greeting() {
  final h = DateTime.now().hour;
  if (h < 12) return 'Subax wanaagsan';
  if (h < 17) return 'Galab wanaagsan';
  if (h < 20) return 'Fiid wanaagsan';
  return 'Habeen wanaagsan';
}

int currentChallengeDay(DateTime? start) {
  if (start == null) return 0;
  final s = DateTime.utc(start.year, start.month, start.day);
  final n = DateTime.now();
  final t = DateTime.utc(n.year, n.month, n.day);
  return t.difference(s).inDays + 1;
}

int computeStreak(Set<int> completed, DateTime? start) {
  var d = currentChallengeDay(start);
  if (d <= 0) return 0;
  if (!completed.contains(d)) d--;
  var s = 0;
  while (d >= 1 && completed.contains(d)) {
    s++;
    d--;
  }
  return s;
}

DateTime mogadishuCalendarDate([DateTime? instant]) {
  final mogadishu =
      (instant ?? DateTime.now()).toUtc().add(const Duration(hours: 3));
  return DateTime(mogadishu.year, mogadishu.month, mogadishu.day);
}

List<int> hijriDate(DateTime date, {int adjustment = 0}) {
  if (adjustment < -1 || adjustment > 1) {
    throw ArgumentError.value(adjustment, 'adjustment', 'Use -1, 0, or +1.');
  }
  final adjustedDate = DateTime(date.year, date.month, date.day + adjustment);
  final hijri = HijriCalendar.fromDate(adjustedDate);
  return [hijri.hDay, hijri.hMonth, hijri.hYear];
}

String hijriText(List<int> h) => '${h[0]} ${hijriMonths[h[1] - 1]} ${h[2]} AH';

IslamicEvent? eventFor(int month, int day) {
  for (final e in islamicEvents) {
    if (e.month == month && e.day == day) return e;
  }
  return null;
}

List<UpcomingEvent> upcomingEvents({int count = 3, int adjustment = 0}) {
  final now = mogadishuCalendarDate();
  final result = <UpcomingEvent>[];
  for (var i = 0; i < 400 && result.length < count; i++) {
    final d = DateTime(now.year, now.month, now.day + i);
    final h = hijriDate(d, adjustment: adjustment);
    final e = eventFor(h[1], h[0]);
    if (e != null) result.add(UpcomingEvent(e, d, i));
  }
  return result;
}

String daysAwayText(int n) {
  if (n == 0) return 'Maanta';
  if (n == 1) return 'Berri';
  return '$n maalmood';
}
