import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:google_sign_in/google_sign_in.dart';

import '../models/user_model.dart';
import 'local_storage_service.dart';

class FirebaseService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  User? get currentUser => _auth.currentUser;
  bool get isLoggedIn => currentUser != null;

  Future<void> registerWithEmail({
    required String name,
    required String email,
    required String password,
  }) async {
    final credential = await _auth.createUserWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );

    await credential.user?.updateDisplayName(name.trim());

    final userModel = UserModel(
      uid: credential.user!.uid,
      name: name.trim(),
      email: email.trim(),
      passwordHash: LocalStorageService.instance.hashPassword(password.trim()),
    );

    await _firestore.collection('users').doc(userModel.uid).set(userModel.toMap());
    await LocalStorageService.instance.saveLastUserEmail(email.trim());
    notifyListeners();
  }

  Future<void> loginWithEmail({
    required String email,
    required String password,
  }) async {
    await _auth.signInWithEmailAndPassword(
      email: email.trim(),
      password: password.trim(),
    );
    await LocalStorageService.instance.saveLastUserEmail(email.trim());
    notifyListeners();
  }

  Future<void> signInWithGoogle() async {
    if (kIsWeb) {
      final provider = GoogleAuthProvider();
      final credential = await _auth.signInWithPopup(provider);
      await _saveGoogleUser(credential.user);
      notifyListeners();
      return;
    }

    final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
    if (googleUser == null) {
      return;
    }

    final GoogleSignInAuthentication googleAuth =
        await googleUser.authentication;

    final authCredential = GoogleAuthProvider.credential(
      accessToken: googleAuth.accessToken,
      idToken: googleAuth.idToken,
    );

    final userCredential = await _auth.signInWithCredential(authCredential);
    await _saveGoogleUser(userCredential.user);
    notifyListeners();
  }

  Future<void> _saveGoogleUser(User? user) async {
    if (user == null) return;
    final userModel = UserModel(
      uid: user.uid,
      name: user.displayName,
      email: user.email ?? '',
      passwordHash: null,
    );
    await _firestore.collection('users').doc(user.uid).set(
          userModel.toMap(),
          SetOptions(merge: true),
        );
    if ((user.email ?? '').isNotEmpty) {
      await LocalStorageService.instance.saveLastUserEmail(user.email!);
    }
  }

  Future<void> signOut() async {
    await GoogleSignIn().signOut().catchError((_) {});
    await _auth.signOut();
    notifyListeners();
  }
}
