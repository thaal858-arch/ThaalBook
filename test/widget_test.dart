// ignore: deprecated_member_use
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thaal_book/main.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('ThaalBook app displays the daybook', (tester) async {
    await tester.pumpWidget(const ThaalBookApp());
    await tester.pumpAndSettle();

    expect(find.text('ThaalBook'), findsOneWidget);
    await tester.tap(find.text('Daybook'));
    await tester.pumpAndSettle();

    expect(find.text('Shop Working Hours'), findsOneWidget);
    expect(find.widgetWithText(FilledButton, 'Day Begin'), findsOneWidget);
  });
}
