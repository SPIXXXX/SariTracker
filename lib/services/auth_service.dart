import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_profile.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  // Stream to listen to auth state changes
  Stream<User?> get user => _auth.authStateChanges();

  // Register with expanded user details
  Future<UserCredential?> register({
    required String email,
    required String password,
    required String username,
    required DateTime birthday,
    required String address,
    required String phoneNumber,
  }) async {
    try {
      UserCredential result = await _auth.createUserWithEmailAndPassword(
        email: email,
        password: password,
      );

      if (result.user != null) {
        final profile = UserProfile(
          uid: result.user!.uid,
          username: username,
          birthday: birthday,
          address: address,
          phoneNumber: phoneNumber,
          email: email,
        );

        // Store additional user data in Firestore under the 'users' collection
        await _db.collection('users').doc(result.user!.uid).set(profile.toMap());
      }
      return result;
    } catch (e) {
      print("Registration Error: $e");
      rethrow;
    }
  }

  // Get current user profile data from Firestore
  Future<UserProfile?> getUserProfile(String uid) async {
    final doc = await _db.collection('users').doc(uid).get();
    return doc.exists ? UserProfile.fromMap(doc.data()!) : null;
  }

  // Sign in
  Future<UserCredential?> login(String email, String password) async {
    try {
      return await _auth.signInWithEmailAndPassword(
        email: email, 
        password: password
      );
    } catch (e) {
      print("Login Error: $e");
      rethrow;
    }
  }

  // Sign out
  Future<void> logout() async => await _auth.signOut();
}