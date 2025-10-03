import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class UserService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  /// Đồng bộ user vào Firestore (gọi khi đăng ký / đăng nhập mới)
  Future<void> syncUserData() async {
    final user = _auth.currentUser;
    if (user == null) return;

    final docRef = _firestore.collection("users").doc(user.uid);
    final doc = await docRef.get();

    if (!doc.exists) {
      await docRef.set({
        "email": user.email,
        "name": user.displayName ?? "",
        "photoUrl": user.photoURL ?? "",
        "createdAt": FieldValue.serverTimestamp(),
      });
    }
  }

  /// Lấy dữ liệu user từ Firestore
  Future<Map<String, dynamic>?> getUserData() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    final docRef = _firestore.collection("users").doc(user.uid);
    final doc = await docRef.get();
    final data = doc.data() ?? {};

    final email = user.email ?? "";
    final name = data["name"] ?? "";
    final photoUrl = data["photoUrl"] ?? "";

    // Avatar fallback nếu chưa có avatar
    final fallbackAvatar =
        "https://ui-avatars.com/api/?name=${(name.isNotEmpty ? name : email).substring(0, 1)}&background=0D8ABC&color=fff";

    return {
      "email": email,
      "name": name.isNotEmpty ? name : "Chưa có nickname",
      "photoUrl": photoUrl.isNotEmpty ? photoUrl : fallbackAvatar,
    };
  }

  /// ✅ Cập nhật dữ liệu user (nickname + avatar)
  Future<void> updateUserData({String? name, String? photoUrl}) async {
    final user = _auth.currentUser;
    if (user == null) return;

    final docRef = _firestore.collection("users").doc(user.uid);

    final updateData = <String, dynamic>{};
    if (name != null && name.isNotEmpty) updateData["name"] = name;
    if (photoUrl != null && photoUrl.isNotEmpty)
      updateData["photoUrl"] = photoUrl;

    if (updateData.isNotEmpty) {
      await docRef.set(
        updateData,
        SetOptions(merge: true),
      ); // dùng merge để không mất field cũ
    }
  }
}
