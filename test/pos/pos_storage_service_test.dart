import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thaal_book/pos/models/pos_category.dart';
import 'package:thaal_book/pos/storage/pos_storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('POS storage uses isolated prefixed keys and leaves legacy keys intact', () async {
    SharedPreferences.setMockInitialValues({
      'bills': '[{"billNumber":"7","amount":100}]',
      'shop_day': 'legacy-day-value',
    });
    final prefs = await SharedPreferences.getInstance();
    final storage = PosStorageService(prefs);
    final now = DateTime.utc(2026, 12, 21);

    await storage.initialise();
    await storage.saveCategories([
      PosCategory(id: 'cat-1', name: 'Food', createdAt: now, updatedAt: now),
    ]);

    expect(storage.loadCategories().single.name, 'Food');
    expect(prefs.getString('bills'), '[{"billNumber":"7","amount":100}]');
    expect(prefs.getString('shop_day'), 'legacy-day-value');
    expect(prefs.getInt(PosStorageService.schemaVersionKey), 1);
    expect(PosStorageService.categoriesKey.startsWith('pos_'), isTrue);
  });

  test('empty POS collections load without writing legacy preferences', () async {
    SharedPreferences.setMockInitialValues({'bills': 'legacy'});
    final prefs = await SharedPreferences.getInstance();
    final storage = PosStorageService(prefs);

    expect(storage.loadOrders(), isEmpty);
    expect(storage.loadKots(), isEmpty);
    expect(prefs.getString('bills'), 'legacy');
  });
}
