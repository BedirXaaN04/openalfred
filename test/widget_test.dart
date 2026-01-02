// OpenAlfred Widget Test

import 'package:flutter_test/flutter_test.dart';
import 'package:openalfred/main.dart';

void main() {
  testWidgets('OpenAlfred app loads correctly', (WidgetTester tester) async {
    // Build our app and trigger a frame.
    await tester.pumpWidget(const OpenAlfredApp());

    // Verify that the app title is displayed
    expect(find.text('OpenAlfred'), findsWidgets);
  });
}
