import 'package:flutter/material.dart';

class ServiceIcons {
  static const fallback = 'support';

  static const options = <String, IconData>{
    'support': Icons.headset_mic_outlined,
    'design': Icons.draw_outlined,
    'repair': Icons.handyman_outlined,
    'delivery': Icons.local_shipping_outlined,
    'lessons': Icons.menu_book_outlined,
    'cloud': Icons.cloud_outlined,
    'camera': Icons.photo_camera_outlined,
    'care': Icons.favorite_border,
  };

  static const labels = <String, String>{
    'support': 'Support',
    'design': 'Design',
    'repair': 'Repair',
    'delivery': 'Delivery',
    'lessons': 'Lessons',
    'cloud': 'Cloud',
    'camera': 'Camera',
    'care': 'Care',
  };

  static IconData icon(String key) => options[key] ?? Icons.widgets_outlined;

  static String label(String key) => labels[key] ?? 'Service';
}
