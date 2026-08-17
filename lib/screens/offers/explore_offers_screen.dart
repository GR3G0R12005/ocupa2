import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api_exception.dart';
import '../../models/job_type.dart';
import '../../models/offer.dart';
import '../../services/api_service.dart';
import '../../widgets/offer_card.dart';
import 'offer_detail_screen.dart';

class ExploreOffersScreen extends StatefulWidget {
  const ExploreOffersScreen({super.key});

  @override
  State<ExploreOffersScreen> createState() => _ExploreOffersScreenState();
}

class _ExploreOffersScreenState extends State<ExploreOffersScreen> {
  late ApiService _api;
  List<JobType> _jobTypes = [];
  String? _jobTypeKey;
  String? _contractType;

  Future<List<Offer>>? _future;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _api = context.read<ApiService>();
    _future ??= _load();
    if (_jobTypes.isEmpty) _loadJobTypes();
  }

  Future<void> _loadJobTypes() async {
    try {
      final jt = await _api.jobTypes();
      if (mounted) setState(() => _jobTypes = jt);
    } catch (_) {}
  }

  Future<List<Offer>> _load() =>
      _api.offers(jobTypeKey: _jobTypeKey, contractType: _contractType);

  void _applyFilters() => setState(() => _future = _load());

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _FilterBar(
          jobTypes: _jobTypes,
          jobTypeKey: _jobTypeKey,
          contractType: _contractType,
          onJobType: (v) {
            _jobTypeKey = v;
            _applyFilters();
          },
          onContract: (v) {
            _contractType = v;
            _applyFilters();
          },
        ),
        Expanded(
          child: FutureBuilder<List<Offer>>(
            future: _future,
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              if (snap.hasError) {
                return Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.error_outline, size: 48, color: Colors.redAccent),
                      const SizedBox(height: 8),
                      Text(snap.error is ApiException
                          ? (snap.error as ApiException).message
                          : 'Error al cargar ofertas.'),
                      const SizedBox(height: 12),
                      OutlinedButton(onPressed: _applyFilters, child: const Text('Reintentar')),
                    ],
                  ),
                );
              }
              final offers = snap.data ?? [];
              if (offers.isEmpty) {
                return RefreshIndicator(
                  onRefresh: () async => _applyFilters(),
                  child: ListView(
                    children: const [
                      SizedBox(height: 160),
                      Icon(Icons.search_off, size: 56, color: Colors.grey),
                      SizedBox(height: 12),
                      Center(child: Text('No hay ofertas con estos filtros.',
                          style: TextStyle(color: Colors.grey))),
                    ],
                  ),
                );
              }
              return RefreshIndicator(
                onRefresh: () async => _applyFilters(),
                child: ListView.builder(
                  padding: const EdgeInsets.all(12),
                  itemCount: offers.length,
                  itemBuilder: (context, i) => OfferCard(
                    offer: offers[i],
                    onTap: () => Navigator.of(context).push(MaterialPageRoute(
                        builder: (_) => OfferDetailScreen(offerId: offers[i].id))),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _FilterBar extends StatelessWidget {
  final List<JobType> jobTypes;
  final String? jobTypeKey;
  final String? contractType;
  final ValueChanged<String?> onJobType;
  final ValueChanged<String?> onContract;

  const _FilterBar({
    required this.jobTypes,
    required this.jobTypeKey,
    required this.contractType,
    required this.onJobType,
    required this.onContract,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 10, 12, 10),
        child: Row(
          children: [
            Expanded(
              child: DropdownButtonFormField<String?>(
                initialValue: jobTypeKey,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Tipo de empleo',
                  isDense: true,
                  prefixIcon: Icon(Icons.work_outline, size: 20),
                ),
                items: [
                  const DropdownMenuItem<String?>(value: null, child: Text('Todos')),
                  ...jobTypes.map((jt) =>
                      DropdownMenuItem<String?>(value: jt.key, child: Text(jt.name))),
                ],
                onChanged: onJobType,
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: DropdownButtonFormField<String?>(
                initialValue: contractType,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Contrato',
                  isDense: true,
                  prefixIcon: Icon(Icons.description_outlined, size: 20),
                ),
                items: const [
                  DropdownMenuItem<String?>(value: null, child: Text('Todos')),
                  DropdownMenuItem<String?>(value: 'temporal', child: Text('Temporal')),
                  DropdownMenuItem<String?>(value: 'fijo', child: Text('Fijo')),
                  DropdownMenuItem<String?>(value: 'horas', child: Text('Por horas')),
                ],
                onChanged: onContract,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
