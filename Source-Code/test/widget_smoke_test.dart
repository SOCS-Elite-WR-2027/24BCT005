import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notifyloop/app.dart';

void main() {
  testWidgets('app shell shows bottom navigation', (tester) async {
    await tester.pumpWidget(const NotifyloopApp());
    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.text('Dashboard'), findsWidgets);
  });
}
