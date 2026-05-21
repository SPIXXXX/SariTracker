import 'package:cloud_firestore/cloud_firestore.dart';

class UserProfile {
  final String uid;
  final String username;
  final DateTime birthday;
  final String address;
  final String phoneNumber;
  final String email;

  UserProfile({
    required this.uid,
    required this.username,
    required this.birthday,
    required this.address,
    required this.phoneNumber,
    required this.email,
  });

  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'username': username,
      'birthday': Timestamp.fromDate(birthday),
      'address': address,
      'phoneNumber': phoneNumber,
      'email': email,
    };
  }

  factory UserProfile.fromMap(Map<String, dynamic> map) {
    return UserProfile(
      uid: map['uid'] ?? '',
      username: map['username'] ?? '',
      birthday: (map['birthday'] as Timestamp).toDate(),
      address: map['address'] ?? '',
      phoneNumber: map['phoneNumber'] ?? '',
      email: map['email'] ?? '',
    );
  }
}