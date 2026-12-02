import 'dart:async';

import 'package:lab7/models/service_item.dart';
import 'package:lab7/services/service_store.dart';

class MemoryServiceStore implements ServiceStore {
  final Map<String, Map<String, dynamic>> _records = {};
  final StreamController<List<ServiceItem>> _updates =
      StreamController<List<ServiceItem>>.broadcast();
  var _nextId = 0;

  List<ServiceItem> _current() {
    final entries = _records.entries.toList()
      ..sort((a, b) {
        final aTime = (a.value['createdAt'] as int?) ?? 0;
        final bTime = (b.value['createdAt'] as int?) ?? 0;
        return aTime.compareTo(bTime);
      });
    return [
      for (final entry in entries) ServiceItem.fromMap(entry.key, entry.value),
    ];
  }

  void _emit() => _updates.add(_current());

  @override
  Stream<List<ServiceItem>> watch() async* {
    yield _current();
    yield* _updates.stream;
  }

  @override
  Future<void> add(ServiceDraft draft) async {
    _records['mem-$_nextId'] = {
      'title': draft.title,
      'description': draft.description,
      'icon': draft.icon,
      'createdAt': _nextId,
    };
    _nextId += 1;
    _emit();
  }

  @override
  Future<void> update(String id, ServiceDraft draft) async {
    final existing = _records[id];
    if (existing == null) return;
    _records[id] = {
      ...existing,
      'title': draft.title,
      'description': draft.description,
      'icon': draft.icon,
    };
    _emit();
  }

  @override
  Future<void> delete(String id) async {
    _records.remove(id);
    _emit();
  }
}
