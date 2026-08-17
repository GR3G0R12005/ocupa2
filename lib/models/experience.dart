/// Experiencia laboral del aplicante (con certificado opcional).
class Experience {
  final String id;
  final String title;
  final String description;
  final String? jobTypeKey;
  final String? certificateImage;
  final Map<String, dynamic> raw;

  Experience({
    required this.id,
    required this.title,
    required this.description,
    this.jobTypeKey,
    this.certificateImage,
    this.raw = const {},
  });

  factory Experience.fromJson(Map<String, dynamic> j) => Experience(
        id: (j['id'] ?? j['_id'] ?? '').toString(),
        title: (j['title'] ?? '').toString(),
        description: (j['description'] ?? '').toString(),
        jobTypeKey: j['jobTypeKey']?.toString(),
        certificateImage: j['certificateImage']?.toString(),
        raw: j,
      );
}
