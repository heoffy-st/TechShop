import 'package:cloud_firestore/cloud_firestore.dart';

class ProductReview {
  final String id, userId, author, text;
  final int rating;
  final DateTime date;
  const ProductReview(
      {required this.id,
      required this.userId,
      required this.author,
      required this.text,
      required this.rating,
      required this.date});
  factory ProductReview.fromDoc(DocumentSnapshot<Map<String, dynamic>> doc) {
    final d = doc.data() ?? {};
    return ProductReview(
        id: doc.id,
        userId: d['userId'] as String? ?? '',
        author: d['author'] as String? ?? 'Покупатель',
        text: d['text'] as String? ?? '',
        rating: (d['rating'] as num?)?.toInt() ?? 0,
        date: (d['createdAt'] as Timestamp?)?.toDate() ?? DateTime.now());
  }
}
