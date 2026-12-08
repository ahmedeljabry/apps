import 'package:flutter_test/flutter_test.dart';
import 'package:stackfood_multivendor_driver/helper/date_converter_helper.dart';

void main() {
  test('parses legacy notification timestamps', () {
    final date = DateConverter.dateTimeStringToDate('2026-10-01 09:58:48');

    expect(date.year, 2026);
    expect(date.month, 10);
    expect(date.day, 1);
  });

  test('parses ISO UTC notification timestamps returned by the backend', () {
    final date = DateConverter.dateTimeStringToDate(
      '2026-10-01T08:58:48.000000Z',
    );

    expect(date.toUtc(), DateTime.utc(2026, 10, 1, 8, 58, 48));
  });
}
