import 'package:cloud_firestore/cloud_firestore.dart';

class UserModel {
  final String? id;
  final String name;
  final String email;
  final String phone;
  final Timestamp? createdAt;

  const UserModel({
    this.id,
    required this.name,
    required this.email,
    required this.phone,
    this.createdAt,
  });

  Map<String, dynamic> toMap({bool isCreate = false}) {
    return {
      'name': name,
      'email': email,
      'phone': phone,
      if (isCreate) 'createdAt': FieldValue.serverTimestamp(),
    };
  }

  factory UserModel.fromFirestore(DocumentSnapshot doc) {
    final Object? rawData = doc.data();
    final Map<String, dynamic> data =
    rawData is Map<String, dynamic> ? rawData : {};
    final Object? rawCreatedAt = data['createdAt'];

    return UserModel(
      id: doc.id,
      name: data['name']?.toString() ?? '',
      email: data['email']?.toString() ?? '',
      phone: data['phone']?.toString() ?? '',
      createdAt: rawCreatedAt is Timestamp ? rawCreatedAt : null,
    );
  }
}