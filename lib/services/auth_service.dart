import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:google_sign_in/google_sign_in.dart';

class AuthService {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final GoogleSignIn _googleSignIn = GoogleSignIn(
    clientId: kIsWeb
        ? '120959232701-o0abhekra9310qpp48jlgp8chc1knf03.apps.googleusercontent.com'
        : null,
  );

  // Register email and pass
  Future<User?> registerWithEmail(String email, String password) async {
    try {
      final userCredential = await _auth.createUserWithEmailAndPassword(
          email: email, password: password);
      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      print("Error: ${e.code} - ${e.message}");
      rethrow;
    }
  }

  Future<User?> signInWithEmail(String email, String password) async {
    try {
      final userCredential = await _auth.signInWithEmailAndPassword(
          email: email, password: password);
      return userCredential.user;
    } on FirebaseAuthException catch (e) {
      print("Error: ${e.code} - ${e.message}");
      rethrow;
    }
  }

  // Sign in with Google
  Future<User?> signInWithGoogle() async {
    try {
      final googleAuth = await _googleSignIn.signIn();
      if (googleAuth == null) return null;

      final credential = GoogleAuthProvider.credential(
        accessToken: (await googleAuth.authentication).accessToken,
        idToken: (await googleAuth.authentication).idToken,
      );

      return (await _auth.signInWithCredential(credential)).user;
    } catch (e) {
      print("Error: $e");
      return null;
    }
  }

  Future<void> resetPassword(String email) async {
    try {
      await _auth.sendPasswordResetEmail(email: email);
    } catch (e) {
      print("Error: $e");
    }
  }

  Future<void> signOut() async {
    await _googleSignIn.signOut();
    await _auth.signOut();
  }
}
