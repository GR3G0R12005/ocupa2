import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/api_exception.dart';
import '../../core/image_upload.dart';
import '../../models/job_type.dart';
import '../../services/api_service.dart';

class AddExperienceScreen extends StatefulWidget {
  const AddExperienceScreen({super.key});

  @override
  State<AddExperienceScreen> createState() => _AddExperienceScreenState();
}

class _AddExperienceScreenState extends State<AddExperienceScreen> {
  late ApiService _api;
  final _form = GlobalKey<FormState>();
  final _title = TextEditingController();
  final _description = TextEditingController();
  List<JobType> _jobTypes = [];
  String? _jobTypeKey;
  String? _certificateUrl;
  bool _loading = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _api = context.read<ApiService>();
  }

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) async {
      try {
        final jt = await _api.jobTypes();
        if (mounted) setState(() => _jobTypes = jt);
      } catch (_) {}
    });
  }

  @override
  void dispose() {
    _title.dispose();
    _description.dispose();
    super.dispose();
  }

  Future<void> _pickCertificate() async {
    final url = await ImageUpload.pickAndUpload(context, _api);
    if (url != null && mounted) setState(() => _certificateUrl = url);
  }

  Future<void> _save() async {
    if (!_form.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      await _api.addExperience(
        title: _title.text.trim(),
        description: _description.text.trim(),
        jobTypeKey: _jobTypeKey,
        certificateImage: _certificateUrl,
      );
      if (!mounted) return;
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text(e.message), backgroundColor: Colors.red));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Agregar experiencia')),
      body: SafeArea(
        child: Form(
          key: _form,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _title,
                decoration: const InputDecoration(
                    labelText: 'Título *', hintText: 'Ej. Chofer en empresa X'),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Requerido' : null,
              ),
              const SizedBox(height: 14),
              TextFormField(
                controller: _description,
                maxLines: 4,
                decoration: const InputDecoration(
                    labelText: 'Descripción *', alignLabelWithHint: true),
                validator: (v) => (v == null || v.trim().isEmpty) ? 'Requerido' : null,
              ),
              const SizedBox(height: 14),
              DropdownButtonFormField<String>(
                initialValue: _jobTypeKey,
                isExpanded: true,
                decoration: const InputDecoration(labelText: 'Tipo de empleo (opcional)'),
                items: _jobTypes
                    .map((jt) => DropdownMenuItem(value: jt.key, child: Text(jt.name)))
                    .toList(),
                onChanged: (v) => setState(() => _jobTypeKey = v),
              ),
              const SizedBox(height: 16),
              const Text('Certificado (opcional)',
                  style: TextStyle(fontWeight: FontWeight.w600)),
              const SizedBox(height: 8),
              GestureDetector(
                onTap: _pickCertificate,
                child: Container(
                  height: 150,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade200,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  clipBehavior: Clip.antiAlias,
                  child: _certificateUrl == null
                      ? const Center(
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(Icons.add_a_photo_outlined, color: Colors.grey, size: 36),
                              SizedBox(height: 6),
                              Text('Adjuntar imagen', style: TextStyle(color: Colors.grey)),
                            ],
                          ),
                        )
                      : CachedNetworkImage(imageUrl: _certificateUrl!, fit: BoxFit.cover),
                ),
              ),
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _loading ? null : _save,
                child: _loading
                    ? const SizedBox(
                        height: 22,
                        width: 22,
                        child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white))
                    : const Text('Guardar experiencia'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
