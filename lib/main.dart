import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:lab7/auth_gate.dart';
import 'package:lab7/firebase_options.dart';
import 'package:lab7/theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
    runApp(const HarborlineApp());
  } catch (error) {
    runApp(FirebaseStartupErrorApp(details: error.toString()));
  }
}

class HarborlineApp extends StatelessWidget {
  const HarborlineApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Harborline',
      debugShowCheckedModeBanner: false,
      theme: buildHarborlineTheme(),
      home: const AuthGate(),
    );
  }
}

class FirebaseStartupErrorApp extends StatelessWidget {
  const FirebaseStartupErrorApp({super.key, required this.details});

  final String details;

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Harborline',
      debugShowCheckedModeBanner: false,
      theme: buildHarborlineTheme(),
      home: Scaffold(
        body: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Firebase did not start',
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    color: AppColors.ink,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Run flutterfire configure so lib/firebase_options.dart points at your project.',
                ),
                const SizedBox(height: 12),
                Text(details),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
