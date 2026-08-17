import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/formatters.dart';
import '../../core/theme.dart';
import '../../models/contract.dart';
import '../../services/api_service.dart';
import 'contract_detail_screen.dart';

class MyContractsScreen extends StatefulWidget {
  const MyContractsScreen({super.key});

  @override
  State<MyContractsScreen> createState() => _MyContractsScreenState();
}

class _MyContractsScreenState extends State<MyContractsScreen> {
  late ApiService _api;
  String? _filter; // null | active | inactive
  late Future<List<Contract>> _future;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _api = context.read<ApiService>();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _reload());
  }

  void _reload() => setState(() => _future = _api.myContracts(status: _filter));

  void _setFilter(String? f) {
    _filter = f;
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: Row(
            children: [
              _chip('Todos', null),
              const SizedBox(width: 8),
              _chip('Activos', 'active'),
              const SizedBox(width: 8),
              _chip('Inactivos', 'inactive'),
            ],
          ),
        ),
        Expanded(
          child: FutureBuilder<List<Contract>>(
            future: _future,
            builder: (context, snap) {
              if (snap.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final contracts = snap.data ?? [];
              if (contracts.isEmpty) {
                return RefreshIndicator(
                  onRefresh: () async => _reload(),
                  child: ListView(children: const [
                    SizedBox(height: 160),
                    Icon(Icons.handshake_outlined, size: 56, color: Colors.grey),
                    SizedBox(height: 12),
                    Center(child: Text('No tienes contratos.',
                        style: TextStyle(color: Colors.grey))),
                  ]),
                );
              }
              return RefreshIndicator(
                onRefresh: () async => _reload(),
                child: ListView.builder(
                  padding: const EdgeInsets.symmetric(horizontal: 12),
                  itemCount: contracts.length,
                  itemBuilder: (context, i) => _ContractTile(
                    contract: contracts[i],
                    onTap: () async {
                      await Navigator.of(context).push(MaterialPageRoute(
                          builder: (_) => ContractDetailScreen(contractId: contracts[i].id)));
                      _reload();
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _chip(String label, String? value) {
    final selected = _filter == value;
    return ChoiceChip(
      label: Text(label),
      selected: selected,
      onSelected: (_) => _setFilter(value),
      selectedColor: AppTheme.primary,
      labelStyle: TextStyle(color: selected ? Colors.white : Colors.black87),
    );
  }
}

class _ContractTile extends StatelessWidget {
  final Contract contract;
  final VoidCallback onTap;
  const _ContractTile({required this.contract, required this.onTap});

  Color get _color {
    switch (contract.status) {
      case 'active':
        return Colors.green;
      case 'rejected':
      case 'cancelled':
        return Colors.red;
      default:
        return Colors.orange;
    }
  }

  @override
  Widget build(BuildContext context) {
    final other = contract.isContratante ? contract.contratado : contract.contratante;
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: ListTile(
        contentPadding: const EdgeInsets.all(12),
        leading: CircleAvatar(
          backgroundColor: _color.withValues(alpha: 0.15),
          child: Icon(Icons.handshake, color: _color),
        ),
        title: Text(contract.jobTypeName ?? 'Contrato',
            style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Soy: ${contract.myRole ?? '—'}'),
            if (other?.nombre != null) Text('Con: ${other!.nombre}'),
            if (contract.salary != null)
              Text(Fmt.money(contract.salary, currency: contract.currency ?? 'DOP')),
          ],
        ),
        trailing: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
          decoration: BoxDecoration(
            color: _color.withValues(alpha: 0.15),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(contract.statusLabel,
              style: TextStyle(color: _color, fontWeight: FontWeight.w600, fontSize: 12)),
        ),
        onTap: onTap,
      ),
    );
  }
}
