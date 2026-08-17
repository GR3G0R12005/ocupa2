import 'package:flutter/material.dart';

/// Pantalla temporal para módulos aún en construcción durante el scaffold.
class PlaceholderScreen extends StatelessWidget {
  final String title;
  final IconData icon;
  const PlaceholderScreen({super.key, required this.title, this.icon = Icons.build});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 64, color: Colors.grey),
          const SizedBox(height: 12),
          Text(title, style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 4),
          const Text('Módulo en construcción', style: TextStyle(color: Colors.grey)),
        ],
      ),
    );
  }
}
