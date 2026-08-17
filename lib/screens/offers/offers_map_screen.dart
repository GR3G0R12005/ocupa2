import 'package:flutter/material.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../models/offer.dart';
import '../../services/api_service.dart';
import '../../widgets/async_view.dart';
import 'offer_detail_screen.dart';

/// Mapa de ofertas con OpenStreetMap (sin API key).
class OffersMapScreen extends StatelessWidget {
  const OffersMapScreen({super.key});

  static const _defaultCenter = LatLng(18.4861, -69.9312); // Santo Domingo

  @override
  Widget build(BuildContext context) {
    final api = context.read<ApiService>();
    return AsyncView<List<Offer>>(
      loader: () => api.offers(),
      // El "vacío" real aquí es que ninguna oferta tenga ubicación.
      isEmpty: (offers) => offers.where((o) => o.latLng != null).isEmpty,
      emptyMessage: 'Ninguna oferta tiene ubicación en el mapa.',
      builder: (context, offers, reload) {
        final located = offers.where((o) => o.latLng != null).toList();
        final center = located.isNotEmpty ? located.first.latLng! : _defaultCenter;
        return Stack(
          children: [
            FlutterMap(
              options: MapOptions(
                initialCenter: center,
                initialZoom: located.isNotEmpty ? 12 : 8,
              ),
              children: [
                TileLayer(
                  urlTemplate: 'https://tile.openstreetmap.org/{z}/{x}/{y}.png',
                  userAgentPackageName: 'com.ocupa2.ocupa2',
                ),
                MarkerLayer(
                  markers: [
                    for (final o in located)
                      Marker(
                        point: o.latLng!,
                        width: 44,
                        height: 44,
                        child: GestureDetector(
                          onTap: () => _showOffer(context, o),
                          child: const Icon(Icons.location_on,
                              color: AppTheme.primary, size: 44),
                        ),
                      ),
                  ],
                ),
              ],
            ),
            Positioned(
              right: 12,
              bottom: 12,
              child: FloatingActionButton.small(
                onPressed: reload,
                child: const Icon(Icons.refresh),
              ),
            ),
            Positioned(
              left: 12,
              top: 12,
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(20),
                  boxShadow: const [BoxShadow(color: Colors.black26, blurRadius: 4)],
                ),
                child: Text('${located.length} oferta(s) en el mapa',
                    style: const TextStyle(fontWeight: FontWeight.w600)),
              ),
            ),
          ],
        );
      },
    );
  }

  void _showOffer(BuildContext context, Offer o) {
    showModalBottomSheet(
      context: context,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(o.jobTypeName ?? o.jobTypeKey ?? 'Oferta',
                style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
            const SizedBox(height: 6),
            Text(o.address ?? 'Sin dirección', style: const TextStyle(color: Colors.grey)),
            const SizedBox(height: 8),
            if (o.description != null)
              Text(o.description!, maxLines: 3, overflow: TextOverflow.ellipsis),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () {
                Navigator.pop(context);
                Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => OfferDetailScreen(offerId: o.id)));
              },
              child: const Text('Ver detalle'),
            ),
          ],
        ),
      ),
    );
  }
}
