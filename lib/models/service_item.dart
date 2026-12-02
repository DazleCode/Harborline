import 'package:lab7/models/service_icons.dart';

class ServiceDraft {
  const ServiceDraft({
    required this.title,
    required this.description,
    required this.icon,
  });

  final String title;
  final String description;
  final String icon;
}

class ServiceItem {
  const ServiceItem({
    required this.id,
    required this.title,
    required this.description,
    required this.icon,
  });

  final String id;
  final String title;
  final String description;
  final String icon;

  factory ServiceItem.fromMap(String id, Map<String, dynamic> data) {
    final rawIcon = data['icon'] as String?;
    return ServiceItem(
      id: id,
      title: (data['title'] as String?)?.trim() ?? '',
      description: (data['description'] as String?)?.trim() ?? '',
      icon: ServiceIcons.options.containsKey(rawIcon)
          ? rawIcon!
          : ServiceIcons.fallback,
    );
  }
}
