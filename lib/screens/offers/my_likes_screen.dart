import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/offer.dart';
import '../../services/api_service.dart';
import '../../widgets/async_view.dart';
import '../../widgets/offer_card.dart';
import 'offer_detail_screen.dart';

class MyLikesScreen extends StatelessWidget {
  const MyLikesScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final api = context.read<ApiService>();
    return AsyncView<List<Offer>>(
      loader: () => api.myLikes(),
      emptyMessage: 'No has dado me gusta a ninguna oferta.',
      builder: (context, offers, reload) => RefreshIndicator(
        onRefresh: reload,
        child: ListView.builder(
          padding: const EdgeInsets.all(12),
          itemCount: offers.length,
          itemBuilder: (context, i) => OfferCard(
            offer: offers[i],
            onTap: () async {
              await Navigator.of(context).push(MaterialPageRoute(
                  builder: (_) => OfferDetailScreen(offerId: offers[i].id)));
              reload();
            },
          ),
        ),
      ),
    );
  }
}
