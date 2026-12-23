import 'package:flutter_test/flutter_test.dart';
import 'package:notifyloop/data/models/booking_status.dart';

void main() {
  test('booking status has the four expected states', () {
    expect(BookingStatus.values, hasLength(4));
  });
}
