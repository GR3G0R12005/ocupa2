import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/theme.dart';
import '../../models/application.dart';
import '../../services/api_service.dart';
import '../../widgets/async_view.dart';
import '../offers/offer_detail_screen.dart';

class MyApplicationsScreen extends StatelessWidget {
  const MyApplicationsScreen({super.key});

  Color _statusColor(Application a) {
    if (a.isWinner) return Colors.green;
    if (a.isFinalist) return AppTheme.accent;
    if (a.isDiscarded) return Colors.grey;
    return Colors.orange;
  }

  @override
  Widget build(BuildContext context) {
    final api = context.read<ApiService>();
    return AsyncView<List<Application>>(
      loader: () => api.myApplications(),
      emptyMessage: 'No has aplicado a ninguna oferta todavía.',
      builder: (context, apps, reload) => RefreshIndicator(
        onRefresh: reload,
        child: ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: apps.length,
          itemBuilder: (context, i) {
            final a = apps[i];
            final jobName = a.offer?['jobTypeName']?.toString() ??
                a.offer?['jobTypeKey']?.toString() ??
                'Oferta';
            final color = _statusColor(a);
            return Card(
              margin: const EdgeInsets.only(bottom: 12),
              child: ListTile(
                contentPadding: const EdgeInsets.all(12),
                title: Text(jobName,
                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                subtitle: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (a.comment != null) ...[
                      const SizedBox(height: 4),
                      Text(a.comment!,
                          maxLines: 2, overflow: TextOverflow.ellipsis),
                    ],
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                          decoration: BoxDecoration(
                            color: color.withValues(alpha: 0.15),
                            borderRadius: BorderRadius.circular(12),
                          ),
                          child: Text(a.statusLabel,
                              style: TextStyle(
                                  color: color, fontWeight: FontWeight.w600, fontSize: 12)),
                        ),
                        if (a.rating != null) ...[
                          const SizedBox(width: 8),
                          const Icon(Icons.star, size: 15, color: Colors.amber),
                          Text(' ${a.rating}/5', style: const TextStyle(fontSize: 12)),
                        ],
                        if (a.isWinner) ...[
                          const Spacer(),
                          const Icon(Icons.emoji_events, color: Colors.green, size: 18),
                        ],
                      ],
                    ),
                  ],
                ),
                onTap: a.offerId == null
                    ? null
                    : () => Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => OfferDetailScreen(offerId: a.offerId!))),
              ),
            );
          },
        ),
      ),
    );
  }
}
