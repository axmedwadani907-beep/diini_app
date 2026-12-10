import 'package:flutter_test/flutter_test.dart';
import 'package:jabra_islamic_app/utils/hijri_utils.dart';

void main() {
  test('Umm al-Qura conversion matches the Mogadishu reference date', () {
    expect(hijriDate(DateTime(2026, 12, 10)), [1, 7, 1448]);
    expect(hijriDate(DateTime(2026, 12, 10), adjustment: -1), [29, 6, 1448]);
    expect(hijriDate(DateTime(2026, 12, 10), adjustment: 1), [2, 7, 1448]);
  });

  test('Mogadishu local calendar date advances at UTC+3 midnight', () {
    expect(
      mogadishuCalendarDate(DateTime.utc(2026, 12, 9, 20, 59)),
      DateTime(2026, 12, 9),
    );
    expect(
      mogadishuCalendarDate(DateTime.utc(2026, 12, 9, 21)),
      DateTime(2026, 12, 10),
    );
    expect(
      hijriDate(mogadishuCalendarDate(DateTime.utc(2026, 12, 9, 21))),
      [1, 7, 1448],
    );
  });

  test('Umm al-Qura month and year boundaries are preserved', () {
    expect(hijriDate(DateTime(2026, 12, 11)), [2, 7, 1448]);
    expect(hijriDate(DateTime(2026, 6, 16)), [1, 1, 1448]);
  });
}
