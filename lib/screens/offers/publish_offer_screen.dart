import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:latlong2/latlong.dart';
import 'package:provider/provider.dart';

import '../../core/api_exception.dart';
import '../../core/formatters.dart';
import '../../core/image_upload.dart';
import '../../core/theme.dart';
import '../../models/job_type.dart';
import '../../services/api_service.dart';
import '../payments/payment_screen.dart';
import 'pick_location_screen.dart';

/// Una pregunta adicional que el publicante define para su oferta.
class _QuestionDraft {
  String label = '';
  String type = 'text'; // text | date | select | check
  bool required = false;
  List<String> options = [];
}

class PublishOfferScreen extends StatefulWidget {
  const PublishOfferScreen({super.key});

  @override
  State<PublishOfferScreen> createState() => _PublishOfferScreenState();
}

class _PublishOfferScreenState extends State<PublishOfferScreen> {
  late ApiService _api;
  final _form = GlobalKey<FormState>();

  final _description = TextEditingController();
  final _address = TextEditingController();
  final _amount = TextEditingController();

  List<JobType> _jobTypes = [];
  JobType? _jobType;
  String _contractType = 'temporal';
  String _currency = 'DOP';
  LatLng? _location;
  DateTime? _deadline;
  String? _photoUrl;
  final Map<String, dynamic> _customAnswers = {};
  final List<_QuestionDraft> _questions = [];
  bool _loading = false;
  bool _loadingTypes = true;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _api = context.read<ApiService>();
  }

  @override
  void initState() {
    super.initState();
    // Cargar tipos después del primer frame (para tener el context/provider).
    WidgetsBinding.instance.addPostFrameCallback((_) => _loadTypes());
  }

  Future<void> _loadTypes() async {
    try {
      final jt = await _api.jobTypes();
      if (mounted) setState(() => _jobTypes = jt);
    } catch (_) {
    } finally {
      if (mounted) setState(() => _loadingTypes = false);
    }
  }

  @override
  void dispose() {
    _description.dispose();
    _address.dispose();
    _amount.dispose();
    super.dispose();
  }

  Future<void> _pickPhoto() async {
    final url = await ImageUpload.pickAndUpload(context, _api);
    if (url != null && mounted) setState(() => _photoUrl = url);
  }

  Future<void> _pickDeadline() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: now.add(const Duration(days: 7)),
      firstDate: now,
      lastDate: DateTime(now.year + 2),
      helpText: 'Fecha límite para aplicar',
    );
    if (picked != null) setState(() => _deadline = picked);
  }

  Future<void> _pickLocation() async {
    final loc = await Navigator.of(context).push<LatLng>(
        MaterialPageRoute(builder: (_) => PickLocationScreen(initial: _location)));
    if (loc != null) setState(() => _location = loc);
  }

  bool _validate() {
    if (!_form.currentState!.validate()) return false;
    if (_jobType == null) {
      _err('Selecciona el tipo de empleo.');
      return false;
    }
    if (_photoUrl == null) {
      _err('La foto del empleo es obligatoria.');
      return false;
    }
    if (_deadline == null) {
      _err('Selecciona la fecha límite.');
      return false;
    }
    // Campos personalizados requeridos.
    for (final f in _jobType!.customFields) {
      if (f.required) {
        final v = _customAnswers[f.key];
        final missing = v == null ||
            (v is String && v.trim().isEmpty) ||
            (f.type == 'check' && v != true);
        if (missing) {
          _err('Completa el campo "${f.label}".');
          return false;
        }
      }
    }
    // Preguntas: no permitir label vacío.
    for (final q in _questions) {
      if (q.label.trim().isEmpty) {
        _err('Hay una pregunta sin texto. Complétala o elimínala.');
        return false;
      }
    }
    return true;
  }

  Future<void> _publish() async {
    if (!_validate()) return;

    // 1) Cobro de 1 USD → paymentId.
    final paymentId = await Navigator.of(context)
        .push<String>(MaterialPageRoute(builder: (_) => const PaymentScreen()));
    if (paymentId == null) return; // canceló el pago

    // 2) Crear la oferta con el pago aprobado.
    setState(() => _loading = true);
    try {
      final body = <String, dynamic>{
        'jobTypeKey': _jobType!.key,
        'contractType': _contractType,
        'description': _description.text.trim(),
        'address': _address.text.trim(),
        'photo': _photoUrl,
        'paymentId': paymentId,
        'deadline': Fmt.apiDate(_deadline!),
        if (_location != null)
          'location': {'lat': _location!.latitude, 'lng': _location!.longitude},
        'payment': {
          'amount': num.tryParse(_amount.text.trim()) ?? 0,
          'currency': _currency,
        },
        if (_customAnswers.isNotEmpty) 'customAnswers': _customAnswers,
        if (_questions.isNotEmpty)
          'questions': _questions
              .map((q) => {
                    'label': q.label.trim(),
                    'type': q.type,
                    'required': q.required,
                    if (q.type == 'select') 'options': q.options,
                  })
              .toList(),
      };
      await _api.createOffer(body);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('¡Oferta publicada!'), backgroundColor: Colors.green));
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      _err(e.message);
    } catch (_) {
      _err('No se pudo publicar la oferta.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _err(String msg) => ScaffoldMessenger.of(context)
      .showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Publicar oferta')),
      body: _loadingTypes
          ? const Center(child: CircularProgressIndicator())
          : SafeArea(
              child: Form(
                key: _form,
                child: ListView(
                  padding: const EdgeInsets.all(16),
                  children: [
                    _photoPicker(),
                    const SizedBox(height: 16),
                    DropdownButtonFormField<JobType>(
                      initialValue: _jobType,
                      isExpanded: true,
                      decoration: const InputDecoration(
                          labelText: 'Tipo de empleo *',
                          prefixIcon: Icon(Icons.work_outline)),
                      items: _jobTypes
                          .map((jt) =>
                              DropdownMenuItem(value: jt, child: Text(jt.name)))
                          .toList(),
                      onChanged: (v) => setState(() {
                        _jobType = v;
                        _customAnswers.clear();
                      }),
                    ),
                    // Campos personalizados del tipo de empleo (dinámicos).
                    if (_jobType != null && _jobType!.customFields.isNotEmpty) ...[
                      const SizedBox(height: 8),
                      ..._jobType!.customFields.map(_buildCustomField),
                    ],
                    const SizedBox(height: 14),
                    DropdownButtonFormField<String>(
                      initialValue: _contractType,
                      decoration: const InputDecoration(
                          labelText: 'Tipo de contrato *',
                          prefixIcon: Icon(Icons.description_outlined)),
                      items: const [
                        DropdownMenuItem(value: 'temporal', child: Text('Temporal')),
                        DropdownMenuItem(value: 'fijo', child: Text('Fijo')),
                        DropdownMenuItem(value: 'horas', child: Text('Por horas')),
                      ],
                      onChanged: (v) => setState(() => _contractType = v ?? 'temporal'),
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          flex: 2,
                          child: TextFormField(
                            controller: _amount,
                            keyboardType: TextInputType.number,
                            decoration: const InputDecoration(
                                labelText: 'Pago *',
                                prefixIcon: Icon(Icons.payments_outlined)),
                            validator: (v) =>
                                (num.tryParse(v ?? '') == null) ? 'Monto inválido' : null,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: DropdownButtonFormField<String>(
                            initialValue: _currency,
                            decoration: const InputDecoration(labelText: 'Moneda'),
                            items: const [
                              DropdownMenuItem(value: 'DOP', child: Text('DOP')),
                              DropdownMenuItem(value: 'USD', child: Text('USD')),
                            ],
                            onChanged: (v) => setState(() => _currency = v ?? 'DOP'),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _description,
                      maxLines: 4,
                      decoration: const InputDecoration(
                          labelText: 'Descripción del trabajo *',
                          alignLabelWithHint: true),
                      validator: (v) =>
                          (v == null || v.trim().length < 10) ? 'Describe el trabajo' : null,
                    ),
                    const SizedBox(height: 14),
                    TextFormField(
                      controller: _address,
                      decoration: const InputDecoration(
                          labelText: 'Dirección *',
                          prefixIcon: Icon(Icons.home_outlined)),
                      validator: (v) =>
                          (v == null || v.trim().isEmpty) ? 'Requerido' : null,
                    ),
                    const SizedBox(height: 14),
                    _tile(
                      icon: Icons.place_outlined,
                      label: _location == null
                          ? 'Marcar ubicación en el mapa'
                          : 'Lat: ${_location!.latitude.toStringAsFixed(4)}, '
                              'Lng: ${_location!.longitude.toStringAsFixed(4)}',
                      onTap: _pickLocation,
                    ),
                    const SizedBox(height: 10),
                    _tile(
                      icon: Icons.event,
                      label: _deadline == null
                          ? 'Fecha límite para aplicar *'
                          : 'Cierra: ${Fmt.date(_deadline)}',
                      onTap: _pickDeadline,
                    ),
                    const SizedBox(height: 20),
                    _questionsBuilder(),
                    const SizedBox(height: 24),
                    FilledButton.icon(
                      onPressed: _loading ? null : _publish,
                      icon: _loading
                          ? const SizedBox(
                              height: 20,
                              width: 20,
                              child: CircularProgressIndicator(
                                  strokeWidth: 2, color: Colors.white))
                          : const Icon(Icons.payment),
                      label: const Text('Pagar US\$ 1.00 y publicar'),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Para publicar debes pagar US\$ 1.00 con tarjeta. Sin el pago '
                      'confirmado, la oferta no se publica.',
                      style: TextStyle(fontSize: 12, color: Colors.grey),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _photoPicker() {
    return GestureDetector(
      onTap: _pickPhoto,
      child: Container(
        height: 180,
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.grey.shade400, style: BorderStyle.solid),
        ),
        clipBehavior: Clip.antiAlias,
        child: _photoUrl == null
            ? const Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_a_photo_outlined, size: 42, color: Colors.grey),
                  SizedBox(height: 8),
                  Text('Foto del empleo (obligatoria)',
                      style: TextStyle(color: Colors.grey)),
                ],
              )
            : Stack(
                fit: StackFit.expand,
                children: [
                  CachedNetworkImage(imageUrl: _photoUrl!, fit: BoxFit.cover),
                  Positioned(
                    right: 8,
                    top: 8,
                    child: CircleAvatar(
                      backgroundColor: Colors.black54,
                      child: IconButton(
                        icon: const Icon(Icons.edit, color: Colors.white, size: 18),
                        onPressed: _pickPhoto,
                      ),
                    ),
                  ),
                ],
              ),
      ),
    );
  }

  Widget _tile({required IconData icon, required String label, required VoidCallback onTap}) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(12),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: const Color(0xFFDDE1EA)),
        ),
        child: Row(
          children: [
            Icon(icon, color: AppTheme.primary),
            const SizedBox(width: 12),
            Expanded(child: Text(label)),
            const Icon(Icons.chevron_right, color: Colors.grey),
          ],
        ),
      ),
    );
  }

  Widget _buildCustomField(CustomField f) {
    final label = '${f.label}${f.required ? ' *' : ''}';
    switch (f.type) {
      case 'check':
        return CheckboxListTile(
          contentPadding: EdgeInsets.zero,
          title: Text(label),
          value: _customAnswers[f.key] == true,
          onChanged: (v) => setState(() => _customAnswers[f.key] = v ?? false),
        );
      case 'select':
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: DropdownButtonFormField<String>(
            initialValue: _customAnswers[f.key] as String?,
            decoration: InputDecoration(labelText: label),
            items:
                f.options.map((o) => DropdownMenuItem(value: o, child: Text(o))).toList(),
            onChanged: (v) => setState(() => _customAnswers[f.key] = v),
          ),
        );
      case 'date':
        final val = _customAnswers[f.key] as String?;
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: InkWell(
            onTap: () async {
              final now = DateTime.now();
              final picked = await showDatePicker(
                context: context,
                initialDate: now,
                firstDate: DateTime(1950),
                lastDate: DateTime(now.year + 10),
              );
              if (picked != null) {
                setState(() => _customAnswers[f.key] = Fmt.apiDate(picked));
              }
            },
            child: InputDecorator(
              decoration: InputDecoration(labelText: label),
              child: Text(val ?? 'Seleccionar fecha',
                  style: TextStyle(color: val == null ? Colors.grey : Colors.black87)),
            ),
          ),
        );
      case 'number':
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: TextFormField(
            keyboardType: TextInputType.number,
            decoration: InputDecoration(labelText: label),
            onChanged: (v) => _customAnswers[f.key] = v,
          ),
        );
      default:
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: TextFormField(
            decoration: InputDecoration(labelText: label),
            onChanged: (v) => _customAnswers[f.key] = v,
          ),
        );
    }
  }

  Widget _questionsBuilder() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Text('Preguntas adicionales (opcional)',
                style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.add_circle, color: AppTheme.primary),
              onPressed: () => setState(() => _questions.add(_QuestionDraft())),
            ),
          ],
        ),
        ...List.generate(_questions.length, (i) => _questionEditor(i)),
      ],
    );
  }

  Widget _questionEditor(int i) {
    final q = _questions[i];
    return Card(
      margin: const EdgeInsets.only(bottom: 10),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Column(
          children: [
            TextFormField(
              initialValue: q.label,
              decoration: InputDecoration(
                labelText: 'Pregunta ${i + 1}',
                suffixIcon: IconButton(
                  icon: const Icon(Icons.delete_outline, color: Colors.red),
                  onPressed: () => setState(() => _questions.removeAt(i)),
                ),
              ),
              onChanged: (v) => q.label = v,
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                Expanded(
                  child: DropdownButtonFormField<String>(
                    initialValue: q.type,
                    decoration: const InputDecoration(labelText: 'Tipo', isDense: true),
                    items: const [
                      DropdownMenuItem(value: 'text', child: Text('Texto')),
                      DropdownMenuItem(value: 'date', child: Text('Fecha')),
                      DropdownMenuItem(value: 'select', child: Text('Selección')),
                      DropdownMenuItem(value: 'check', child: Text('Casilla')),
                    ],
                    onChanged: (v) => setState(() => q.type = v ?? 'text'),
                  ),
                ),
                const SizedBox(width: 8),
                Column(
                  children: [
                    const Text('Obligatoria', style: TextStyle(fontSize: 12)),
                    Switch(
                      value: q.required,
                      onChanged: (v) => setState(() => q.required = v),
                    ),
                  ],
                ),
              ],
            ),
            if (q.type == 'select')
              TextFormField(
                initialValue: q.options.join(', '),
                decoration: const InputDecoration(
                    labelText: 'Opciones (separadas por coma)', isDense: true),
                onChanged: (v) => q.options =
                    v.split(',').map((e) => e.trim()).where((e) => e.isNotEmpty).toList(),
              ),
          ],
        ),
      ),
    );
  }
}
