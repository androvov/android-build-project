import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:crowsnal/main.dart';

void main() {
  testWidgets('App smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(const CrowsnalApp());
    expect(find.text('Crowsnal'), findsOneWidget);
  });
}
