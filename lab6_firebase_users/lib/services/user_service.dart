import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';

class UserService {
  final _usersRef = FirebaseFirestore.instance.collection('users');

  // CREATE: Thêm user mới vào collection 'users'
  Future<void> addUser(UserModel user) async {
    await _usersRef.add(user.toMap(isCreate: true));
  }

  // READ: Lắng nghe danh sách users theo thời gian thực
  Stream<List<UserModel>> getUsersStream() {
    return _usersRef.snapshots().map((snapshot) {
      final users = snapshot.docs
          .map((doc) => UserModel.fromFirestore(doc))
          .toList();
      users.sort((a, b) {
        final aTime = a.createdAt?.millisecondsSinceEpoch ?? 0;
        final bTime = b.createdAt?.millisecondsSinceEpoch ?? 0;
        return bTime.compareTo(aTime);
      });
      return users;
    });
  }

  // UPDATE: Cập nhật user theo document ID
  Future<void> updateUser(UserModel user) async {
    if (user.id == null || user.id!.isEmpty) return;
    await _usersRef.doc(user.id).update(user.toMap());
  }

  // DELETE: Xóa user theo document ID
  Future<void> deleteUser(String userId) async {
    await _usersRef.doc(userId).delete();
  }
}