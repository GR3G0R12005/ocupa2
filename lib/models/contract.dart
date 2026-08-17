/// Modelos de Contratos (se crean al elegir un ganador).
class ContractParty {
  final String id;
  final String? nombre;
  final String? email;
  ContractParty({required this.id, this.nombre, this.email});

  factory ContractParty.fromJson(Map<String, dynamic> j) => ContractParty(
        id: (j['id'] ?? '').toString(),
        nombre: j['nombre']?.toString(),
        email: j['email']?.toString(),
      );
}

class ContractComment {
  final ContractParty? by;
  final String body;
  final DateTime? createdAt;
  ContractComment({this.by, required this.body, this.createdAt});

  factory ContractComment.fromJson(Map<String, dynamic> j) => ContractComment(
        by: j['by'] is Map ? ContractParty.fromJson(Map<String, dynamic>.from(j['by'])) : null,
        body: (j['body'] ?? '').toString(),
        createdAt:
            j['createdAt'] != null ? DateTime.tryParse(j['createdAt'].toString()) : null,
      );
}

class ContractPhoto {
  final ContractParty? by;
  final String url;
  final String? description;
  final DateTime? createdAt;
  ContractPhoto({this.by, required this.url, this.description, this.createdAt});

  factory ContractPhoto.fromJson(Map<String, dynamic> j) => ContractPhoto(
        by: j['by'] is Map ? ContractParty.fromJson(Map<String, dynamic>.from(j['by'])) : null,
        url: (j['url'] ?? '').toString(),
        description: j['description']?.toString(),
        createdAt:
            j['createdAt'] != null ? DateTime.tryParse(j['createdAt'].toString()) : null,
      );
}

/// status: pending | active | rejected | cancelled
class Contract {
  final String id;
  final String? offerId;
  final String? jobTypeName;
  final ContractParty? contratante;
  final ContractParty? contratado;
  final String? myRole; // contratante | contratado
  final num? salary;
  final String? currency;
  final DateTime? startDate;
  final String? duration;
  final String status;
  final DateTime? createdAt;
  final String? cancelJustification;
  final List<ContractComment> comments;
  final List<ContractPhoto> photos;
  final Map<String, dynamic> raw;

  Contract({
    required this.id,
    this.offerId,
    this.jobTypeName,
    this.contratante,
    this.contratado,
    this.myRole,
    this.salary,
    this.currency,
    this.startDate,
    this.duration,
    this.status = 'pending',
    this.createdAt,
    this.cancelJustification,
    this.comments = const [],
    this.photos = const [],
    this.raw = const {},
  });

  bool get isContratante => myRole == 'contratante';

  String get statusLabel {
    switch (status) {
      case 'active':
        return 'Activo';
      case 'rejected':
        return 'Rechazado';
      case 'cancelled':
        return 'Cancelado';
      default:
        return 'Pendiente';
    }
  }

  factory Contract.fromJson(Map<String, dynamic> j) => Contract(
        id: (j['id'] ?? j['_id'] ?? '').toString(),
        offerId: j['offerId']?.toString(),
        jobTypeName: j['jobTypeName']?.toString(),
        contratante: j['contratante'] is Map
            ? ContractParty.fromJson(Map<String, dynamic>.from(j['contratante']))
            : null,
        contratado: j['contratado'] is Map
            ? ContractParty.fromJson(Map<String, dynamic>.from(j['contratado']))
            : null,
        myRole: j['myRole']?.toString(),
        salary: j['salary'] is num ? j['salary'] : num.tryParse('${j['salary']}'),
        currency: j['currency']?.toString(),
        startDate:
            j['startDate'] != null ? DateTime.tryParse(j['startDate'].toString()) : null,
        duration: j['duration']?.toString(),
        status: (j['status'] ?? 'pending').toString(),
        createdAt:
            j['createdAt'] != null ? DateTime.tryParse(j['createdAt'].toString()) : null,
        cancelJustification: j['cancelJustification']?.toString(),
        comments: (j['comments'] as List?)
                ?.map((e) => ContractComment.fromJson(Map<String, dynamic>.from(e)))
                .toList() ??
            const [],
        photos: (j['photos'] as List?)
                ?.map((e) => ContractPhoto.fromJson(Map<String, dynamic>.from(e)))
                .toList() ??
            const [],
        raw: j,
      );
}
