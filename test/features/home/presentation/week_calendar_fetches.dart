import 'package:exom_app/features/home/domain/entities/home_week_marks.dart';

/// Months a fetch of the week of [today] asks `/calendar/month` for: one, or
/// two when the week crosses a month (Monday 30 November to Sunday 6
/// December asks for November and December).
Set<(int, int)> weekMonthsOf(DateTime today) {
  final dates = HomeWeekMarks.datesOf(HomeWeekMarks.weekStartOf(today));
  return {
    for (final day in [dates.first, dates.last]) (day.year, day.month),
  };
}

/// Calendar fetches of the week of [today] behind the month requests
/// [asked], whatever the number of months the week covers. Throws when
/// [asked] is not a whole number of fetches of that week, so an extra or a
/// missing month request still fails the count.
int weekCalendarFetches(List<(int, int)> asked, DateTime today) {
  final months = weekMonthsOf(today);
  final fetches = asked.where((month) => month == months.first).length;
  final whole =
      asked.length == fetches * months.length &&
      months.every(
        (month) => asked.where((other) => other == month).length == fetches,
      );
  if (!whole) {
    throw StateError(
      'Month requests $asked are not whole fetches of the week $months',
    );
  }
  return fetches;
}
