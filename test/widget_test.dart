// This is a basic Flutter widget test.
// To run: flutter test

import 'package:flutter_test/flutter_test.dart';
import 'package:firebase_crud/main.dart';

void main() {
  testWidgets('InventoryApp smoke test', (WidgetTester tester) async {
    // Build the app and trigger a frame.
    await tester.pumpWidget(const InventoryApp());
  });
}
