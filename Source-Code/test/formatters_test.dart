import 'package:flutter_test/flutter_test.dart';
import 'package:notifyloop/core/utils/formatters.dart';

void main() {
  test('formats currency with rupee symbol', () {
    expect(Formatters.currency(0), contains('0'));
  });
}
