import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:lab7/pages/home_page.dart';
import 'package:lab7/pages/service_page.dart';
import 'package:lab7/services/service_store.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key, this.auth, this.store});

  final FirebaseAuth? auth;
  final ServiceStore? store;

  @override
  Widget build(BuildContext context) {
    final firebaseAuth = auth ?? FirebaseAuth.instance;
    return StreamBuilder<User?>(
      stream: firebaseAuth.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        if (snapshot.hasData) {
          return ServicePage(auth: auth, store: store);
        }
        return const HomePage();
      },
    );
  }
}
