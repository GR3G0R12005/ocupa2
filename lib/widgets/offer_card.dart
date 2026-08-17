import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../core/formatters.dart';
import '../core/theme.dart';
import '../models/offer.dart';

/// Etiqueta legible del tipo de contrato.
String contractTypeLabel(String? t) {
  switch (t) {
    case 'temporal':
      return 'Temporal';
    case 'fijo':
      return 'Fijo';
    case 'horas':
      return 'Por horas';
    default:
      return t ?? '—';
  }
}

class OfferCard extends StatelessWidget {
  final Offer offer;
  final VoidCallback onTap;
  const OfferCard({super.key, required this.offer, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: InkWell(
        onTap: onTap,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Stack(
              children: [
                if (offer.photo != null && offer.photo!.isNotEmpty)
                  CachedNetworkImage(
                    imageUrl: offer.photo!,
                    height: 160,
                    width: double.infinity,
                    fit: BoxFit.cover,
                    placeholder: (_, __) =>
                        Container(height: 160, color: Colors.grey.shade200),
                    errorWidget: (_, __, ___) => Container(
                        height: 160,
                        color: Colors.grey.shade300,
                        child: const Icon(Icons.work_outline, size: 40, color: Colors.grey)),
                  )
                else
                  Container(
                      height: 160,
                      width: double.infinity,
                      color: AppTheme.primary.withValues(alpha: 0.1),
                      child: const Icon(Icons.work_outline, size: 40, color: AppTheme.primary)),
                Positioned(
                  top: 10,
                  left: 10,
                  child: _Chip(
                    label: contractTypeLabel(offer.contractType),
                    color: AppTheme.primary,
                  ),
                ),
                if (!offer.active)
                  Positioned(
                    top: 10,
                    right: 10,
                    child: _Chip(label: 'Inactiva', color: Colors.grey.shade700),
                  ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(offer.jobTypeName ?? offer.jobTypeKey ?? 'Oferta',
                      style: const TextStyle(fontSize: 17, fontWeight: FontWeight.bold)),
                  if (offer.description != null) ...[
                    const SizedBox(height: 4),
                    Text(offer.description!,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(color: Colors.black54)),
                  ],
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(Icons.place_outlined, size: 16, color: Colors.grey),
                      const SizedBox(width: 4),
                      Expanded(
                        child: Text(offer.address ?? 'Sin dirección',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(fontSize: 13, color: Colors.grey)),
                      ),
                    ],
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      if (offer.paymentAmount != null) ...[
                        const Icon(Icons.payments_outlined,
                            size: 16, color: Colors.green),
                        const SizedBox(width: 4),
                        Text(
                          Fmt.money(offer.paymentAmount,
                              currency: offer.paymentCurrency ?? 'DOP'),
                          style: const TextStyle(
                              fontWeight: FontWeight.w600, color: Colors.green),
                        ),
                      ],
                      const Spacer(),
                      const Icon(Icons.favorite, size: 15, color: Colors.redAccent),
                      const SizedBox(width: 3),
                      Text('${offer.likesCount}',
                          style: const TextStyle(fontSize: 13, color: Colors.grey)),
                      const SizedBox(width: 10),
                      const Icon(Icons.event, size: 15, color: Colors.grey),
                      const SizedBox(width: 3),
                      Text(Fmt.date(offer.deadline),
                          style: const TextStyle(fontSize: 13, color: Colors.grey)),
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

class _Chip extends StatelessWidget {
  final String label;
  final Color color;
  const _Chip({required this.label, required this.color});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(label,
          style: const TextStyle(
              color: Colors.white, fontSize: 12, fontWeight: FontWeight.w600)),
    );
  }
}
