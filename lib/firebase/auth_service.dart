import 'package:firebase_auth/firebase_auth.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../models/user_model.dart';
import '../utils/constants.dart';

class AuthService {
  final _auth = FirebaseAuth.instance;
  final _firestore = FirebaseFirestore.instance;
  final _googleSignIn = GoogleSignIn();

  // ── Current User ──────────────────────────────
  User? get currentUser => _auth.currentUser;
  Stream<User?> get authStateChanges => _auth.authStateChanges();

  // ── Email & Password ──────────────────────────
  Future<UserModel?> signInWithEmail(String email, String password) async {
    final cred = await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    return _getOrCreateUser(cred.user!);
  }

  Future<UserModel?> registerWithEmail(
      String name,
      String email,
      String password,
      ) async {
    final cred = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password,
    );
    await cred.user!.updateDisplayName(name);
    return _createUser(cred.user!, name: name);
  }

  Future<void> sendPasswordReset(String email) async {
    await _auth.sendPasswordResetEmail(email: email.trim());
  }

  // ── Google Sign In ────────────────────────────
  Future<UserModel?> signInWithGoogle() async {
    final googleUser = await _googleSignIn.signIn();
    if (googleUser == null) return null;

    final googleAuth = await googleUser.authentication;
    final credential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final cred = await _auth.signInWithCredential(credential);
    return _getOrCreateUser(cred.user!);
  }

  // ── Sign Out ──────────────────────────────────
  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }

  // ── Firestore User ────────────────────────────
  Future<UserModel?> _getOrCreateUser(User user) async {
    final doc = await _firestore
        .collection(AppConstants.colUsers)
        .doc(user.uid)
        .get();

    if (doc.exists) {
      return UserModel.fromJson(doc.data()!);
    }
    return _createUser(user);
  }

  Future<UserModel> _createUser(User user, {String? name}) async {
    final userModel = UserModel(
      uid: user.uid,
      name: name ?? user.displayName ?? 'مستخدم',
      email: user.email,
      photoUrl: user.photoURL,
      createdAt: DateTime.now(),
    );

    await _firestore
        .collection(AppConstants.colUsers)
        .doc(user.uid)
        .set(userModel.toJson());

    return userModel;
  }

  Future<UserModel?> getCurrentUserData() async {
    final user = _auth.currentUser;
    if (user == null) return null;

    final doc = await _firestore
        .collection(AppConstants.colUsers)
        .doc(user.uid)
        .get();

    if (doc.exists) return UserModel.fromJson(doc.data()!);
    return null;
  }

  Future<void> updateUserData(UserModel user) async {
    await _firestore
        .collection(AppConstants.colUsers)
        .doc(user.uid)
        .update(user.toJson());
  }
}