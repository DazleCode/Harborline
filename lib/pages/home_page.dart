import 'package:flutter/material.dart';
import 'package:lab7/firebase_options.dart';
import 'package:lab7/pages/login_page.dart';
import 'package:lab7/pages/signup_page.dart';
import 'package:lab7/theme/app_theme.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            if (constraints.maxWidth >= kWideBreakpoint) {
              return const _WebHome();
            }
            return const _HomeBody();
          },
        ),
      ),
    );
  }
}

class _HomeBody extends StatelessWidget {
  const _HomeBody();

  bool get _needsFirebaseSetup =>
      DefaultFirebaseOptions.currentPlatform.projectId.contains('placeholder');

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 12, 24, 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_needsFirebaseSetup) const _SetupBanner(),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  child: ConstrainedBox(
                    constraints: BoxConstraints(
                      minHeight: constraints.maxHeight,
                    ),
                    child: const Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        _Mark(),
                        SizedBox(height: 22),
                        Text(
                          'Harborline',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.ink,
                            fontSize: 34,
                            fontWeight: FontWeight.w700,
                            height: 1.1,
                          ),
                        ),
                        SizedBox(height: 10),
                        Text(
                          'Keep the services you offer in one place.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: AppColors.mist,
                            fontSize: 16,
                            height: 1.4,
                          ),
                        ),
                        SizedBox(height: 32),
                        _ServiceRow(),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 20),
          const _HomeActions(),
        ],
      ),
    );
  }
}

class _WebHome extends StatelessWidget {
  const _WebHome();

  bool get _needsFirebaseSetup =>
      DefaultFirebaseOptions.currentPlatform.projectId.contains('placeholder');

  @override
  Widget build(BuildContext context) {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 48, vertical: 40),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 960),
          child: Column(
            children: [
              if (_needsFirebaseSetup) const _SetupBanner(),
              Row(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Expanded(child: _WebIntro()),
                  const SizedBox(width: 56),
                  DecoratedBox(
                    decoration: BoxDecoration(
                      color: AppColors.card,
                      borderRadius: BorderRadius.circular(28),
                      border: Border.all(color: AppColors.line),
                    ),
                    child: const SizedBox(
                      width: 340,
                      child: Padding(
                        padding: EdgeInsets.fromLTRB(28, 32, 28, 28),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            Text(
                              'Get started',
                              style: TextStyle(
                                color: AppColors.ink,
                                fontSize: 22,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            SizedBox(height: 8),
                            Text(
                              'Create an account or sign in to manage your services.',
                              style: TextStyle(
                                color: AppColors.mist,
                                height: 1.4,
                              ),
                            ),
                            SizedBox(height: 24),
                            _HomeActions(),
                          ],
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WebIntro extends StatelessWidget {
  const _WebIntro();

  @override
  Widget build(BuildContext context) {
    return const Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _Mark(),
        SizedBox(height: 24),
        Text(
          'Harborline',
          style: TextStyle(
            color: AppColors.ink,
            fontSize: 48,
            fontWeight: FontWeight.w700,
            height: 1.05,
          ),
        ),
        SizedBox(height: 12),
        Text(
          'Keep the services you offer in one place.',
          style: TextStyle(color: AppColors.mist, fontSize: 18, height: 1.4),
        ),
        SizedBox(height: 32),
        SizedBox(width: 380, child: _ServiceRow()),
      ],
    );
  }
}

class _Mark extends StatelessWidget {
  const _Mark();

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 84,
      height: 84,
      decoration: BoxDecoration(
        color: AppColors.ink,
        borderRadius: BorderRadius.circular(26),
      ),
      child: const Icon(
        Icons.storefront_outlined,
        color: AppColors.paper,
        size: 40,
      ),
    );
  }
}

class _ServiceRow extends StatelessWidget {
  const _ServiceRow();

  @override
  Widget build(BuildContext context) {
    return const Row(
      children: [
        Expanded(
          child: _ServiceChip(icon: Icons.draw_outlined, label: 'Design'),
        ),
        Expanded(
          child: _ServiceChip(icon: Icons.handyman_outlined, label: 'Repair'),
        ),
        Expanded(
          child: _ServiceChip(
            icon: Icons.local_shipping_outlined,
            label: 'Delivery',
          ),
        ),
        Expanded(
          child: _ServiceChip(icon: Icons.menu_book_outlined, label: 'Lessons'),
        ),
      ],
    );
  }
}

class _ServiceChip extends StatelessWidget {
  const _ServiceChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            color: AppColors.card,
            borderRadius: BorderRadius.circular(18),
            border: Border.all(color: AppColors.line),
          ),
          child: SizedBox(
            width: 52,
            height: 52,
            child: Icon(icon, color: AppColors.ink, size: 24),
          ),
        ),
        const SizedBox(height: 8),
        Text(
          label,
          style: const TextStyle(
            color: AppColors.mist,
            fontSize: 12,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }
}

class _HomeActions extends StatelessWidget {
  const _HomeActions();

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        FilledButton.icon(
          onPressed: () {
            Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const SignupPage()));
          },
          icon: const Icon(Icons.person_add_alt_1),
          label: const Text('New User Account'),
        ),
        const SizedBox(height: 12),
        OutlinedButton.icon(
          onPressed: () {
            Navigator.of(context)
                .push(MaterialPageRoute(builder: (_) => const LoginPage()));
          },
          icon: const Icon(Icons.login),
          label: const Text('Login'),
        ),
      ],
    );
  }
}

class _SetupBanner extends StatelessWidget {
  const _SetupBanner();

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.only(bottom: 12),
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: Color(0xFFFFF1E4),
          borderRadius: BorderRadius.all(Radius.circular(14)),
          border: Border.fromBorderSide(BorderSide(color: AppColors.clay)),
        ),
        child: Padding(
          padding: EdgeInsets.all(12),
          child: Text(
            'Firebase is still using placeholder keys. Run flutterfire configure before accounts will work.',
            style: TextStyle(color: AppColors.ink, height: 1.35),
          ),
        ),
      ),
    );
  }
}
