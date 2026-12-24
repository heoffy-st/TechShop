import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:techshop/cubit/shop_cubit.dart';
import 'package:techshop/models/product.dart';
import 'package:techshop/repositories/product_repository.dart';

const phone = Product(
    id: 1,
    title: 'Phone',
    description: 'Smartphone',
    category: 'smartphones',
    thumbnail: '',
    price: 20,
    rating: 4);
const laptop = Product(
    id: 2,
    title: 'Laptop',
    description: 'Computer',
    category: 'laptops',
    thumbnail: '',
    price: 50,
    rating: 5);
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  test('cart create/update/delete and total', () async {
    SharedPreferences.setMockInitialValues({});
    final shop = ShopCubit(await SharedPreferences.getInstance());
    shop.add(phone);
    shop.add(phone);
    shop.add(laptop);
    expect(shop.state.count, 3);
    expect(shop.state.total, 90);
    shop.setQuantity(phone.id, 1);
    expect(shop.state.total, 70);
    shop.setQuantity(laptop.id, 0);
    expect(shop.state.total, 20);
    await shop.close();
  });
  test('settings and favorites restore', () async {
    SharedPreferences.setMockInitialValues({});
    final pref = await SharedPreferences.getInstance();
    final shop = ShopCubit(pref);
    shop.toggleFavorite(phone);
    shop.setDark(true);
    shop.setLanguage('kk');
    final restored = ShopCubit(pref);
    expect(restored.state.dark, true);
    expect(restored.state.language, 'kk');
    expect(restored.state.isFavorite(phone.id), true);
    await shop.close();
    await restored.close();
  });
  test('filter and sort', () {
    expect(ProductRepository.filter([phone, laptop], 'lap', null, 'default'),
        [laptop]);
    expect(
        ProductRepository.filter([phone, laptop], '', 'smartphones', 'default'),
        [phone]);
    expect(ProductRepository.filter([phone, laptop], '', null, 'high'),
        [laptop, phone]);
  });
  test('recent views are unique and capped', () async {
    SharedPreferences.setMockInitialValues({});
    final shop = ShopCubit(await SharedPreferences.getInstance());
    shop.recordView(phone);
    shop.recordView(laptop);
    shop.recordView(phone);
    expect(shop.state.recentlyViewed.map((p) => p.id), [phone.id, laptop.id]);
    await shop.close();
  });
  test('comparison allows maximum three products', () async {
    SharedPreferences.setMockInitialValues({});
    final shop = ShopCubit(await SharedPreferences.getInstance());
    final products = [
      phone,
      laptop,
      const Product(
          id: 3,
          title: 'Tablet',
          description: 'Tablet',
          category: 'tablets',
          thumbnail: '',
          price: 30,
          rating: 3),
      const Product(
          id: 4,
          title: 'Watch',
          description: 'Watch',
          category: 'smartphones',
          thumbnail: '',
          price: 10,
          rating: 3)
    ];
    for (final product in products) {
      shop.toggleComparison(product);
    }
    expect(shop.state.comparison.length, 3);
    await shop.close();
  });
  test('comparison toggles an existing product off', () async {
    SharedPreferences.setMockInitialValues({});
    final shop = ShopCubit(await SharedPreferences.getInstance());
    shop.toggleComparison(phone);
    shop.toggleComparison(phone);
    expect(shop.state.comparison, isEmpty);
    await shop.close();
  });
  test('product JSON preserves gallery and stock', () {
    const product = Product(
        id: 9,
        title: 'Camera',
        description: 'Camera',
        category: 'accessories',
        thumbnail: 'thumb',
        price: 100,
        rating: 4.5,
        images: ['one', 'two'],
        stock: 7);
    final restored = Product.fromJson(product.toJson());
    expect(restored.images, ['one', 'two']);
    expect(restored.stock, 7);
  });
  test('cart quantity never creates negative totals', () async {
    SharedPreferences.setMockInitialValues({});
    final shop = ShopCubit(await SharedPreferences.getInstance());
    shop.add(phone);
    shop.setQuantity(phone.id, -5);
    expect(shop.state.count, 0);
    expect(shop.state.total, 0);
    await shop.close();
  });
}
