import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../models/video.dart';
import '../../services/api_service.dart';
import '../../widgets/async_view.dart';

class VideosScreen extends StatelessWidget {
  const VideosScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final api = context.read<ApiService>();
    return AsyncView<List<Video>>(
      loader: () => api.videos(),
      emptyMessage: 'No hay videos por ahora.',
      builder: (context, videos, reload) => RefreshIndicator(
        onRefresh: reload,
        child: ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: videos.length,
          itemBuilder: (context, i) => _VideoCard(video: videos[i]),
        ),
      ),
    );
  }
}

class _VideoCard extends StatelessWidget {
  final Video video;
  const _VideoCard({required this.video});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: () =>
            launchUrl(Uri.parse(video.watchUrl), mode: LaunchMode.externalApplication),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              alignment: Alignment.center,
              children: [
                CachedNetworkImage(
                  imageUrl: video.thumbUrl,
                  height: 190,
                  width: double.infinity,
                  fit: BoxFit.cover,
                  placeholder: (_, __) => Container(
                      height: 190, color: Colors.grey.shade200),
                  errorWidget: (_, __, ___) => Container(
                      height: 190, color: Colors.grey.shade300,
                      child: const Icon(Icons.ondemand_video, size: 40, color: Colors.grey)),
                ),
                Container(
                  decoration: BoxDecoration(
                    color: Colors.black.withValues(alpha: 0.55),
                    shape: BoxShape.circle,
                  ),
                  padding: const EdgeInsets.all(12),
                  child: const Icon(Icons.play_arrow, color: Colors.white, size: 36),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(video.title,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      maxLines: 2, overflow: TextOverflow.ellipsis),
                  if (video.description != null && video.description!.isNotEmpty) ...[
                    const SizedBox(height: 6),
                    Text(video.description!,
                        style: const TextStyle(color: Colors.black54),
                        maxLines: 2, overflow: TextOverflow.ellipsis),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
