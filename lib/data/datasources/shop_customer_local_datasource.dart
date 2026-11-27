import 'dart:async';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/customer_model.dart';

class ShopCustomerLocalDataSource {
  static const String _boxName = 'shop_customers';

  Future<Box<CustomerModel>> get _box async {
    final authBox = Hive.box('auth');
    final rawShopId = authBox.get('active_shop_id', defaultValue: '1')?.toString() ?? '1';
    final shopId = (rawShopId.isEmpty || rawShopId == 'default') ? '1' : rawShopId;
    if (Hive.isBoxOpen('${_boxName}_$shopId')) {
      return Hive.box<CustomerModel>('${_boxName}_$shopId');
    }
    return Hive.openBox<CustomerModel>('${_boxName}_$shopId');
  }

  Future<List<CustomerModel>> getAllCustomers() async {
    final box = await _box;
    return box.values.toList();
  }

  Future<CustomerModel?> getCustomerById(String id) async {
    final box = await _box;
    return box.get(id);
  }

  Future<void> saveCustomer(CustomerModel customer) async {
    final box = await _box;
    await box.put(customer.id, customer);
  }

  Future<void> deleteCustomer(String id) async {
    final box = await _box;
    await box.delete(id);
  }

  Stream<List<CustomerModel>> watchCustomers() async* {
    final box = await _box;
    yield box.values.toList();
    yield* box.watch().map((_) => box.values.toList());
  }

  Future<List<CustomerModel>> getUnsyncedCustomers() async => [];
  Future<void> markAsSynced(String id) async {}
}
