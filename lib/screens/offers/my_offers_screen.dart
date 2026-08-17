import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../models/offer.dart';
import '../../services/api_service.dart';
import '../../widgets/async_view.dart';
import '../../widgets/offer_card.dart';
import 'offer_applicants_screen.dart';
import 'publish_offer_screen.dart';

class MyOffersScreen extends StatelessWidget {
  const MyOffersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final api = context.read<ApiService>();
    return Scaffold(
      body: AsyncView<List<Offer>>(
        loader: () => api.myOffers(),
        emptyMessage: 'Aún no has publicado ofertas.',
        builder: (context, offers, reload) => RefreshIndicator(
          onRefresh: reload,
          child: ListView.builder(
            padding: const EdgeInsets.all(12),
            itemCount: offers.length,
            itemBuilder: (context, i) => OfferCard(
              offer: offers[i],
              onTap: () async {
                await Navigator.of(context).push(MaterialPageRoute(
                    builder: (_) => OfferApplicantsScreen(offer: offers[i])));
                reload();
              },
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => Navigator.of(context)
            .push(MaterialPageRoute(builder: (_) => const PublishOfferScreen())),
        icon: const Icon(Icons.add),
        label: const Text('Publicar'),
      ),
    );
  }
}
