import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:hive_flutter/hive_flutter.dart';
import '../../data/models/customer_model.dart';
import '../../data/models/debt_model.dart';
import '../../data/models/product_model.dart';
import '../../data/models/sale_model.dart';
import '../../domain/entities/ledger_entry.dart';
import '../../presentation/receive/receive_screen.dart';
import '../../presentation/sales_ledger/sales_ledger_screen.dart';

class OfflineSeedService {
  static Future<void> ensureInitialized() async {
    try {
      final authBox = Hive.box('auth');
      final activeShopId = authBox.get('active_shop_id', defaultValue: '1')?.toString() ?? '1';

      // Always ensure default shops exist for offline use
      final rawShops = authBox.get('shops_list', defaultValue: <dynamic>[]) as List<dynamic>;
      if (rawShops.isEmpty) {
        final defaultShop = {
          'id': '1',
          'name': 'IZTEX GROUP',
          'phone': '',
          'shopNumber': '',
          'address': '',
          'logoPath': null,
        };
        await authBox.put('shops_list', [defaultShop]);
        await authBox.put('active_shop_id', '1');
        await authBox.put('shop_name', 'IZTEX GROUP');
        await authBox.put('email', 'iztexgroup@gmail.com');
        await authBox.put('logged_in', true);
      }

      final isSeeded = authBox.get('offline_seeded_v1', defaultValue: false) as bool;
      final customersBox = Hive.box<CustomerModel>('customers_$activeShopId');
      final ledgerBox = Hive.box<LedgerEntry>('ledger_entries_$activeShopId');

      if (!isSeeded || (customersBox.isEmpty && ledgerBox.isEmpty)) {
        try {
          final jsonString = await rootBundle.loadString('assets/offline_seed_data.json');
          final data = json.decode(jsonString) as Map<String, dynamic>;

          // Seed Customers
          if (data['customers'] is List) {
            for (final item in data['customers']) {
              if (item is Map) {
                final map = Map<String, dynamic>.from(item);
                final c = CustomerModel.fromMap(map);
                await customersBox.put(c.id, c);
              }
            }
          }

          // Seed Shop Customers
          final shopCustomersBox = Hive.box<CustomerModel>('shop_customers_$activeShopId');
          if (data['shop_customers'] is List) {
            for (final item in data['shop_customers']) {
              if (item is Map) {
                final map = Map<String, dynamic>.from(item);
                final c = CustomerModel.fromMap(map);
                await shopCustomersBox.put(c.id, c);
              }
            }
          }

          // Seed Ledger Entries
          if (data['ledger_entries'] is List) {
            for (final item in data['ledger_entries']) {
              if (item is Map) {
                final date = DateTime.tryParse(item['date']?.toString() ?? '') ?? DateTime.now();
                final rawPrice = item['price'];
                final price = (rawPrice is num) ? rawPrice.toDouble() : double.tryParse(rawPrice?.toString() ?? '');
                final rawQty = item['quantity'];
                final qty = (rawQty is num) ? rawQty.toInt() : int.tryParse(rawQty?.toString() ?? '');
                final rawTotal = item['totalAmount'];
                final total = (rawTotal is num) ? rawTotal.toDouble() : (double.tryParse(rawTotal?.toString() ?? '') ?? 0.0);
                final rawType = item['typeIndex'];
                final type = (rawType is num) ? rawType.toInt() : (int.tryParse(rawType?.toString() ?? '') ?? 1);

                final l = LedgerEntry(
                  id: item['id']?.toString() ?? '',
                  customerId: item['customerId']?.toString() ?? '',
                  date: date,
                  inItem: item['inItem']?.toString(),
                  outItem: item['outItem']?.toString(),
                  price: price,
                  quantity: qty,
                  totalAmount: total,
                  runningBalance: 0,
                  typeIndex: type,
                );
                await ledgerBox.put(l.id, l);
              }
            }
          }

          // Seed Shop Ledger Entries
          final shopLedgerBox = Hive.box<LedgerEntry>('shop_ledger_entries_$activeShopId');
          if (data['shop_ledger_entries'] is List) {
            for (final item in data['shop_ledger_entries']) {
              if (item is Map) {
                final date = DateTime.tryParse(item['date']?.toString() ?? '') ?? DateTime.now();
                final rawPrice = item['price'];
                final price = (rawPrice is num) ? rawPrice.toDouble() : double.tryParse(rawPrice?.toString() ?? '');
                final rawQty = item['quantity'];
                final qty = (rawQty is num) ? rawQty.toInt() : int.tryParse(rawQty?.toString() ?? '');
                final rawTotal = item['totalAmount'];
                final total = (rawTotal is num) ? rawTotal.toDouble() : (double.tryParse(rawTotal?.toString() ?? '') ?? 0.0);
                final rawType = item['typeIndex'];
                final type = (rawType is num) ? rawType.toInt() : (int.tryParse(rawType?.toString() ?? '') ?? 1);

                final l = LedgerEntry(
                  id: item['id']?.toString() ?? '',
                  customerId: item['customerId']?.toString() ?? '',
                  date: date,
                  inItem: item['inItem']?.toString(),
                  outItem: item['outItem']?.toString(),
                  price: price,
                  quantity: qty,
                  totalAmount: total,
                  runningBalance: 0,
                  typeIndex: type,
                );
                await shopLedgerBox.put(l.id, l);
              }
            }
          }

          // Seed Products if any
          final productsBox = Hive.box<ProductModel>('products_$activeShopId');
          if (data['products'] is List) {
            for (final item in data['products']) {
              if (item is Map) {
                final map = Map<String, dynamic>.from(item);
                final p = ProductModel.fromMap(map);
                await productsBox.put(p.id, p);
              }
            }
          }

          await authBox.put('offline_seeded_v1', true);
          debugPrint('[OFFLINE SEED] Successfully seeded Izutex data into local Hive.');
        } catch (e) {
          debugPrint('[OFFLINE SEED] Note: Could not load seed JSON (continuing): $e');
        }
      }
    } catch (e) {
      debugPrint('[OFFLINE SEED] Error: $e');
    }
  }
}
