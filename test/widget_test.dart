
import 'package:flutter_test/flutter_test.dart';

import 'package:mindful_india_flutter/main.dart';

void main() {
  testWidgets('App starts up', (WidgetTester tester) async {
    await tester.pumpWidget(const MindfulIndiaApp());
    expect(find.text('MindfulIndia'), findsOneWidget);
  });
}
