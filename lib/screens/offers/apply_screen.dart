import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api_exception.dart';
import '../../core/formatters.dart';
import '../../models/offer.dart';
import '../../services/api_service.dart';

/// Formulario de aplicación: comentario + preguntas adicionales dinámicas.
class ApplyScreen extends StatefulWidget {
  final Offer offer;
  const ApplyScreen({super.key, required this.offer});

  @override
  State<ApplyScreen> createState() => _ApplyScreenState();
}

class _ApplyScreenState extends State<ApplyScreen> {
  final _form = GlobalKey<FormState>();
  final _comment = TextEditingController();
  final Map<String, dynamic> _answers = {};
  bool _loading = false;

  @override
  void dispose() {
    _comment.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    // Validar preguntas requeridas.
    for (final q in widget.offer.questions) {
      if (q.required) {
        final v = _answers[q.id];
        final missing = v == null ||
            (v is String && v.trim().isEmpty) ||
            (q.type == 'check' && v != true);
        if (missing) {
          _showError('Responde: "${q.label}"');
          return;
        }
      }
    }

    final answers = widget.offer.questions
        .where((q) => _answers.containsKey(q.id) && _answers[q.id] != null)
        .map((q) => {'questionId': q.id, 'value': _answers[q.id]})
        .toList();

    setState(() => _loading = true);
    try {
      await context.read<ApiService>().apply(
            widget.offer.id,
            comment: _comment.text.trim(),
            answers: answers,
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('¡Aplicación enviada!'), backgroundColor: Colors.green));
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      _showError(e.statusCode == 409 ? 'Ya habías aplicado a esta oferta.' : e.message);
    } catch (_) {
      _showError('No se pudo enviar la aplicación.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  void _showError(String msg) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(msg), backgroundColor: Colors.red));
  }

  @override
  Widget build(BuildContext context) {
    final questions = widget.offer.questions;
    return Scaffold(
      appBar: AppBar(title: const Text('Aplicar')),
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Text(widget.offer.jobTypeName ?? 'Oferta',
                  style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
              const SizedBox(height: 16),
              const Text('¿Por qué te consideras apto?',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 6),
              TextFormField(
                controller: _comment,
                maxLines: 4,
                decoration: const InputDecoration(
                    hintText: 'Escribe un comentario para quien publica...'),
                validator: (v) =>
                    (v == null || v.trim().length < 5) ? 'Escribe un comentario' : null,
              ),
              if (questions.isNotEmpty) ...[
                const SizedBox(height: 24),
                const Text('Preguntas adicionales',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
                const SizedBox(height: 8),
                ...questions.map(_buildQuestion),
              ],
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _loading ? null : _submit,
                child: _loading
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Enviar aplicación'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildQuestion(OfferQuestion q) {
    final label = '${q.label}${q.required ? ' *' : ''}';
    switch (q.type) {
      case 'check':
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 4),
          child: CheckboxListTile(
            contentPadding: EdgeInsets.zero,
            title: Text(label),
            value: _answers[q.id] == true,
            onChanged: (v) => setState(() => _answers[q.id] = v ?? false),
          ),
        );
      case 'select':
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: DropdownButtonFormField<String>(
            initialValue: _answers[q.id] as String?,
            decoration: InputDecoration(labelText: label),
            items: q.options
                .map((o) => DropdownMenuItem(value: o, child: Text(o)))
                .toList(),
            onChanged: (v) => setState(() => _answers[q.id] = v),
          ),
        );
      case 'date':
        final val = _answers[q.id] as String?;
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
                setState(() => _answers[q.id] = Fmt.apiDate(picked));
              }
            },
            child: InputDecorator(
              decoration: InputDecoration(labelText: label),
              child: Text(val ?? 'Seleccionar fecha',
                  style: TextStyle(color: val == null ? Colors.grey : Colors.black87)),
            ),
          ),
        );
      default: // text
        return Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: TextFormField(
            decoration: InputDecoration(labelText: label),
            onChanged: (v) => _answers[q.id] = v,
          ),
        );
    }
  }
}
