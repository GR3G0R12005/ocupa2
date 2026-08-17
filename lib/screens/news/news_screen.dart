import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../models/news_item.dart';
import '../../services/api_service.dart';
import '../../widgets/async_view.dart';
import 'news_detail_screen.dart';

class NewsScreen extends StatelessWidget {
  const NewsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final api = context.read<ApiService>();
    return AsyncView<List<NewsItem>>(
      loader: () => api.news(limit: 20),
      emptyMessage: 'No hay noticias por ahora.',
      builder: (context, items, reload) => RefreshIndicator(
        onRefresh: reload,
        child: ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: items.length,
          itemBuilder: (context, i) => _NewsCard(item: items[i]),
        ),
      ),
    );
  }
}

class _NewsCard extends StatelessWidget {
  final NewsItem item;
  const _NewsCard({required this.item});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () => Navigator.of(context).push(
            MaterialPageRoute(builder: (_) => NewsDetailScreen(item: item))),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (item.image != null && item.image!.isNotEmpty)
              CachedNetworkImage(
                imageUrl: item.image!,
                height: 170,
                width: double.infinity,
                fit: BoxFit.cover,
                placeholder: (_, __) => Container(
                    height: 170, color: Colors.grey.shade200,
                    child: const Center(child: CircularProgressIndicator())),
                errorWidget: (_, __, ___) => Container(
                    height: 170, color: Colors.grey.shade200,
                    child: const Icon(Icons.image_not_supported, color: Colors.grey)),
              ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      maxLines: 2, overflow: TextOverflow.ellipsis),
                  if (item.summary != null) ...[
                    const SizedBox(height: 6),
                    Text(item.summary!,
                        style: const TextStyle(color: Colors.black54),
                        maxLines: 3, overflow: TextOverflow.ellipsis),
                  ],
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      const Icon(Icons.schedule, size: 14, color: Colors.grey),
                      const SizedBox(width: 4),
                      Text(Fmt.date(item.date),
                          style: const TextStyle(fontSize: 12, color: Colors.grey)),
                      const Spacer(),
                      if (item.source != null)
                        Text(item.source!,
                            style: const TextStyle(fontSize: 12, color: Colors.grey)),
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
