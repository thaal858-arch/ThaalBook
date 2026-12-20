import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thaal_book/pos/models/pos_table.dart';
import 'package:thaal_book/pos/repositories/pos_table_repository.dart';
import 'package:thaal_book/pos/screens/pos_table_management_screen.dart';
import 'package:thaal_book/pos/storage/pos_storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  testWidgets('table grid displays status legend and table', (tester) async {
    SharedPreferences.setMockInitialValues({});
    final repository = PosTableRepository(
      PosStorageService(await SharedPreferences.getInstance()),
    );
    await repository.save(
      const PosTable(
        id: '1',
        areaId: 'Main Hall',
        name: 'Table 1',
      ),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: PosTableManagementScreen(repository: repository),
      ),
    );

    expect(find.text('Table management'), findsOneWidget);
    expect(find.text('AVAILABLE'), findsWidgets);
    expect(find.text('Table 1'), findsOneWidget);
  });
}
