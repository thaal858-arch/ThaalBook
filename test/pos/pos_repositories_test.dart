import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:thaal_book/pos/models/pos_category.dart';
import 'package:thaal_book/pos/models/pos_menu_item.dart';
import 'package:thaal_book/pos/models/pos_table.dart';
import 'package:thaal_book/pos/repositories/pos_category_repository.dart';
import 'package:thaal_book/pos/repositories/pos_menu_repository.dart';
import 'package:thaal_book/pos/repositories/pos_table_repository.dart';
import 'package:thaal_book/pos/storage/pos_storage_service.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<PosStorageService> createStorage() async {
    SharedPreferences.setMockInitialValues({});
    return PosStorageService(await SharedPreferences.getInstance());
  }

  test('category CRUD', () async {
    final repository = PosCategoryRepository(await createStorage());
    final date = DateTime.utc(2026);

    await repository.save(
      PosCategory(
        id: 'c',
        name: 'Food',
        createdAt: date,
        updatedAt: date,
      ),
    );

    expect(repository.getAll().single.name, 'Food');
    await repository.delete('c');
    expect(repository.getAll(), isEmpty);
  });

  test('menu validates price and filters stock', () async {
    final repository = PosMenuRepository(await createStorage());

    await repository.save(
      const PosMenuItem(
        id: 'm',
        categoryId: 'c',
        name: 'Tea',
        basePrice: 10,
      ),
    );
    expect(repository.available.length, 1);

    await repository.save(
      const PosMenuItem(
        id: 'm',
        categoryId: 'c',
        name: 'Tea',
        basePrice: 10,
        isOutOfStock: true,
      ),
    );
    expect(repository.available, isEmpty);

    expect(
      () => repository.save(
        const PosMenuItem(
          id: 'x',
          categoryId: 'c',
          name: 'Bad',
          basePrice: -1,
        ),
      ),
      throwsArgumentError,
    );
  });

  test('table status and occupied deletion protection', () async {
    final repository = PosTableRepository(await createStorage());

    await repository.save(
      const PosTable(id: 't', areaId: 'a', name: 'T1'),
    );
    await repository.updateStatus(
      't',
      PosTableStatus.occupied,
      orderId: 'o',
    );

    expect(repository.getAll().single.activeOrderId, 'o');
    expect(() => repository.delete('t'), throwsStateError);
  });
}
