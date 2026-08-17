import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/api_exception.dart';
import '../../core/config.dart';
import '../../core/theme.dart';
import '../../services/api_service.dart';

/// Cobro con tarjeta (1 USD para publicar). Devuelve el paymentId con pop.
class PaymentScreen extends StatefulWidget {
  const PaymentScreen({super.key});

  @override
  State<PaymentScreen> createState() => _PaymentScreenState();
}

class _PaymentScreenState extends State<PaymentScreen> {
  final _form = GlobalKey<FormState>();
  final _card = TextEditingController();
  final _cvv = TextEditingController();
  final _expMonth = TextEditingController();
  final _expYear = TextEditingController();
  final _holder = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _card.dispose();
    _cvv.dispose();
    _expMonth.dispose();
    _expYear.dispose();
    _holder.dispose();
    super.dispose();
  }

  Future<void> _pay() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      final id = await context.read<ApiService>().pay(
            cardNumber: _card.text.replaceAll(' ', ''),
            cvv: _cvv.text.trim(),
            expMonth: int.parse(_expMonth.text.trim()),
            expYear: int.parse(_expYear.text.trim()),
            cardholder: _holder.text.trim().isEmpty ? null : _holder.text.trim(),
          );
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(const SnackBar(
          content: Text('Pago aprobado'), backgroundColor: Colors.green));
      Navigator.of(context).pop(id);
    } on ApiException catch (e) {
      _showError(e.statusCode == 402 ? 'Tarjeta rechazada.' : e.message);
    } catch (_) {
      _showError('No se pudo procesar el pago.');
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
    return Scaffold(
      appBar: AppBar(title: const Text('Pago para publicar')),
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                      colors: [AppTheme.primary, AppTheme.accent]),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Publicar una oferta',
                        style: TextStyle(color: Colors.white70)),
                    const SizedBox(height: 4),
                    Text('US\$ ${AppConfig.publishFeeUsd.toStringAsFixed(2)}',
                        style: const TextStyle(
                            color: Colors.white,
                            fontSize: 32,
                            fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: Colors.blue.withValues(alpha: 0.08),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Text('Tarjetas de prueba:',
                        style: TextStyle(fontWeight: FontWeight.w600)),
                    Text('Aprobada: ${AppConfig.testCardApproved}',
                        style: const TextStyle(fontSize: 13)),
                    Text('Rechazada: ${AppConfig.testCardDeclined}',
                        style: const TextStyle(fontSize: 13)),
                  ],
                ),
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _card,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(
                    labelText: 'Número de tarjeta',
                    prefixIcon: Icon(Icons.credit_card)),
                validator: (v) => (v == null || v.replaceAll(' ', '').length < 15)
                    ? 'Número inválido'
                    : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _holder,
                textCapitalization: TextCapitalization.characters,
                decoration: const InputDecoration(
                    labelText: 'Titular (opcional)',
                    prefixIcon: Icon(Icons.person_outline)),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _expMonth,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(labelText: 'Mes (MM)'),
                      validator: (v) {
                        final m = int.tryParse(v ?? '');
                        return (m == null || m < 1 || m > 12) ? 'MM' : null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _expYear,
                      keyboardType: TextInputType.number,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(labelText: 'Año (YYYY)'),
                      validator: (v) {
                        final y = int.tryParse(v ?? '');
                        return (y == null || y < 2024) ? 'YYYY' : null;
                      },
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: TextFormField(
                      controller: _cvv,
                      keyboardType: TextInputType.number,
                      obscureText: true,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: const InputDecoration(labelText: 'CVV'),
                      validator: (v) =>
                          (v == null || v.length < 3) ? 'CVV' : null,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 24),
              FilledButton.icon(
                onPressed: _loading ? null : _pay,
                icon: _loading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Icon(Icons.lock),
                label: Text(_loading ? 'Procesando...' : 'Pagar US\$ 1.00'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
