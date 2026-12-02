import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab7/utils/auth_messages.dart';
import 'package:lab7/utils/validators.dart';

void main() {
  test('email and password rules', () {
    expect(validateEmail(''), 'Enter your email.');
    expect(validateEmail('ada'), 'Enter a valid email address.');
    expect(validateEmail('ada@harborline.app'), isNull);
    expect(validatePassword(''), 'Enter a password.');
    expect(validatePassword('12345'), 'Use at least 6 characters.');
    expect(validatePassword('secret1'), isNull);
    expect(validateConfirm('', 'secret1'), 'Confirm your password.');
    expect(validateConfirm('nope', 'secret1'), 'Passwords do not match.');
    expect(validateConfirm('secret1', 'secret1'), isNull);
  });

  test('auth errors become friendly messages', () {
    expect(
      authMessage(FirebaseAuthException(code: 'invalid-credential')),
      'Wrong email or password.',
    );
    expect(
      authMessage(FirebaseAuthException(code: 'too-many-requests')),
      'Too many attempts. This account is temporarily blocked.',
    );
    expect(
      authMessage(FirebaseAuthException(code: 'network-request-failed')),
      'No internet connection.',
    );
  });
}
