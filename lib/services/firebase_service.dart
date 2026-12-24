import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import '../models/product.dart';
import '../models/order.dart';
import '../models/review.dart';
import '../firebase_options.dart';

class FirebaseService {
  final FirebaseAuth auth;
  final FirebaseFirestore db;
  final FirebaseMessaging messaging;
  FirebaseService(
      {FirebaseAuth? auth, FirebaseFirestore? db, FirebaseMessaging? messaging})
      : auth = auth ?? FirebaseAuth.instance,
        db = db ?? FirebaseFirestore.instance,
        messaging = messaging ?? FirebaseMessaging.instance;

  Stream<User?> get userChanges => auth.userChanges();
  Future<UserCredential> signIn(String email, String password) =>
      auth.signInWithEmailAndPassword(email: email, password: password);
  Future<UserCredential> register(String email, String password) =>
      auth.createUserWithEmailAndPassword(email: email, password: password);
  Future<void> resendVerificationEmail() async =>
      await auth.currentUser?.sendEmailVerification();
  Future<void> sendPasswordReset(String email) =>
      auth.sendPasswordResetEmail(email: email);
  Future<void> sendEmailVerification() async =>
      await auth.currentUser?.sendEmailVerification();
  Future<void> signOut() => auth.signOut();

  CollectionReference<Map<String, dynamic>> _collection(
          String uid, String name) =>
      db.collection('users').doc(uid).collection(name);
  Map<String, dynamic> _product(Product p) => {
        'title': p.title,
        'price': p.price,
        'image': p.thumbnail,
        'description': p.description,
        'category': p.category,
        'rating': p.rating
      };

  Future<void> saveProfile(
      {required String name, required String phone, String? token}) async {
    final user = auth.currentUser;
    if (user == null) return;
    await db.collection('users').doc(user.uid).set({
      'name': name,
      'phone': phone,
      'email': user.email,
      if (token != null) 'fcmToken': token,
      'updatedAt': FieldValue.serverTimestamp()
    }, SetOptions(merge: true));
  }

  Future<void> setFavorite(Product p, bool enabled) async {
    final user = auth.currentUser;
    if (user == null) return;
    final ref = _collection(user.uid, 'favorites').doc('${p.id}');
    if (enabled) {
      await ref.set(_product(p));
    } else {
      await ref.delete();
    }
  }

  Future<void> setCart(CartItem item) async {
    final user = auth.currentUser;
    if (user == null) return;
    await _collection(user.uid, 'cart')
        .doc('${item.product.id}')
        .set({..._product(item.product), 'quantity': item.quantity});
  }

  Future<void> removeCart(int id) async {
    final user = auth.currentUser;
    if (user != null) await _collection(user.uid, 'cart').doc('$id').delete();
  }

  Future<List<Product>> loadFavorites() async {
    final user = auth.currentUser;
    if (user == null) return [];
    final snap = await _collection(user.uid, 'favorites').get();
    return snap.docs
        .map((d) => Product.fromJson({
              'id': int.tryParse(d.id) ?? 0,
              ...d.data(),
              'thumbnail': d.data()['image'] ?? ''
            }))
        .toList();
  }

  Future<bool> get isAdmin async {
    final user = auth.currentUser;
    if (user == null) return false;
    final token = await user.getIdTokenResult(true);
    return token.claims?['admin'] == true;
  }

  Future<List<Product>> loadManagedProducts() async {
    final snap = await db.collection('products').get();
    return snap.docs
        .map((d) => Product.fromJson({
              'id': int.tryParse(d.id) ?? 0,
              ...d.data(),
              'thumbnail': d.data()['image'] ?? d.data()['thumbnail'] ?? ''
            }))
        .toList();
  }

  Future<void> saveManagedProduct(Product product) async {
    await db.collection('products').doc('${product.id}').set({
      'title': product.title,
      'description': product.description,
      'category': product.category,
      'price': product.price,
      'rating': product.rating,
      'image': product.thumbnail,
      'stock': product.stock,
      'updatedAt': FieldValue.serverTimestamp(),
    }, SetOptions(merge: true));
  }

  Future<void> deleteManagedProduct(int id) =>
      db.collection('products').doc('$id').delete();

