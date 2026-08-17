import 'package:latlong2/latlong.dart';

/// Pregunta adicional definida por quien publica la oferta.
class OfferQuestion {
  final String id;
  final String label;
  final String type; // text | date | select | check
  final bool required;
  final List<String> options;

  OfferQuestion({
    required this.id,
    required this.label,
    required this.type,
    this.required = false,
    this.options = const [],
  });

  factory OfferQuestion.fromJson(Map<String, dynamic> j) => OfferQuestion(
        id: (j['id'] ?? j['_id'] ?? j['questionId'] ?? j['label'] ?? '').toString(),
        label: (j['label'] ?? j['text'] ?? '').toString(),
        type: (j['type'] ?? 'text').toString(),
        required: j['required'] == true,
        options: (j['options'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      );
}

/// Oferta de empleo publicada.
class Offer {
  final String id;
  final String? jobTypeKey;
  final String? jobTypeName;
  final String? contractType; // temporal | fijo | horas
  final String? description;
  final String? address;
  final String? photo;
  final double? lat;
  final double? lng;
  final num? paymentAmount;
  final String? paymentCurrency;
  final DateTime? deadline;
  final bool active;
  final int likesCount;
  final bool likedByMe;
  final int applicationsCount;
  final List<OfferQuestion> questions;
  final Map<String, dynamic> customAnswers;
  final Map<String, dynamic> raw;

  Offer({
    required this.id,
    this.jobTypeKey,
    this.jobTypeName,
    this.contractType,
    this.description,
    this.address,
    this.photo,
    this.lat,
    this.lng,
    this.paymentAmount,
    this.paymentCurrency,
    this.deadline,
    this.active = true,
    this.likesCount = 0,
    this.likedByMe = false,
    this.applicationsCount = 0,
    this.questions = const [],
    this.customAnswers = const {},
    this.raw = const {},
  });

  LatLng? get latLng => (lat != null && lng != null) ? LatLng(lat!, lng!) : null;

  static double? _toD(dynamic v) => v == null ? null : double.tryParse(v.toString());

  factory Offer.fromJson(Map<String, dynamic> j) {
    final loc = j['location'];
    double? lat, lng;
    if (loc is Map) {
      lat = _toD(loc['lat']);
      lng = _toD(loc['lng'] ?? loc['lon'] ?? loc['long']);
    }
    lat ??= _toD(j['lat']);
    lng ??= _toD(j['lng']);

    final pay = j['payment'];
    num? amount;
    String? currency;
    if (pay is Map) {
      amount = pay['amount'] is num ? pay['amount'] : num.tryParse('${pay['amount']}');
      currency = pay['currency']?.toString();
    }

    final qs = (j['questions'] as List?)
            ?.map((e) => OfferQuestion.fromJson(Map<String, dynamic>.from(e)))
            .toList() ??
        const [];

    return Offer(
      id: (j['id'] ?? j['_id'] ?? '').toString(),
      jobTypeKey: j['jobTypeKey']?.toString(),
      jobTypeName: (j['jobTypeName'] ?? j['jobType']?['name'] ?? j['jobType'])?.toString(),
      contractType: j['contractType']?.toString(),
      description: j['description']?.toString(),
      address: j['address']?.toString(),
      photo: j['photo']?.toString(),
      lat: lat,
      lng: lng,
      paymentAmount: amount,
      paymentCurrency: currency,
      deadline: j['deadline'] != null ? DateTime.tryParse(j['deadline'].toString()) : null,
      active: j['active'] == null ? true : j['active'] == true,
      likesCount: (j['likesCount'] ?? j['likes'] ?? 0) is int
          ? (j['likesCount'] ?? j['likes'] ?? 0)
          : int.tryParse('${j['likesCount'] ?? j['likes'] ?? 0}') ?? 0,
      likedByMe: j['liked'] == true || j['likedByMe'] == true,
      applicationsCount: (j['applicationsCount'] ?? j['applicantsCount'] ?? 0) is int
          ? (j['applicationsCount'] ?? j['applicantsCount'] ?? 0)
          : int.tryParse('${j['applicationsCount'] ?? j['applicantsCount'] ?? 0}') ?? 0,
      questions: qs,
      customAnswers: j['customAnswers'] is Map
          ? Map<String, dynamic>.from(j['customAnswers'])
          : const {},
      raw: j,
    );
  }
}
