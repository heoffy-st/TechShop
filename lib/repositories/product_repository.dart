import '../models/product.dart';
import '../services/api_service.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

class ProductRepository {
  static const double usdToKzt = 500;
  final ApiService api;
  ProductRepository(this.api);
  static const categories = {
    'smartphones',
    'laptops',
    'tablets',
    'mobile-accessories'
  };

  Future<List<Product>> fetch() async {
    final response = await api.getProducts(0);
    final apiProducts = response.products
        .where((p) => categories.contains(p.category))
        .map((p) => Product(
              id: p.id,
              title: p.title,
              description: p.description,
              category: p.category,
              thumbnail: p.thumbnail,
              price: p.price * usdToKzt,
              rating: p.rating,
              images: p.images,
              stock: p.stock,
            ))
        .toList();
    try {
      final remote =
          await FirebaseFirestore.instance.collection('products').get()
              .timeout(const Duration(seconds: 10));
      final custom = remote.docs.map((d) => Product.fromJson({
            'id': int.tryParse(d.id) ?? 0,
            ...d.data(),
            'thumbnail': d.data()['image'] ?? ''
          }));
      final result = <int, Product>{for (final p in apiProducts) p.id: p};
      for (final p in custom) {
        result[p.id] = p;
      }
      return result.values.toList();
    } catch (_) {
      return apiProducts;
    }
  }

  static List<Product> filter(
      List<Product> products, String query, String? category, String order) {
    final q = query.trim().toLowerCase();
    final result = products
        .where((p) =>
            (category == null || p.category == category) &&
            (p.title.toLowerCase().contains(q) ||
                p.description.toLowerCase().contains(q)))
        .toList();
    if (order == 'low') result.sort((a, b) => a.price.compareTo(b.price));
    if (order == 'high') result.sort((a, b) => b.price.compareTo(a.price));
    if (order == 'rating') result.sort((a, b) => b.rating.compareTo(a.rating));
    return result;
  }
}
