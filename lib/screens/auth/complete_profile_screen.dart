import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api_exception.dart';
import '../../core/formatters.dart';
import '../../state/auth_provider.dart';

/// Completar perfil en el primer inicio de sesión:
/// cédula, nombre, apellido, género y fecha de nacimiento.
class CompleteProfileScreen extends StatefulWidget {
  const CompleteProfileScreen({super.key});

  @override
  State<CompleteProfileScreen> createState() => _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends State<CompleteProfileScreen> {
  final _form = GlobalKey<FormState>();
  final _firstName = TextEditingController();
  final _lastName = TextEditingController();
  final _cedula = TextEditingController();
  String? _gender;
  DateTime? _birthDate;
  bool _loading = false;

  @override
  void initState() {
    super.initState();
    final u = context.read<AuthProvider>().user;
    _firstName.text = u?.firstName ?? '';
    _lastName.text = u?.lastName ?? '';
    _cedula.text = u?.cedula ?? '';
    _gender = u?.gender;
    _birthDate = u?.birthDate;
  }

  @override
  void dispose() {
    _firstName.dispose();
    _lastName.dispose();
    _cedula.dispose();
    super.dispose();
  }

  Future<void> _pickDate() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _birthDate ?? DateTime(now.year - 20),
      firstDate: DateTime(1940),
      lastDate: now,
      helpText: 'Fecha de nacimiento',
    );
    if (picked != null) setState(() => _birthDate = picked);
  }

  Future<void> _submit() async {
    if (!_form.currentState!.validate()) return;
    if (_gender == null) {
      _showError('Selecciona el género.');
      return;
    }
    if (_birthDate == null) {
      _showError('Selecciona la fecha de nacimiento.');
      return;
    }
    setState(() => _loading = true);
    final auth = context.read<AuthProvider>();
    try {
      final updated = await auth.api.updateProfile(
        firstName: _firstName.text.trim(),
        lastName: _lastName.text.trim(),
        cedula: _cedula.text.replaceAll(RegExp(r'[^0-9]'), ''),
        gender: _gender!,
        birthDate: Fmt.apiDate(_birthDate!),
      );
      auth.setUser(updated);
      await auth.refreshUser();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Perfil completado'), backgroundColor: Colors.green));
      Navigator.of(context).popUntil((route) => route.isFirst);
    } on ApiException catch (e) {
      _showError(e.statusCode == 422
          ? 'Datos inválidos (revisa cédula, fecha o género).'
          : e.message);
    } catch (_) {
      _showError('No se pudo guardar el perfil.');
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
      appBar: AppBar(title: const Text('Completar perfil'), automaticallyImplyLeading: false),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24),
          child: Form(
            key: _form,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Antes de continuar, completa tus datos. Son obligatorios para usar la app.',
                  style: TextStyle(color: Colors.black54),
                ),
                const SizedBox(height: 20),
                TextFormField(
                  controller: _firstName,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                      labelText: 'Nombre', prefixIcon: Icon(Icons.person_outline)),
                  validator: (v) =>
                      (v == null || v.trim().length < 2) ? 'Requerido' : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _lastName,
                  textCapitalization: TextCapitalization.words,
                  decoration: const InputDecoration(
                      labelText: 'Apellido', prefixIcon: Icon(Icons.person_outline)),
                  validator: (v) =>
                      (v == null || v.trim().length < 2) ? 'Requerido' : null,
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: _cedula,
                  keyboardType: TextInputType.number,
                  decoration: const InputDecoration(
                      labelText: 'Cédula',
                      hintText: '11 dígitos',
                      prefixIcon: Icon(Icons.credit_card)),
                  validator: (v) {
                    final digits = (v ?? '').replaceAll(RegExp(r'[^0-9]'), '');
                    return digits.length != 11 ? 'La cédula debe tener 11 dígitos' : null;
                  },
                ),
                const SizedBox(height: 14),
                DropdownButtonFormField<String>(
                  initialValue: _gender,
                  decoration: const InputDecoration(
                      labelText: 'Género', prefixIcon: Icon(Icons.wc)),
                  items: const [
                    DropdownMenuItem(value: 'masculino', child: Text('Masculino')),
                    DropdownMenuItem(value: 'femenino', child: Text('Femenino')),
                    DropdownMenuItem(value: 'otro', child: Text('Otro')),
                  ],
                  onChanged: (v) => setState(() => _gender = v),
                ),
                const SizedBox(height: 14),
                InkWell(
                  onTap: _pickDate,
                  borderRadius: BorderRadius.circular(12),
                  child: InputDecorator(
                    decoration: const InputDecoration(
                        labelText: 'Fecha de nacimiento',
                        prefixIcon: Icon(Icons.cake_outlined)),
                    child: Text(
                      _birthDate == null ? 'Seleccionar fecha' : Fmt.date(_birthDate),
                      style: TextStyle(
                          color: _birthDate == null ? Colors.grey : Colors.black87),
                    ),
                  ),
                ),
                const SizedBox(height: 28),
                FilledButton(
                  onPressed: _loading ? null : _submit,
                  child: _loading
                      ? const SizedBox(
                          height: 22,
                          width: 22,
                          child: CircularProgressIndicator(
                              strokeWidth: 2, color: Colors.white))
                      : const Text('Guardar y continuar'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
