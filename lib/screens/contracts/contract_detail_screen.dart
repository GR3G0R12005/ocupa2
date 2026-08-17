import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api_exception.dart';
import '../../core/formatters.dart';
import '../../core/image_upload.dart';
import '../../models/contract.dart';
import '../../services/api_service.dart';

class ContractDetailScreen extends StatefulWidget {
  final String contractId;
  const ContractDetailScreen({super.key, required this.contractId});

  @override
  State<ContractDetailScreen> createState() => _ContractDetailScreenState();
}

class _ContractDetailScreenState extends State<ContractDetailScreen> {
  late ApiService _api;
  late Future<Contract> _future;
  bool _busy = false;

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

  void _reload() => setState(() => _future = _api.contract(widget.contractId));

  Future<void> _run(Future<void> Function() action, String okMsg) async {
    setState(() => _busy = true);
    try {
      await action();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(okMsg), backgroundColor: Colors.green));
      _reload();
    } on ApiException catch (e) {
      _err(e.message);
    } catch (_) {
      _err('No se pudo completar la acción.');
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _err(String msg) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));

  Future<void> _setTerms(Contract c) async {
    final terms = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (_) => _TermsDialog(contract: c),
    );
    if (terms == null) return;
    await _run(
      () => _api.setContractTerms(
        c.id,
        salary: terms['salary'] as num,
        currency: terms['currency'] as String? ?? 'DOP',
        startDate: terms['startDate'] as String,
        duration: terms['duration'] as String,
      ),
      'Términos actualizados.',
    );
  }

  Future<void> _addComment(Contract c) async {
    final text = await _promptText('Comentar', 'Escribe tu comentario');
    if (text == null || text.trim().isEmpty) return;
    await _run(() => _api.addContractComment(c.id, text.trim()), 'Comentario agregado.');
  }

  Future<void> _addPhoto(Contract c) async {
    final url = await ImageUpload.pickAndUpload(context, _api);
    if (url == null) return;
    if (!mounted) return;
    final desc = await _promptText('Descripción de la foto', 'Ej. Trabajo terminado');
    if (desc == null) return;
    await _run(() => _api.addContractPhoto(c.id, url, desc.trim()), 'Foto agregada.');
  }

  Future<void> _cancel(Contract c) async {
    final reason = await _promptText('Cancelar contrato', 'Justificación');
    if (reason == null || reason.trim().isEmpty) return;
    await _run(() => _api.cancelContract(c.id, reason.trim()), 'Contrato cancelado.');
  }

  Future<String?> _promptText(String title, String hint) {
    final ctrl = TextEditingController();
    return showDialog<String>(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(title),
        content: TextField(
          controller: ctrl,
          maxLines: 3,
          decoration: InputDecoration(hintText: hint),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          FilledButton(
              onPressed: () => Navigator.pop(context, ctrl.text),
              child: const Text('Aceptar')),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Contrato')),
      body: FutureBuilder<Contract>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          if (snap.hasError || !snap.hasData) {
            return Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text('No se pudo cargar el contrato.'),
                  const SizedBox(height: 8),
                  OutlinedButton(onPressed: _reload, child: const Text('Reintentar')),
                ],
              ),
            );
          }
          final c = snap.data!;
          return ListView(
            padding: const EdgeInsets.all(16),
            children: [
              _header(c),
              const SizedBox(height: 16),
              _actions(c),
              if (c.status == 'cancelled' && c.cancelJustification != null) ...[
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: Colors.red.withValues(alpha: 0.08),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text('Cancelado: ${c.cancelJustification}',
                      style: const TextStyle(color: Colors.red)),
                ),
              ],
              if (c.photos.isNotEmpty) ...[
                const SizedBox(height: 20),
                const Text('Fotos', style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ...c.photos.map((p) => Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: CachedNetworkImage(
                                imageUrl: p.url,
                                height: 180,
                                width: double.infinity,
                                fit: BoxFit.cover,
                                errorWidget: (_, __, ___) => const SizedBox.shrink()),
                          ),
                          if (p.description != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(p.description!,
                                  style: const TextStyle(color: Colors.black54)),
                            ),
                        ],
                      ),
                    )),
              ],
              const SizedBox(height: 20),
              const Text('Comentarios',
                  style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
              const SizedBox(height: 8),
              if (c.comments.isEmpty)
                const Text('Sin comentarios.', style: TextStyle(color: Colors.grey)),
              ...c.comments.map((cm) => Container(
                    margin: const EdgeInsets.only(bottom: 8),
                    padding: const EdgeInsets.all(10),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade100,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Text(cm.by?.nombre ?? 'Usuario',
                                style: const TextStyle(
                                    fontWeight: FontWeight.w600, fontSize: 13)),
                            const Spacer(),
                            Text(Fmt.date(cm.createdAt),
                                style: const TextStyle(fontSize: 11, color: Colors.grey)),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(cm.body),
                      ],
                    ),
                  )),
            ],
          );
        },
      ),
    );
  }

  Widget _header(Contract c) {
    Color color;
    switch (c.status) {
      case 'active':
        color = Colors.green;
        break;
      case 'rejected':
      case 'cancelled':
        color = Colors.red;
        break;
      default:
        color = Colors.orange;
    }
    final other = c.isContratante ? c.contratado : c.contratante;
    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(c.jobTypeName ?? 'Contrato',
                      style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                  decoration: BoxDecoration(
                    color: color.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(c.statusLabel,
                      style: TextStyle(color: color, fontWeight: FontWeight.w600)),
                ),
              ],
            ),
            const Divider(height: 24),
            _row('Mi rol', c.myRole ?? '—'),
            _row('Contraparte', other?.nombre ?? '—'),
            _row('Salario',
                c.salary == null ? 'Por definir' : Fmt.money(c.salary, currency: c.currency ?? 'DOP')),
            _row('Inicio', c.startDate == null ? '—' : Fmt.date(c.startDate)),
            _row('Duración', c.duration ?? '—'),
          ],
        ),
      ),
    );
  }

  Widget _row(String label, String value) => Padding(
        padding: const EdgeInsets.symmetric(vertical: 3),
        child: Row(
          children: [
            SizedBox(width: 110, child: Text(label, style: const TextStyle(color: Colors.grey))),
            Expanded(child: Text(value, style: const TextStyle(fontWeight: FontWeight.w500))),
          ],
        ),
      );

  Widget _actions(Contract c) {
    if (_busy) {
      return const Center(child: Padding(
          padding: EdgeInsets.all(8), child: CircularProgressIndicator()));
    }
    final buttons = <Widget>[];

    if (c.status == 'pending') {
      if (c.isContratante) {
        buttons.add(FilledButton.icon(
          onPressed: () => _setTerms(c),
          icon: const Icon(Icons.edit_document),
          label: const Text('Fijar términos'),
        ));
      } else {
        // contratado: aceptar / rechazar
        buttons.add(FilledButton.icon(
          onPressed: () => _run(() => _api.acceptContract(c.id), 'Contrato aceptado.'),
          icon: const Icon(Icons.check),
          label: const Text('Aceptar'),
        ));
        buttons.add(OutlinedButton.icon(
          onPressed: () => _run(() => _api.rejectContract(c.id), 'Contrato rechazado.'),
          icon: const Icon(Icons.close, color: Colors.red),
          label: const Text('Rechazar', style: TextStyle(color: Colors.red)),
        ));
      }
    } else if (c.status == 'active') {
      buttons.add(FilledButton.icon(
        onPressed: () => _addComment(c),
        icon: const Icon(Icons.comment),
        label: const Text('Comentar'),
      ));
      buttons.add(OutlinedButton.icon(
        onPressed: () => _addPhoto(c),
        icon: const Icon(Icons.add_a_photo),
        label: const Text('Foto'),
      ));
      buttons.add(OutlinedButton.icon(
        onPressed: () => _cancel(c),
        icon: const Icon(Icons.cancel, color: Colors.red),
        label: const Text('Cancelar', style: TextStyle(color: Colors.red)),
      ));
    }

    if (buttons.isEmpty) return const SizedBox.shrink();
    return Wrap(spacing: 8, runSpacing: 8, children: buttons);
  }
}

