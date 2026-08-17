import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/formatters.dart';
import '../../models/news_item.dart';

class NewsDetailScreen extends StatelessWidget {
  final NewsItem item;
  const NewsDetailScreen({super.key, required this.item});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Noticia')),
      body: ListView(
        children: [
          if (item.image != null && item.image!.isNotEmpty)
            CachedNetworkImage(
              imageUrl: item.image!,
              width: double.infinity,
              fit: BoxFit.cover,
              errorWidget: (_, __, ___) => const SizedBox.shrink(),
            ),
          Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title,
                    style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Icon(Icons.schedule, size: 14, color: Colors.grey),
                    const SizedBox(width: 4),
                    Text(Fmt.date(item.date),
                        style: const TextStyle(color: Colors.grey)),
                    const Spacer(),
                    if (item.source != null)
                      Text(item.source!, style: const TextStyle(color: Colors.grey)),
                  ],
                ),
                const Divider(height: 28),
                Text(item.summary ?? 'Sin resumen disponible.',
                    style: const TextStyle(fontSize: 16, height: 1.6)),
                const SizedBox(height: 24),
                if (item.url != null && item.url!.isNotEmpty)
                  FilledButton.icon(
                    onPressed: () => launchUrl(Uri.parse(item.url!),
                        mode: LaunchMode.externalApplication),
                    icon: const Icon(Icons.open_in_new),
                    label: const Text('Leer artículo completo'),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
