/// Pago realizado en la plataforma (para publicar ofertas).
class Payment {
  final String id;
  final num? amount;
  final String? currency;
  final String? status;
  final String? cardLast4;
  final DateTime? createdAt;
  final Map<String, dynamic> raw;

  Payment({
    required this.id,
    this.amount,
    this.currency,
    this.status,
    this.cardLast4,
    this.createdAt,
    this.raw = const {},
  });

  factory Payment.fromJson(Map<String, dynamic> j) => Payment(
        id: (j['id'] ?? j['_id'] ?? '').toString(),
        amount: j['amount'] is num ? j['amount'] : num.tryParse('${j['amount']}'),
        currency: (j['currency'] ?? 'USD').toString(),
        status: j['status']?.toString(),
        cardLast4: (j['cardLast4'] ?? j['last4'])?.toString(),
        createdAt:
            j['createdAt'] != null ? DateTime.tryParse(j['createdAt'].toString()) : null,
        raw: j,
      );
}
