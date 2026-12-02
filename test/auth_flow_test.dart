import 'package:firebase_auth_mocks/firebase_auth_mocks.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lab7/auth_gate.dart';
import 'package:lab7/pages/home_page.dart';
import 'package:lab7/pages/login_page.dart';
import 'package:lab7/pages/signup_page.dart';
import 'package:lab7/theme/app_theme.dart';

import 'memory_service_store.dart';

void main() {
  Widget app(Widget home) {
    return MaterialApp(theme: buildHarborlineTheme(), home: home);
  }

  testWidgets('home opens the new account and login pages', (tester) async {
    await tester.pumpWidget(app(const HomePage()));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'New User Account'));
    await tester.pumpAndSettle();
    expect(find.text('Create your account'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'Login'));
    await tester.pumpAndSettle();
    expect(find.text('Welcome back'), findsOneWidget);

    await tester.tap(find.widgetWithText(TextButton, 'New User Account'));
    await tester.pumpAndSettle();
    expect(find.text('Create your account'), findsOneWidget);
  });

  testWidgets('phone home fits without overflow', (tester) async {
    tester.view.physicalSize = const Size(360, 740);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(app(const HomePage()));
    await tester.pumpAndSettle();
    expect(find.text('Harborline'), findsOneWidget);
    expect(
      find.widgetWithText(FilledButton, 'New User Account'),
      findsOneWidget,
    );
    expect(find.widgetWithText(OutlinedButton, 'Login'), findsOneWidget);
  });

  testWidgets('wide home still shows both actions', (tester) async {
    tester.view.physicalSize = const Size(1200, 900);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(app(const HomePage()));
    await tester.pumpAndSettle();
    expect(find.text('New User Account'), findsOneWidget);
    expect(find.text('Login'), findsOneWidget);
  });

  testWidgets('signup rejects a bad email and mismatched passwords', (
    tester,
  ) async {
    await tester.pumpWidget(app(SignupPage(auth: MockFirebaseAuth())));

    await tester.enterText(find.byType(TextFormField).at(0), 'not-an-email');
    await tester.enterText(find.byType(TextFormField).at(1), 'secret1');
    await tester.enterText(find.byType(TextFormField).at(2), 'secret1');
    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address.'), findsOneWidget);

    await tester.enterText(
      find.byType(TextFormField).at(0),
      'ada@harborline.app',
    );
    await tester.enterText(find.byType(TextFormField).at(2), 'different');
    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await tester.pumpAndSettle();
    expect(find.text('Passwords do not match.'), findsOneWidget);
    expect(find.text('Welcome back'), findsNothing);
  });

  testWidgets('signup creates an account and opens login', (tester) async {
    final auth = MockFirebaseAuth();
    await tester.pumpWidget(
      app(SignupPage(auth: auth, store: MemoryServiceStore())),
    );
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'ada@harborline.app',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'secret1');
    await tester.enterText(find.byType(TextFormField).at(2), 'secret1');
    await tester.tap(find.widgetWithText(FilledButton, 'Create account'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Account created. Please log in.'), findsOneWidget);
    expect(auth.currentUser, isNull);
  });

  testWidgets('login opens the service page', (tester) async {
    final auth = MockFirebaseAuth(
      mockUser: MockUser(uid: 'u1', email: 'ada@harborline.app'),
    );
    await tester.pumpWidget(
      app(LoginPage(auth: auth, store: MemoryServiceStore())),
    );
    await tester.enterText(
      find.byType(TextFormField).at(0),
      'ada@harborline.app',
    );
    await tester.enterText(find.byType(TextFormField).at(1), 'secret1');
    await tester.tap(find.widgetWithText(FilledButton, 'Login'));
    await tester.pumpAndSettle();

    expect(find.text('Services'), findsOneWidget);
    expect(find.text('Signed in as ada@harborline.app'), findsOneWidget);
  });

  testWidgets('login asks for an email', (tester) async {
    await tester.pumpWidget(app(LoginPage(auth: MockFirebaseAuth())));
    await tester.tap(find.widgetWithText(FilledButton, 'Login'));
    await tester.pumpAndSettle();
    expect(find.text('Enter your email.'), findsOneWidget);
  });

  testWidgets('auth gate follows the signed-in user', (tester) async {
    final signedOut = MockFirebaseAuth();
    await tester.pumpWidget(
      app(AuthGate(auth: signedOut, store: MemoryServiceStore())),
    );
    await tester.pumpAndSettle();
    expect(find.text('New User Account'), findsOneWidget);

    final signedIn = MockFirebaseAuth(
      signedIn: true,
      mockUser: MockUser(uid: 'u1', email: 'ada@harborline.app'),
    );
    await tester.pumpWidget(
      app(AuthGate(auth: signedIn, store: MemoryServiceStore())),
    );
    await tester.pumpAndSettle();
    expect(find.text('Services'), findsOneWidget);
  });
}
