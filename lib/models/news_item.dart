/// Noticia de empleo (fuente remolacha.net vía el API).
class NewsItem {
  final String title;
  final String? image;
  final String? summary;
  final DateTime? date;
  final String? url;
  final String? source;

  NewsItem({
    required this.title,
    this.image,
    this.summary,
    this.date,
    this.url,
    this.source,
  });

  factory NewsItem.fromJson(Map<String, dynamic> j) => NewsItem(
        title: (j['title'] ?? '').toString(),
        image: j['image']?.toString(),
        summary: j['summary']?.toString(),
        date: j['date'] != null ? DateTime.tryParse(j['date'].toString()) : null,
        url: j['url']?.toString(),
        source: j['source']?.toString(),
      );
}
