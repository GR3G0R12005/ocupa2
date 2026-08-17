import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api_exception.dart';
import '../../core/formatters.dart';
import '../../core/theme.dart';
import '../../models/application.dart';
import '../../models/offer.dart';
import '../../services/api_service.dart';

class OfferApplicantsScreen extends StatefulWidget {
  final Offer offer;
  const OfferApplicantsScreen({super.key, required this.offer});

  @override
  State<OfferApplicantsScreen> createState() => _OfferApplicantsScreenState();
}

class _OfferApplicantsScreenState extends State<OfferApplicantsScreen> {
  late ApiService _api;
  late Future<List<Application>> _future;
  bool _deactivating = false;
  late bool _active;

  bool _inited = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _api = context.read<ApiService>();
    if (!_inited) {
      _inited = true;
      _active = widget.offer.active;
      _future = _api.offerApplications(widget.offer.id);
    }
  }

  void _reload() =>
      setState(() => _future = _api.offerApplications(widget.offer.id));

  Future<void> _update(Application a,
      {int? rating, String? status, Map<String, dynamic>? terms}) async {
    try {
      await _api.updateApplication(
        a.id,
        rating: rating,
        status: status,
        salary: terms?['salary'] as num?,
        currency: terms?['currency'] as String?,
        startDate: terms?['startDate'] as String?,
        duration: terms?['duration'] as String?,
      );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
        content: Text(status == 'winner'
            ? '¡Ganador elegido! Se creó un contrato.'
            : 'Aplicación actualizada.'),
        backgroundColor: Colors.green,
      ));
      _reload();
    } on ApiException catch (e) {
      _err(e.message);
    } catch (_) {
      _err('No se pudo actualizar.');
    }
  }

  Future<void> _chooseWinner(Application a) async {
    final confirmed = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => _WinnerDialog(applicantName: a.applicantName ?? 'este aplicante'),
    );
    if (confirmed == null) return;
    // confirmed == {} => sin términos; con datos => términos.
    await _update(a, status: 'winner', terms: confirmed.isEmpty ? null : confirmed);
  }

  Future<void> _deactivate() async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Desactivar oferta'),
        content: const Text(
            'La oferta dejará de aparecer y no admitirá nuevas aplicaciones. ¿Continuar?'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context, false), child: const Text('No')),
          FilledButton(onPressed: () => Navigator.pop(context, true), child: const Text('Sí')),
        ],
      ),
    );
    if (ok != true) return;
    setState(() => _deactivating = true);
    try {
      await _api.deactivateOffer(widget.offer.id);
      if (!mounted) return;
      setState(() => _active = false);
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Oferta desactivada.'), backgroundColor: Colors.orange));
    } on ApiException catch (e) {
      _err(e.message);
    } finally {
      if (mounted) setState(() => _deactivating = false);
    }
  }

  void _err(String msg) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.offer.jobTypeName ?? 'Aplicantes'),
        actions: [
          if (_active)
            IconButton(
              tooltip: 'Desactivar oferta',
              icon: _deactivating
                  ? const SizedBox(
                      width: 20, height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                  : const Icon(Icons.block),
              onPressed: _deactivating ? null : _deactivate,
            ),
        ],
      ),
      body: Column(
        children: [
          if (!_active) _InactiveBanner(),
          Expanded(child: _buildList()),
        ],
      ),
    );
  }

  Widget _buildList() {
    return FutureBuilder<List<Application>>(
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
                      : 'Error al cargar aplicantes.'),
                  const SizedBox(height: 12),
                  OutlinedButton(onPressed: _reload, child: const Text('Reintentar')),
                ],
              ),
            );
          }
          final apps = snap.data ?? [];
          if (apps.isEmpty) {
            return const Center(
                child: Text('Nadie ha aplicado todavía.',
                    style: TextStyle(color: Colors.grey)));
          }
          return RefreshIndicator(
            onRefresh: () async => _reload(),
            child: ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: apps.length,
              itemBuilder: (context, i) => _ApplicantCard(
                app: apps[i],
                onRate: (r) => _update(apps[i], rating: r),
                onDiscard: () => _update(apps[i], status: 'discarded'),
                onFinalist: () => _update(apps[i], status: 'finalist'),
                onWinner: () => _chooseWinner(apps[i]),
              ),
            ),
          );
        },
    );
  }
}

