import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../core/theme.dart';
import '../../models/offer.dart';
import '../../services/api_service.dart';
import '../../widgets/async_view.dart';
import '../../widgets/offer_card.dart';
import 'apply_screen.dart';

class OfferDetailScreen extends StatefulWidget {
  final String offerId;
  const OfferDetailScreen({super.key, required this.offerId});

  @override
  State<OfferDetailScreen> createState() => _OfferDetailScreenState();
}

class _OfferDetailScreenState extends State<OfferDetailScreen> {
  late ApiService _api;
  bool? _liked;
  int? _likes;
  bool _likeBusy = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _api = context.read<ApiService>();
  }

  Future<void> _toggleLike(Offer offer) async {
    if (_likeBusy) return;
    setState(() => _likeBusy = true);
    final currentlyLiked = _liked ?? offer.likedByMe;
    try {
      final res = currentlyLiked
          ? await _api.unlike(offer.id)
          : await _api.like(offer.id);
      setState(() {
        _liked = res.liked;
        _likes = res.likesCount;
      });
    } catch (_) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No se pudo actualizar el me gusta.')));
      }
    } finally {
      if (mounted) setState(() => _likeBusy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Detalle de la oferta')),
      body: AsyncView<Offer>(
        loader: () => _api.offer(widget.offerId),
        builder: (context, offer, reload) {
          final liked = _liked ?? offer.likedByMe;
          final likes = _likes ?? offer.likesCount;
          return Stack(
            children: [
              ListView(
                padding: const EdgeInsets.only(bottom: 90),
                children: [
                  if (offer.photo != null && offer.photo!.isNotEmpty)
                    CachedNetworkImage(
                      imageUrl: offer.photo!,
                      width: double.infinity,
                      height: 220,
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) => Container(
                          height: 220, color: Colors.grey.shade200,
                          child: const Icon(Icons.work_outline, size: 48)),
                    ),
                  Padding(
                    padding: const EdgeInsets.all(16),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Expanded(
                              child: Text(offer.jobTypeName ?? offer.jobTypeKey ?? 'Oferta',
                                  style: const TextStyle(
                                      fontSize: 22, fontWeight: FontWeight.bold)),
                            ),
                            IconButton(
                              onPressed: () => _toggleLike(offer),
                              icon: Icon(
                                liked ? Icons.favorite : Icons.favorite_border,
                                color: Colors.redAccent,
                              ),
                            ),
                            Text('$likes'),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 8,
                          runSpacing: 8,
                          children: [
                            _Tag(Icons.description_outlined,
                                contractTypeLabel(offer.contractType)),
                            if (offer.paymentAmount != null)
                              _Tag(
                                  Icons.payments_outlined,
                                  Fmt.money(offer.paymentAmount,
                                      currency: offer.paymentCurrency ?? 'DOP'),
                                  color: Colors.green),
                            _Tag(Icons.event, 'Cierra: ${Fmt.date(offer.deadline)}'),
                            if (!offer.active)
                              _Tag(Icons.block, 'Inactiva', color: Colors.grey),
                          ],
                        ),
                        const Divider(height: 28),
                        const _SectionTitle('Descripción'),
                        Text(offer.description ?? 'Sin descripción.',
                            style: const TextStyle(fontSize: 15, height: 1.5)),
                        const SizedBox(height: 16),
                        const _SectionTitle('Ubicación'),
                        Row(
                          children: [
                            const Icon(Icons.place_outlined, size: 18, color: Colors.grey),
                            const SizedBox(width: 6),
                            Expanded(child: Text(offer.address ?? 'Sin dirección')),
                          ],
                        ),
                        if (offer.latLng != null) ...[
                          const SizedBox(height: 10),
                          _MiniMap(point: offer.latLng!),
                        ],
                        if (offer.customAnswers.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          const _SectionTitle('Detalles adicionales'),
                          ...offer.customAnswers.entries.map((e) => Padding(
                                padding: const EdgeInsets.symmetric(vertical: 2),
                                child: Text('• ${e.key}: ${e.value}'),
                              )),
                        ],
                        if (offer.questions.isNotEmpty) ...[
                          const SizedBox(height: 16),
                          const _SectionTitle('Preguntas para aplicar'),
                          ...offer.questions.map((q) => Padding(
                                padding: const EdgeInsets.symmetric(vertical: 2),
                                child: Text('• ${q.label}${q.required ? ' *' : ''}',
                                    style: const TextStyle(color: Colors.black54)),
                              )),
                        ],
                        const SizedBox(height: 16),
                        Container(
                          padding: const EdgeInsets.all(12),
                          decoration: BoxDecoration(
                            color: Colors.amber.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.visibility_off_outlined,
                                  size: 18, color: Colors.orange),
                              SizedBox(width: 8),
                              Expanded(
                                child: Text(
                                  'La identidad de quien publica permanece oculta hasta '
                                  'que seas seleccionado como ganador.',
                                  style: TextStyle(fontSize: 13),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
              if (offer.active)
                Positioned(
                  left: 16,
                  right: 16,
                  bottom: 16,
                  child: FilledButton.icon(
                    onPressed: () async {
                      final applied = await Navigator.of(context).push<bool>(
                          MaterialPageRoute(builder: (_) => ApplyScreen(offer: offer)));
                      if (applied == true) reload();
                    },
                    icon: const Icon(Icons.send),
                    label: const Text('Aplicar a esta oferta'),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  final String text;
  const _SectionTitle(this.text);
  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.only(bottom: 6),
        child: Text(text,
            style: const TextStyle(
                fontSize: 16, fontWeight: FontWeight.bold, color: AppTheme.primary)),
      );
}

class _Tag extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  const _Tag(this.icon, this.label, {this.color = AppTheme.primary});
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 15, color: color),
          const SizedBox(width: 4),
          Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w600, fontSize: 13)),
        ],
      ),
    );
  }
}

class _MiniMap extends StatelessWidget {
  final LatLng point;
  const _MiniMap({required this.point});
  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: SizedBox(
        height: 160,
        child: FlutterMap(
          options: MapOptions(
            initialCenter: point,
            initialZoom: 14,
            interactionOptions:
                const InteractionOptions(flags: InteractiveFlag.none),
          ),
          children: [
            TileLayer(
              urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
              userAgentPackageName: 'com.ocupa2.ocupa2',
            ),
            MarkerLayer(markers: [
              Marker(
                point: point,
                width: 40,
                height: 40,
                child: const Icon(Icons.location_on, color: AppTheme.primary, size: 40),
              ),
            ]),
          ],
        ),
      ),
    );
  }
}
