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
    try {
      print('STEP A: creating auth user');

      final credential = await _auth.createUserWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      print('STEP B: auth user created ${credential.user?.uid}');

      if (credential.user == null) {
        throw Exception('User account was created but user is null.');
      }

      await credential.user!.updateDisplayName(name.trim());
      print('STEP C: display name updated');

      final userModel = UserModel(
        uid: credential.user!.uid,
        name: name.trim(),
        email: email.trim(),
        passwordHash: LocalStorageService.instance.hashPassword(
          password.trim(),
        ),
      );

      print('STEP D: writing to firestore');

      await _firestore
          .collection('users')
          .doc(userModel.uid)
          .set(userModel.toMap())
          .timeout(const Duration(seconds: 15));

      print('STEP E: firestore write done');

      await LocalStorageService.instance.saveLastUserEmail(email.trim());
      print('STEP F: local storage saved');

      notifyListeners();
      print('STEP G: register complete');
    } on FirebaseAuthException catch (e) {
      print('AUTH ERROR: ${e.code} - ${e.message}');
      throw Exception(e.message ?? e.code);
    } on FirebaseException catch (e) {
      print('FIREBASE ERROR: ${e.code} - ${e.message}');
      throw Exception(e.message ?? e.code);
    } catch (e) {
      print('GENERAL ERROR: $e');
      throw Exception(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> loginWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      print('LOGIN STEP A: signing in');

      await _auth.signInWithEmailAndPassword(
        email: email.trim(),
        password: password.trim(),
      );

      print('LOGIN STEP B: sign in success');

      await LocalStorageService.instance.saveLastUserEmail(email.trim());
      print('LOGIN STEP C: local storage saved');

      notifyListeners();
      print('LOGIN STEP D: done');
    } on FirebaseAuthException catch (e) {
      print('LOGIN AUTH ERROR: ${e.code} - ${e.message}');
      throw Exception(e.message ?? e.code);
    } on FirebaseException catch (e) {
      print('LOGIN FIREBASE ERROR: ${e.code} - ${e.message}');
      throw Exception(e.message ?? e.code);
    } catch (e) {
      print('LOGIN GENERAL ERROR: $e');
      throw Exception(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> signInWithGoogle() async {
    try {
      if (kIsWeb) {
        print('GOOGLE STEP A: web popup sign in');

        final provider = GoogleAuthProvider();
        final credential = await _auth.signInWithPopup(provider);

        print('GOOGLE STEP B: popup success');

        await _saveGoogleUser(credential.user);

        notifyListeners();
        print('GOOGLE STEP C: done');
        return;
      }

      print('GOOGLE STEP A: mobile sign in');

      final GoogleSignInAccount? googleUser = await GoogleSignIn().signIn();
      if (googleUser == null) {
        throw Exception('Google sign in cancelled.');
      }

      final GoogleSignInAuthentication googleAuth =
          await googleUser.authentication;

      final authCredential = GoogleAuthProvider.credential(
        accessToken: googleAuth.accessToken,
        idToken: googleAuth.idToken,
      );

      final userCredential = await _auth.signInWithCredential(authCredential);

      print('GOOGLE STEP B: credential sign in success');

      await _saveGoogleUser(userCredential.user);

      notifyListeners();
      print('GOOGLE STEP C: done');
    } on FirebaseAuthException catch (e) {
      print('GOOGLE AUTH ERROR: ${e.code} - ${e.message}');
      throw Exception(e.message ?? e.code);
    } on FirebaseException catch (e) {
      print('GOOGLE FIREBASE ERROR: ${e.code} - ${e.message}');
      throw Exception(e.message ?? e.code);
    } catch (e) {
      print('GOOGLE GENERAL ERROR: $e');
      throw Exception(e.toString().replaceFirst('Exception: ', ''));
    }
  }

  Future<void> _saveGoogleUser(User? user) async {
    if (user == null) return;

    final userModel = UserModel(
      uid: user.uid,
      name: user.displayName,
      email: user.email ?? '',
      passwordHash: null,
    );

    print('GOOGLE SAVE STEP A: writing user to firestore');

    await _firestore
        .collection('users')
        .doc(user.uid)
        .set(
          userModel.toMap(),
          SetOptions(merge: true),
        )
        .timeout(const Duration(seconds: 15));

    print('GOOGLE SAVE STEP B: firestore write done');

    if ((user.email ?? '').isNotEmpty) {
      await LocalStorageService.instance.saveLastUserEmail(user.email!);
      print('GOOGLE SAVE STEP C: local storage saved');
    }
  }

  Future<void> signOut() async {
    try {
      await GoogleSignIn().signOut().catchError((_) {});
      await _auth.signOut();
      notifyListeners();
      print('SIGN OUT: done');
    } catch (e) {
      print('SIGN OUT ERROR: $e');
      throw Exception('Sign out failed');
    }
  }
}