// The calendar fakes of the Home tests count week fetches, not month
// requests: a week that crosses a month asks for both months. Counting month
// requests made those tests fail from Monday 30 November 2026 (week of 30
// November to 6 December) although the bloc fetched the week once.
import 'package:flutter_test/flutter_test.dart';

import 'week_calendar_fetches.dart';

void main() {
  final sunday = DateTime(2026, 11, 29);
  final wednesday = DateTime(2026, 11, 25);
  final monday = DateTime(2026, 11, 30);
  final crossingSunday = DateTime(2026, 12, 6);

  test('a week inside one month asks for that month', () {
    expect(weekMonthsOf(sunday), {(2026, 11)});
    expect(weekMonthsOf(wednesday), {(2026, 11)});
  });

  test('a week crossing a month asks for both, from Monday to Sunday', () {
    expect(weekMonthsOf(monday), {(2026, 11), (2026, 12)});
    expect(weekMonthsOf(crossingSunday), {(2026, 11), (2026, 12)});
  });

  test('one fetch is one, whatever the months of the week', () {
    expect(weekCalendarFetches([(2026, 11)], sunday), 1);
    expect(weekCalendarFetches([(2026, 11)], wednesday), 1);
    expect(weekCalendarFetches([(2026, 11), (2026, 12)], monday), 1);
    expect(weekCalendarFetches([(2026, 12), (2026, 11)], crossingSunday), 1);
  });

  test('two fetches are two', () {
    expect(weekCalendarFetches([(2026, 11), (2026, 11)], sunday), 2);
    expect(
      weekCalendarFetches(
        [(2026, 11), (2026, 12), (2026, 11), (2026, 12)],
        monday,
      ),
      2,
    );
  });

  test('an extra or a missing month request still fails', () {
    expect(
      () => weekCalendarFetches([(2026, 11), (2026, 12)], sunday),
      throwsStateError,
    );
    expect(
      () => weekCalendarFetches([(2026, 11)], monday),
      throwsStateError,
    );
    expect(
      () => weekCalendarFetches([(2026, 11), (2026, 12), (2026, 11)], monday),
      throwsStateError,
    );
  });
}
