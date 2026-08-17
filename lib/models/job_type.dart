/// Campo personalizado que un tipo de trabajo puede exigir (ej. categoría de
/// licencia para un chofer). Se renderiza dinámicamente en el formulario.
class CustomField {
  final String key;
  final String label;
  final String type; // text | number | date | select | check
  final bool required;
  final List<String> options;

  CustomField({
    required this.key,
    required this.label,
    required this.type,
    this.required = false,
    this.options = const [],
  });

  factory CustomField.fromJson(Map<String, dynamic> j) => CustomField(
        key: (j['key'] ?? '').toString(),
        label: (j['label'] ?? j['key'] ?? '').toString(),
        type: (j['type'] ?? 'text').toString(),
        required: j['required'] == true,
        options: (j['options'] as List?)?.map((e) => e.toString()).toList() ?? const [],
      );
}

/// Tipo de trabajo / profesión del catálogo (viene del API).
class JobType {
  final String key;
  final String name;
  final String? icon;
  final List<CustomField> customFields;
  final Map<String, dynamic> raw;

  JobType({
    required this.key,
    required this.name,
    this.icon,
    this.customFields = const [],
    this.raw = const {},
  });

  factory JobType.fromJson(Map<String, dynamic> j) {
    final fields = (j['customFields'] ?? j['fields'] ?? j['campos']) as List?;
    return JobType(
      key: (j['key'] ?? j['slug'] ?? j['id'] ?? '').toString(),
      name: (j['name'] ?? j['nombre'] ?? j['label'] ?? j['key'] ?? '').toString(),
      icon: j['icon']?.toString(),
      customFields:
          fields?.map((e) => CustomField.fromJson(Map<String, dynamic>.from(e))).toList() ??
              const [],
      raw: j,
    );
  }
}
