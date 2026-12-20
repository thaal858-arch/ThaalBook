import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/pos_category.dart';
import '../models/pos_daybook_sync.dart';
import '../models/pos_kot.dart';
import '../models/pos_menu_item.dart';
import '../models/pos_order.dart';
import '../models/pos_table.dart';

/// POS-only preferences. Every key is namespaced with "pos_" and no legacy
/// Daybook key is read, written, renamed, or removed by this service.
class PosStorageService {
  PosStorageService(this._preferences);

  static const String categoriesKey = 'pos_categories_v1';
  static const String menuItemsKey = 'pos_menu_items_v1';
  static const String tablesKey = 'pos_tables_v1';
  static const String ordersKey = 'pos_orders_v1';
  static const String kotsKey = 'pos_kots_v1';
  static const String daybookSyncKey = 'pos_daybook_sync_v1';
  static const String schemaVersionKey = 'pos_schema_version';

  final SharedPreferences _preferences;

  static Future<PosStorageService> create() async =>
      PosStorageService(await SharedPreferences.getInstance());

  Future<void> initialise() async {
    final version = _preferences.getInt(schemaVersionKey) ?? 0;
    if (version < 1) {
      await _preferences.setInt(schemaVersionKey, 1);
    }
  }

  Future<void> saveCategories(List<PosCategory> values) =>
      _writeList(categoriesKey, values.map((e) => e.toJson()).toList());

  List<PosCategory> loadCategories() => _readList(categoriesKey)
      .map((e) => PosCategory.fromJson(e)).toList();

  Future<void> saveMenuItems(List<PosMenuItem> values) =>
      _writeList(menuItemsKey, values.map((e) => e.toJson()).toList());

  List<PosMenuItem> loadMenuItems() => _readList(menuItemsKey)
      .map((e) => PosMenuItem.fromJson(e)).toList();

  Future<void> saveTables(List<PosTable> values) =>
      _writeList(tablesKey, values.map((e) => e.toJson()).toList());

  List<PosTable> loadTables() => _readList(tablesKey)
      .map((e) => PosTable.fromJson(e)).toList();

  Future<void> saveOrders(List<PosOrder> values) =>
      _writeList(ordersKey, values.map((e) => e.toJson()).toList());

  List<PosOrder> loadOrders() => _readList(ordersKey)
      .map((e) => PosOrder.fromJson(e)).toList();

  Future<void> saveKots(List<PosKot> values) =>
      _writeList(kotsKey, values.map((e) => e.toJson()).toList());

  List<PosKot> loadKots() => _readList(kotsKey)
      .map((e) => PosKot.fromJson(e)).toList();

  Future<void> saveDaybookSyncRecords(List<PosDaybookSyncRecord> values) =>
      _writeList(daybookSyncKey, values.map((e) => e.toJson()).toList());

  List<PosDaybookSyncRecord> loadDaybookSyncRecords() =>
      _readList(daybookSyncKey)
          .map((e) => PosDaybookSyncRecord.fromJson(e)).toList();

  Future<void> _writeList(String key, List<Map<String, dynamic>> values) async {
    if (!key.startsWith('pos_')) {
      throw ArgumentError.value(key, 'key', 'POS keys must use pos_ prefix');
    }
    final encoded = jsonEncode(values);
    final saved = await _preferences.setString(key, encoded);
    if (!saved) throw StateError('Unable to persist POS data for $key');
  }

  List<Map<String, dynamic>> _readList(String key) {
    if (!key.startsWith('pos_')) {
      throw ArgumentError.value(key, 'key', 'POS keys must use pos_ prefix');
    }
    final raw = _preferences.getString(key);
    if (raw == null || raw.isEmpty) return const [];
    final decoded = jsonDecode(raw);
    if (decoded is! List) {
      throw const FormatException('Stored POS collection must be a JSON list');
    }
    return decoded.map((value) {
      if (value is! Map) {
        throw const FormatException('Stored POS record must be a JSON object');
      }
      return Map<String, dynamic>.from(value);
    }).toList();
  }
}
