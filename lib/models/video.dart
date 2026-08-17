/// Video educativo de YouTube (curado por el admin).
class Video {
  final String id;
  final String youtubeId;
  final String? url;
  final String title;
  final String? description;
  final String? thumbnail;

  Video({
    required this.id,
    required this.youtubeId,
    this.url,
    required this.title,
    this.description,
    this.thumbnail,
  });

  String get thumbUrl =>
      thumbnail ?? 'https://img.youtube.com/vi/$youtubeId/hqdefault.jpg';

  String get watchUrl => url ?? 'https://www.youtube.com/watch?v=$youtubeId';

  factory Video.fromJson(Map<String, dynamic> j) => Video(
        id: (j['id'] ?? j['_id'] ?? j['youtubeId'] ?? '').toString(),
        youtubeId: (j['youtubeId'] ?? '').toString(),
        url: j['url']?.toString(),
        title: (j['title'] ?? '').toString(),
        description: j['description']?.toString(),
        thumbnail: j['thumbnail']?.toString(),
      );
}