class _InactiveBanner extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      color: Colors.orange.shade100,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          const Icon(Icons.block, color: Colors.orange, size: 20),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text('Oferta desactivada',
                    style: TextStyle(
                        fontWeight: FontWeight.bold, color: Color(0xFFB25E00))),
                SizedBox(height: 2),
                Text('Ya no aparece en el listado ni admite nuevas aplicaciones.',
                    style: TextStyle(fontSize: 12, color: Color(0xFFB25E00))),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _ApplicantCard extends StatelessWidget {
  final Application app;
  final ValueChanged<int> onRate;
  final VoidCallback onDiscard;
  final VoidCallback onFinalist;
  final VoidCallback onWinner;

  const _ApplicantCard({
    required this.app,
    required this.onRate,
    required this.onDiscard,
    required this.onFinalist,
    required this.onWinner,
  });

  Color get _statusColor {
    if (app.isWinner) return Colors.green;
    if (app.isFinalist) return AppTheme.accent;
    if (app.isDiscarded) return Colors.grey;
    return Colors.orange;
  }

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                CircleAvatar(
                  backgroundColor: AppTheme.primary.withValues(alpha: 0.15),
                  child: const Icon(Icons.person, color: AppTheme.primary),
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(app.applicantName ?? 'Aplicante',
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: _statusColor.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(app.statusLabel,
                      style: TextStyle(color: _statusColor, fontWeight: FontWeight.w600, fontSize: 12)),
                ),
              ],
            ),
            if (app.comment != null && app.comment!.isNotEmpty) ...[
              const SizedBox(height: 10),
              Text(app.comment!, style: const TextStyle(height: 1.4)),
            ],
            if (app.answers.isNotEmpty) ...[
              const SizedBox(height: 8),
              ...app.answers.map((ans) => Padding(
                    padding: const EdgeInsets.symmetric(vertical: 1),
                    child: Text('• ${ans['value']}',
                        style: const TextStyle(color: Colors.black54, fontSize: 13)),
                  )),
            ],
            const SizedBox(height: 10),
            // Calificación por estrellas.
            Row(
              children: [
                const Text('Calificar: '),
                ...List.generate(5, (i) {
                  final filled = (app.rating ?? 0) > i;
                  return IconButton(
                    padding: EdgeInsets.zero,
                    constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                    icon: Icon(filled ? Icons.star : Icons.star_border,
                        color: Colors.amber, size: 24),
                    onPressed: () => onRate(i + 1),
                  );
                }),
              ],
            ),
            const Divider(),
            Wrap(
              spacing: 8,
              children: [
                if (!app.isDiscarded && !app.isWinner)
                  TextButton.icon(
                    onPressed: onDiscard,
                    icon: const Icon(Icons.close, size: 18, color: Colors.red),
                    label: const Text('Descartar', style: TextStyle(color: Colors.red)),
                  ),
                if (!app.isFinalist && !app.isWinner)
                  TextButton.icon(
                    onPressed: onFinalist,
                    icon: const Icon(Icons.star_half, size: 18),
                    label: const Text('Finalista'),
                  ),
                if (!app.isWinner)
                  FilledButton.icon(
                    onPressed: onWinner,
                    icon: const Icon(Icons.emoji_events, size: 18),
                    label: const Text('Ganador'),
                  ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

/// Diálogo para elegir ganador y opcionalmente fijar términos del contrato.
class _WinnerDialog extends StatefulWidget {
  final String applicantName;
  const _WinnerDialog({required this.applicantName});

  @override
  State<_WinnerDialog> createState() => _WinnerDialogState();
}

class _WinnerDialogState extends State<_WinnerDialog> {
  final _salary = TextEditingController();
  final _duration = TextEditingController();
  DateTime? _startDate;

  @override
  void dispose() {
    _salary.dispose();
    _duration.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Elegir ganador'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Elegirás a ${widget.applicantName} como ganador. Se creará un '
                'contrato. Puedes fijar los términos ahora (opcional).'),
            const SizedBox(height: 12),
            TextField(
              controller: _salary,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Salario (opcional)'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _duration,
              decoration: const InputDecoration(
                  labelText: 'Duración (opcional)', hintText: 'Ej. 3 meses'),
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: () async {
                final now = DateTime.now();
                final picked = await showDatePicker(
                  context: context,
                  initialDate: now,
                  firstDate: now,
                  lastDate: DateTime(now.year + 3),
                );
                if (picked != null) setState(() => _startDate = picked);
              },
              child: InputDecorator(
                decoration: const InputDecoration(labelText: 'Fecha de inicio (opcional)'),
                child: Text(_startDate == null ? 'Seleccionar' : Fmt.date(_startDate),
                    style: TextStyle(
                        color: _startDate == null ? Colors.grey : Colors.black87)),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        TextButton(
          onPressed: () => Navigator.pop(context, <String, dynamic>{}),
          child: const Text('Sin términos'),
        ),
        FilledButton(
          onPressed: () {
            final terms = <String, dynamic>{};
            final s = num.tryParse(_salary.text.trim());
            if (s != null) terms['salary'] = s;
            if (_duration.text.trim().isNotEmpty) terms['duration'] = _duration.text.trim();
            if (_startDate != null) terms['startDate'] = Fmt.apiDate(_startDate!);
            if (terms.isNotEmpty) terms['currency'] = 'DOP';
            Navigator.pop(context, terms);
          },
          child: const Text('Confirmar'),
        ),
      ],
    );
  }
}
