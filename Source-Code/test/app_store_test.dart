import 'package:flutter/foundation.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notifyloop/state/app_store.dart';

void main() {
  test('app store is a ChangeNotifier', () {
    expect(AppStore(), isA<ChangeNotifier>());
  });
}
