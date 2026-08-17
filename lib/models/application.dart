/// Aplicación de un usuario a una oferta.
/// status: applied | discarded | finalist | winner
class Application {
  final String id;
  final String? offerId;
  final String? comment;
  final String status;
  final int? rating;
  final String? applicantId;
  final String? applicantName;
  final DateTime? createdAt;
  final List<Map<String, dynamic>> answers;
  // Datos anidados de la oferta cuando el endpoint los incluye (mis aplicaciones).
  final Map<String, dynamic>? offer;
  final Map<String, dynamic> raw;

  Application({
    required this.id,
    this.offerId,
    this.comment,
    this.status = 'applied',
    this.rating,
    this.applicantId,
    this.applicantName,
    this.createdAt,
    this.answers = const [],
    this.offer,
    this.raw = const {},
  });

  bool get isDiscarded => status == 'discarded';
  bool get isFinalist => status == 'finalist';
  bool get isWinner => status == 'winner';

  String get statusLabel {
    switch (status) {
      case 'discarded':
        return 'Descartado';
      case 'finalist':
        return 'Finalista';
      case 'winner':
        return 'Ganador';
      default:
        return 'En revisión';
    }
  }

  factory Application.fromJson(Map<String, dynamic> j) {
    final applicant = j['applicant'] ?? j['user'];
    return Application(
      id: (j['id'] ?? j['_id'] ?? '').toString(),
      offerId: (j['offerId'] ?? j['offer']?['id'] ?? j['offer']?['_id'])?.toString(),
      comment: j['comment']?.toString(),
      status: (j['status'] ?? 'applied').toString(),
      rating: j['rating'] is int ? j['rating'] : int.tryParse('${j['rating']}'),
      applicantId: (applicant is Map ? applicant['id'] : j['applicantId'])?.toString(),
      applicantName:
          (applicant is Map ? (applicant['nombre'] ?? applicant['name']) : null)?.toString(),
      createdAt:
          j['createdAt'] != null ? DateTime.tryParse(j['createdAt'].toString()) : null,
      answers: (j['answers'] as List?)
              ?.map((e) => Map<String, dynamic>.from(e))
              .toList() ??
          const [],
      offer: j['offer'] is Map ? Map<String, dynamic>.from(j['offer']) : null,
      raw: j,
    );
  }
}
