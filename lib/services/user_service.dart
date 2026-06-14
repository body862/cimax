import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../utils/constants.dart';

class UserService {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;

  String? get _uid => _auth.currentUser?.uid;

  // ── Get User ──────────────────────────────────
  Future<UserModel?> getCurrentUser() async {
    if (_uid == null) return null;
    final doc = await _firestore
        .collection(AppConstants.colUsers)
        .doc(_uid)
        .get();
    if (!doc.exists) return null;
    return UserModel.fromJson(doc.data()!);
  }

  Stream<UserModel?> watchCurrentUser() {
    if (_uid == null) return Stream.value(null);
    return _firestore
        .collection(AppConstants.colUsers)
        .doc(_uid)
        .snapshots()
        .map((doc) => doc.exists ? UserModel.fromJson(doc.data()!) : null);
  }

  // ── Update User ───────────────────────────────
  Future<void> updateName(String name) async {
    if (_uid == null) return;
    await _auth.currentUser?.updateDisplayName(name);
    await _firestore
        .collection(AppConstants.colUsers)
        .doc(_uid)
        .update({'name': name});
  }

  Future<void> updatePhoto(String photoUrl) async {
    if (_uid == null) return;
    await _auth.currentUser?.updatePhotoURL(photoUrl);
    await _firestore
        .collection(AppConstants.colUsers)
        .doc(_uid)
        .update({'photoUrl': photoUrl});
  }

  Future<void> updateUserData(Map<String, dynamic> data) async {
    if (_uid == null) return;
    await _firestore
        .collection(AppConstants.colUsers)
        .doc(_uid)
        .update(data);
  }

  // ── Delete User ───────────────────────────────
  Future<void> deleteAccount() async {
    if (_uid == null) return;
    await _firestore
        .collection(AppConstants.colUsers)
        .doc(_uid)
        .delete();
    await _auth.currentUser?.delete();
  }
}