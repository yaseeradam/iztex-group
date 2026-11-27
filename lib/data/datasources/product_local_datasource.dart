import 'dart:async';
import 'package:hive_flutter/hive_flutter.dart';
import '../models/product_model.dart';

class ProductLocalDataSource {
  static const String _boxName = 'products';

  Future<Box<ProductModel>> get _box async {
    final authBox = Hive.box('auth');
    final rawShopId = authBox.get('active_shop_id', defaultValue: '1')?.toString() ?? '1';
    final shopId = (rawShopId.isEmpty || rawShopId == 'default') ? '1' : rawShopId;
    if (Hive.isBoxOpen('${_boxName}_$shopId')) {
      return Hive.box<ProductModel>('${_boxName}_$shopId');
    }
    return Hive.openBox<ProductModel>('${_boxName}_$shopId');
  }

  Future<List<ProductModel>> getAllProducts() async {
    final box = await _box;
    return box.values.toList();
  }

  Future<ProductModel?> getProductById(String id) async {
    final box = await _box;
    return box.get(id);
  }

  Future<void> saveProduct(ProductModel product) async {
    final box = await _box;
    await box.put(product.id, product);
  }

  Future<void> deleteProduct(String id) async {
    final box = await _box;
    await box.delete(id);
  }

  Stream<List<ProductModel>> watchProducts() async* {
    final box = await _box;
    yield box.values.toList();
    yield* box.watch().map((_) => box.values.toList());
  }

  Future<List<ProductModel>> getUnsyncedProducts() async => [];
  Future<void> markAsSynced(String id) async {}
}
