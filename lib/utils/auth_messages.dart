import 'package:firebase_auth/firebase_auth.dart';

String authMessage(FirebaseAuthException error) {
  switch (error.code) {
    case 'invalid-email':
      return 'That email address looks invalid.';
    case 'email-already-in-use':
      return 'An account with this email already exists.';
    case 'weak-password':
      return 'Use at least 6 characters for the password.';
    case 'invalid-credential':
    case 'wrong-password':
    case 'user-not-found':
      return 'Wrong email or password.';
    case 'too-many-requests':
      return 'Too many attempts. This account is temporarily blocked.';
    case 'network-request-failed':
      return 'No internet connection.';
    case 'operation-not-allowed':
      return 'Email and password sign-in is not enabled in Firebase.';
    default:
      return error.message ?? 'Authentication failed.';
  }
}
