import 'dart:io';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_storage/firebase_storage.dart';

import 'models/restaurant.dart';
import 'models/review.dart';

class RestaurantService {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final FirebaseAuth _auth = FirebaseAuth.instance;

  /// Stream danh sách nhà hàng (realtime)
  Stream<List<Restaurant>> streamRestaurants() {
    return _db.collection('restaurants').snapshots().map((snapshot) {
      return snapshot.docs
          .map((doc) => Restaurant.fromFirestore(doc.id, doc.data()))
          .toList();
    });
  }

  /// Stream danh sách review của 1 nhà hàng (realtime)
  Stream<List<Review>> streamReviews(String restaurantId) {
    return _db
        .collection('restaurants')
        .doc(restaurantId)
        .collection('reviews')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((snapshot) {
          return snapshot.docs
              .map((doc) => Review.fromFirestore(doc.id, doc.data()))
              .toList();
        });
  }

  // Upload ảnh lên Firebase Storage, trả về URL
  Future<String> _uploadToFirebaseStorage(File imageFile) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('Chưa đăng nhập');
    }

    // Tạo tên file unique dựa trên timestamp và userId
    final timestamp = DateTime.now().millisecondsSinceEpoch;
    final fileName = '${user.uid}_$timestamp.jpg';
    
    // Tạo reference đến Firebase Storage
    final storageRef = FirebaseStorage.instance
        .ref()
        .child('review_images')
        .child(fileName);

    // Upload file
    final uploadTask = await storageRef.putFile(imageFile);
    
    // Lấy download URL
    final downloadUrl = await uploadTask.ref.getDownloadURL();
    
    return downloadUrl;
  }

  /// Thêm review mới cho 1 nhà hàng
  Future<void> addReview({
    required String restaurantId,
    required String text,
    required int rating,
    File? imageFile,
  }) async {
    final user = _auth.currentUser;
    if (user == null) {
      throw Exception('Chưa đăng nhập');
    }

    // Luôn dùng email làm tên hiển thị
    final userName = user.email ?? 'Ẩn danh';

    String? imageUrl;

    if (imageFile != null) {
      imageUrl = await _uploadToFirebaseStorage(imageFile);
    }

    final reviewRef = _db
        .collection('restaurants')
        .doc(restaurantId)
        .collection('reviews')
        .doc();

    await reviewRef.set({
      'userId': user.uid,
      'userName': userName,
      'text': text,
      'rating': rating,
      'imageUrl': imageUrl,
      'createdAt': FieldValue.serverTimestamp(),
    });
  }

  /// Cập nhật avgRating & ratingCount cho nhà hàng (gọi từ RestaurantState)
  Future<void> updateRestaurantRating({
    required String restaurantId,
    required double avgRating,
    required int ratingCount,
  }) async {
    await _db.collection('restaurants').doc(restaurantId).update({
      'avgRating': avgRating,
      'ratingCount': ratingCount,
    });
  }
}