/// Diálogo para fijar términos (contratante).
class _TermsDialog extends StatefulWidget {
  final Contract contract;
  const _TermsDialog({required this.contract});

  @override
  State<_TermsDialog> createState() => _TermsDialogState();
}

class _TermsDialogState extends State<_TermsDialog> {
  final _salary = TextEditingController();
  final _duration = TextEditingController();
  DateTime? _startDate;

  @override
  void initState() {
    super.initState();
    if (widget.contract.salary != null) _salary.text = '${widget.contract.salary}';
    if (widget.contract.duration != null) _duration.text = widget.contract.duration!;
    _startDate = widget.contract.startDate;
  }

  @override
  void dispose() {
    _salary.dispose();
    _duration.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Fijar términos'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _salary,
              keyboardType: TextInputType.number,
              decoration: const InputDecoration(labelText: 'Salario *'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _duration,
              decoration: const InputDecoration(labelText: 'Duración *', hintText: '3 meses'),
            ),
            const SizedBox(height: 8),
            InkWell(
              onTap: () async {
                final now = DateTime.now();
                final picked = await showDatePicker(
                  context: context,
                  initialDate: _startDate ?? now,
                  firstDate: DateTime(now.year - 1),
                  lastDate: DateTime(now.year + 3),
                );
                if (picked != null) setState(() => _startDate = picked);
              },
              child: InputDecorator(
                decoration: const InputDecoration(labelText: 'Fecha de inicio *'),
                child: Text(_startDate == null ? 'Seleccionar' : Fmt.date(_startDate),
                    style: TextStyle(color: _startDate == null ? Colors.grey : Colors.black87)),
              ),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
        FilledButton(
          onPressed: () {
            final salary = num.tryParse(_salary.text.trim());
            if (salary == null || _duration.text.trim().isEmpty || _startDate == null) {
              ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Completa salario, duración y fecha.')));
              return;
            }
            Navigator.pop(context, {
              'salary': salary,
              'currency': 'DOP',
              'duration': _duration.text.trim(),
              'startDate': Fmt.apiDate(_startDate!),
            });
          },
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