  Future<void> updateOrderStatus(String uid, String orderId, String status) =>
      _collection(uid, 'orders').doc(orderId).update(
          {'status': status, 'updatedAt': FieldValue.serverTimestamp()});

  Future<List<CartItem>> loadCart() async {
    final user = auth.currentUser;
    if (user == null) return [];
    final snap = await _collection(user.uid, 'cart').get();
    return snap.docs.map((d) {
      final data = d.data();
      return CartItem(
          Product.fromJson({
            'id': int.tryParse(d.id) ?? 0,
            ...data,
            'thumbnail': data['image'] ?? ''
          }),
          (data['quantity'] as num?)?.toInt() ?? 1);
    }).toList();
  }

  Future<Map<String, String>> loadProfile() async {
    final user = auth.currentUser;
    if (user == null) return {};
    final snap = await db.collection('users').doc(user.uid).get();
    final data = snap.data() ?? {};
    return {
      'name': data['name'] as String? ?? '',
      'phone': data['phone'] as String? ?? ''
    };
  }

  Future<String?> registerMessaging() async {
    await messaging.requestPermission();
    final token = await messaging.getToken();
    if (token != null) await saveProfile(name: '', phone: '', token: token);
    return token;
  }

  Future<String> createOrder(
      {required List<CartItem> items,
      required String address,
      required String delivery}) async {
    final user = auth.currentUser;
    if (user == null)
      throw FirebaseAuthException(
          code: 'unauthenticated', message: 'Требуется вход в аккаунт');
    final ref = _collection(user.uid, 'orders').doc();
    await ref.set({
      'userId': user.uid,
      'createdAt': FieldValue.serverTimestamp(),
      'items': items.map((item) => item.toJson()).toList(),
      'total': items.fold<double>(0, (sum, item) => sum + item.total),
      'address': address,
      'delivery': delivery,
      'status': 'pending_payment',
      'paymentStatus': 'demo'
    });
    return ref.id;
  }

  Future<List<ShopOrder>> loadOrders() async {
    final user = auth.currentUser;
    if (user == null) return [];
    final snap = await _collection(user.uid, 'orders')
        .orderBy('createdAt', descending: true)
        .get();
    return snap.docs.map(ShopOrder.fromDoc).toList();
  }

  Future<List<ProductReview>> loadReviews(int productId) async {
    final snap = await db
        .collection('productReviews')
        .doc('$productId')
        .collection('reviews')
        .orderBy('createdAt', descending: true)
        .limit(50)
        .get();
    return snap.docs.map(ProductReview.fromDoc).toList();
  }

  Future<void> addReview(
      {required int productId,
      required int rating,
      required String text}) async {
    final user = auth.currentUser;
    if (user == null)
      throw FirebaseAuthException(
          code: 'unauthenticated', message: 'Требуется вход в аккаунт');
    await db
        .collection('productReviews')
        .doc('$productId')
        .collection('reviews')
        .add({
      'userId': user.uid,
      'author':
          user.displayName ?? user.email?.split('@').first ?? 'Покупатель',
      'rating': rating,
      'text': text.trim(),
      'createdAt': FieldValue.serverTimestamp()
    });
  }

  Future<void> updateReview(
      {required int productId,
      required String reviewId,
      required int rating,
      required String text}) async {
    final user = auth.currentUser;
    if (user == null)
      throw FirebaseAuthException(
          code: 'unauthenticated', message: 'Требуется вход');
    await db
        .collection('productReviews')
        .doc('$productId')
        .collection('reviews')
        .doc(reviewId)
        .update({
      'rating': rating,
      'text': text.trim(),
      'updatedAt': FieldValue.serverTimestamp()
    });
  }

  Future<void> deleteReview(
          {required int productId, required String reviewId}) =>
      db
          .collection('productReviews')
          .doc('$productId')
          .collection('reviews')
          .doc(reviewId)
          .delete();
  Future<void> cancelOrder(String orderId) async {
    final user = auth.currentUser;
    if (user == null)
      throw FirebaseAuthException(
          code: 'unauthenticated', message: 'Требуется вход');
    await _collection(user.uid, 'orders')
        .doc(orderId)
        .update({'status': 'cancelled'});
  }
}

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
}
