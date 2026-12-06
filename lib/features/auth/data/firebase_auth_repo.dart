/*

  FIREBASE IS OUR BACKEND

*/

import 'package:authentication_app/features/auth/domain/entities/app_user.dart';
import 'package:authentication_app/features/auth/domain/repos/auth_repo.dart';
import 'package:firebase_auth/firebase_auth.dart';

class FirebaseAuthRepo implements AuthRepo {
  final FirebaseAuth firebaseAuth = FirebaseAuth.instance;

  static String _authErrorMessage(FirebaseAuthException error, String action) {
    switch (error.code) {
      case 'email-already-in-use':
        return '$action failed: This email is already registered.';
      case 'invalid-email':
        return '$action failed: Enter a valid email address.';
      case 'weak-password':
        return '$action failed: Password must be at least 6 characters.';
      case 'user-disabled':
        return '$action failed: This account has been disabled.';
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return '$action failed: Invalid email or password.';
      case 'network-request-failed':
        return '$action failed: Check your internet connection.';
      default:
        return '$action failed: ${error.message ?? error.code}';
    }
  }

  @override
  Future<AppUser?> loginWithEmailPassword(String email, String password) async {
    try {
      UserCredential userCredential = await firebaseAuth
          .signInWithEmailAndPassword(email: email, password: password);
      AppUser user = AppUser(uid: userCredential.user!.uid, email: email);
      return user;
    } on FirebaseAuthException catch (e) {
      throw Exception(_authErrorMessage(e, 'Login'));
    } catch (e) {
      throw Exception('Login failed: $e');
    }
  }

  @override
  Future<AppUser?> registerWithEmailPassword(
    String name,
    String email,
    String password,
  ) async {
    try {
      UserCredential userCredential = await firebaseAuth
          .createUserWithEmailAndPassword(email: email, password: password);
      AppUser user = AppUser(uid: userCredential.user!.uid, email: email);
      return user;
    } on FirebaseAuthException catch (e) {
      throw Exception(_authErrorMessage(e, 'Registration'));
    } catch (e) {
      throw Exception('Registration failed: $e');
    }
  }

  @override
  Future<void> logout() async {
    await firebaseAuth.signOut();
  }

  @override
  Future<AppUser?> getCurrentUser() async {
    final firebaseUser = firebaseAuth.currentUser;
    if (firebaseUser == null) return null;
    return AppUser(uid: firebaseUser.uid, email: firebaseUser.email!);
  }

  @override
  Future<String> sendPasswordResetEmail(String email) async {
    try {
      await firebaseAuth.sendPasswordResetEmail(email: email);
      return 'Password reset email! Check your inbox.';
    } catch (e) {
      throw Exception('Password reset failed: $e');
    }
  }

  @override
  Future<void> deleteAccount() async {
    try {
      final user = firebaseAuth.currentUser;
      if (user == null) throw Exception('No user logged in...');
      await user.delete();
      await logout();
    } catch (e) {
      throw Exception('Delete account failed: $e');
    }
  }
}
