/// Modelos del Foro (temas y comentarios).
class ForumAuthor {
  final String id;
  final String nombre;
  ForumAuthor({required this.id, required this.nombre});

  factory ForumAuthor.fromJson(Map<String, dynamic> j) => ForumAuthor(
        id: (j['id'] ?? '').toString(),
        nombre: (j['nombre'] ?? j['name'] ?? 'Anónimo').toString(),
      );
}

class ForumComment {
  final String id;
  final String body;
  final ForumAuthor? author;
  final DateTime? createdAt;

  ForumComment({required this.id, required this.body, this.author, this.createdAt});

  factory ForumComment.fromJson(Map<String, dynamic> j) => ForumComment(
        id: (j['id'] ?? '').toString(),
        body: (j['body'] ?? '').toString(),
        author: j['author'] is Map
            ? ForumAuthor.fromJson(Map<String, dynamic>.from(j['author']))
            : null,
        createdAt:
            j['createdAt'] != null ? DateTime.tryParse(j['createdAt'].toString()) : null,
      );
}

class ForumTopic {
  final String id;
  final String title;
  final String? description;
  final ForumAuthor? author;
  final int commentsCount;
  final DateTime? createdAt;
  final DateTime? lastActivityAt;
  final List<ForumComment> comments;

  ForumTopic({
    required this.id,
    required this.title,
    this.description,
    this.author,
    this.commentsCount = 0,
    this.createdAt,
    this.lastActivityAt,
    this.comments = const [],
  });

  factory ForumTopic.fromJson(Map<String, dynamic> j) => ForumTopic(
        id: (j['id'] ?? '').toString(),
        title: (j['title'] ?? '').toString(),
        description: j['description']?.toString(),
        author: j['author'] is Map
            ? ForumAuthor.fromJson(Map<String, dynamic>.from(j['author']))
            : null,
        commentsCount: j['commentsCount'] is int
            ? j['commentsCount']
            : int.tryParse('${j['commentsCount'] ?? 0}') ?? 0,
        createdAt:
            j['createdAt'] != null ? DateTime.tryParse(j['createdAt'].toString()) : null,
        lastActivityAt: j['lastActivityAt'] != null
            ? DateTime.tryParse(j['lastActivityAt'].toString())
            : null,
        comments: (j['comments'] as List?)
                ?.map((e) => ForumComment.fromJson(Map<String, dynamic>.from(e)))
                .toList() ??
            const [],
      );
}
