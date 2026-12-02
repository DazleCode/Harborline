import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';
import 'package:lab7/models/service_icons.dart';
import 'package:lab7/models/service_item.dart';
import 'package:lab7/pages/home_page.dart';
import 'package:lab7/pages/service_form_dialog.dart';
import 'package:lab7/services/service_store.dart';
import 'package:lab7/theme/app_theme.dart';
import 'package:lab7/utils/messages.dart';

class ServicePage extends StatefulWidget {
  const ServicePage({super.key, this.auth, this.store});

  final FirebaseAuth? auth;
  final ServiceStore? store;

  @override
  State<ServicePage> createState() => _ServicePageState();
}

class _ServicePageState extends State<ServicePage> {
  FirebaseAuth get _auth => widget.auth ?? FirebaseAuth.instance;

  late final ServiceStore _store = widget.store ?? RealtimeServiceStore();

  Future<void> _logout() async {
    await _auth.signOut();
    if (!mounted) return;
    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (_) => const HomePage()),
      (route) => false,
    );
  }

  Future<void> _openForm({ServiceItem? existing}) async {
    final draft = await showDialog<ServiceDraft>(
      context: context,
      builder: (_) => ServiceFormDialog(existing: existing),
    );
    if (draft == null || !mounted) return;

    try {
      if (existing == null) {
        await _store.add(draft);
      } else {
        await _store.update(existing.id, draft);
      }
      if (!mounted) return;
      showAppMessage(
        context,
        existing == null ? 'Service added.' : 'Service updated.',
      );
    } catch (_) {
      if (!mounted) return;
      showAppMessage(context, 'Could not save the service.');
    }
  }

  Future<void> _confirmDelete(ServiceItem item) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete this service?'),
        content: Text(
          '"${item.title}" will be removed. This cannot be undone.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete service'),
          ),
        ],
      ),
    );
    if (confirmed != true || !mounted) return;

    try {
      await _store.delete(item.id);
      if (!mounted) return;
      showAppMessage(context, 'Service deleted.');
    } catch (_) {
      if (!mounted) return;
      showAppMessage(context, 'Could not delete the service.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final email = _auth.currentUser?.email;
    final wide = MediaQuery.sizeOf(context).width >= kWideBreakpoint;
    return Scaffold(
      appBar: AppBar(
        title: const Text('Services'),
        automaticallyImplyLeading: false,
        actions: [
          IconButton(
            tooltip: 'Logout',
            onPressed: _logout,
            icon: const Icon(Icons.logout),
          ),
        ],
      ),
      floatingActionButton: wide
          ? null
          : FloatingActionButton.extended(
              onPressed: () => _openForm(),
              icon: const Icon(Icons.add),
              label: const Text('Add service'),
            ),
      body: Align(
        alignment: Alignment.topCenter,
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: wide ? 760 : double.infinity),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (email != null || wide)
                Padding(
                  padding: EdgeInsets.fromLTRB(20, wide ? 24 : 16, 20, 0),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          email == null ? '' : 'Signed in as $email',
                          style: Theme.of(context).textTheme.bodyMedium
                              ?.copyWith(color: AppColors.mist),
                        ),
                      ),
                      if (wide)
                        FilledButton.icon(
                          onPressed: () => _openForm(),
                          icon: const Icon(Icons.add),
                          label: const Text('Add service'),
                        ),
                    ],
                  ),
                ),
              Expanded(
                child: StreamBuilder<List<ServiceItem>>(
                  stream: _store.watch(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const Center(
                        child: Padding(
                          padding: EdgeInsets.all(24),
                          child: Text(
                            'Could not load services. Check your connection and Realtime Database rules.',
                            textAlign: TextAlign.center,
                          ),
                        ),
                      );
                    }
                    if (!snapshot.hasData) {
                      return const Center(child: CircularProgressIndicator());
                    }
                    final items = snapshot.data!;
                    if (items.isEmpty) {
                      return const _EmptyServices();
                    }
                    return ListView.separated(
                      padding: const EdgeInsets.fromLTRB(20, 12, 20, 96),
                      itemCount: items.length,
                      separatorBuilder: (_, _) => const SizedBox(height: 12),
                      itemBuilder: (context, index) {
                        final item = items[index];
                        return _ServiceCard(
                          item: item,
                          onEdit: () => _openForm(existing: item),
                          onDelete: () => _confirmDelete(item),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _EmptyServices extends StatelessWidget {
  const _EmptyServices();

  @override
  Widget build(BuildContext context) {
    return const Center(
      child: Padding(
        padding: EdgeInsets.all(32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.inbox_outlined, size: 48, color: AppColors.leaf),
            SizedBox(height: 12),
            Text(
              'No services yet',
              style: TextStyle(
                color: AppColors.ink,
                fontSize: 20,
                fontWeight: FontWeight.w700,
              ),
            ),
            SizedBox(height: 6),
            Text(
              'Add the first one with the button below.',
              style: TextStyle(color: AppColors.mist),
              textAlign: TextAlign.center,
            ),
          ],
        ),
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  const _ServiceCard({
    required this.item,
    required this.onEdit,
    required this.onDelete,
  });

  final ServiceItem item;
  final VoidCallback onEdit;
  final VoidCallback onDelete;

  @override
  Widget build(BuildContext context) {
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            DecoratedBox(
              decoration: BoxDecoration(
                color: AppColors.ink.withValues(alpha: 0.08),
                borderRadius: BorderRadius.circular(14),
              ),
              child: SizedBox(
                width: 48,
                height: 48,
                child: Icon(ServiceIcons.icon(item.icon), color: AppColors.ink),
              ),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    item.title,
                    style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: AppColors.ink,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    item.description,
                    style: const TextStyle(color: AppColors.mist, height: 1.35),
                  ),
                  const SizedBox(height: 4),
                  Wrap(
                    children: [
                      TextButton.icon(
                        onPressed: onEdit,
                        icon: const Icon(Icons.edit_outlined, size: 18),
                        label: const Text('Edit'),
                      ),
                      TextButton.icon(
                        onPressed: onDelete,
                        style: TextButton.styleFrom(
                          foregroundColor: AppColors.danger,
                        ),
                        icon: const Icon(Icons.delete_outline, size: 18),
                        label: const Text('Delete'),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
