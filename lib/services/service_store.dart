import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_database/firebase_database.dart';
import 'package:lab7/models/service_item.dart';

/// Instance shown in the Firebase console for harborline-lab7.
const kRealtimeDatabaseUrl =
    'https://harborline-lab7-default-rtdb.asia-southeast1.firebasedatabase.app';

abstract class ServiceStore {
  Stream<List<ServiceItem>> watch();
  Future<void> add(ServiceDraft draft);
  Future<void> update(String id, ServiceDraft draft);
  Future<void> delete(String id);
}

class RealtimeServiceStore implements ServiceStore {
  RealtimeServiceStore({DatabaseReference? services})
    : _services = services ?? _defaultServices();

  final DatabaseReference _services;

  static DatabaseReference _defaultServices() {
    return FirebaseDatabase.instanceFor(
      app: Firebase.app(),
      databaseURL: kRealtimeDatabaseUrl,
    ).ref('services');
  }

  @override
  Stream<List<ServiceItem>> watch() {
    return _services.onValue.map((event) => _itemsFrom(event.snapshot.value));
  }

  @override
  Future<void> add(ServiceDraft draft) {
    return _services.push().set({
      'title': draft.title,
      'description': draft.description,
      'icon': draft.icon,
      'createdAt': ServerValue.timestamp,
    });
  }

  @override
  Future<void> update(String id, ServiceDraft draft) {
    return _services.child(id).update({
      'title': draft.title,
      'description': draft.description,
      'icon': draft.icon,
    });
  }

  @override
  Future<void> delete(String id) => _services.child(id).remove();
}

List<ServiceItem> _itemsFrom(Object? value) {
  if (value is! Map) return const [];
  final ranked = <({ServiceItem item, int createdAt})>[];
  value.forEach((key, raw) {
    if (raw is! Map) return;
    final data = <String, dynamic>{
      for (final entry in raw.entries) entry.key.toString(): entry.value,
    };
    final createdAt = data['createdAt'];
    ranked.add((
      item: ServiceItem.fromMap(key.toString(), data),
      createdAt: createdAt is num ? createdAt.toInt() : 0,
    ));
  });
  ranked.sort((a, b) => a.createdAt.compareTo(b.createdAt));
  return [for (final row in ranked) row.item];
}
