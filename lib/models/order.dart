import 'package:cloud_firestore/cloud_firestore.dart';
import 'product.dart';

class ShopOrder {
  final String id;
  final DateTime createdAt;
  final List<CartItem> items;
  final double total;
  final String address;
  final String delivery;
  final String status;

  const ShopOrder(
      {required this.id,
      required this.createdAt,
      required this.items,
      required this.total,
      required this.address,
      required this.delivery,
      required this.status});

  factory ShopOrder.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final data = doc.data() ?? {};
    final rawItems = (data['items'] as List<dynamic>? ?? const []);
    return ShopOrder(
      id: doc.id,
      createdAt: (data['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now(),
      items: rawItems
          .map((item) =>
              CartItem.fromJson(Map<String, dynamic>.from(item as Map)))
          .toList(),
      total: (data['total'] as num?)?.toDouble() ?? 0,
      address: data['address'] as String? ?? '',
      delivery: data['delivery'] as String? ?? 'courier',
      status: data['status'] as String? ?? 'pending_payment',
    );
  }
}
