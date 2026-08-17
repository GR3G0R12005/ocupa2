import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../core/theme.dart';

class TeamMember {
  final String name;
  final String matricula;
  final String phone; // formato internacional para llamar, ej. +18091234567
  final String telegram; // usuario sin @, ej. juanperez
  final String photo; // asset
  const TeamMember({
    required this.name,
    required this.matricula,
    required this.phone,
    required this.telegram,
    required this.photo,
  });
}

/// Acerca de: equipo de desarrollo.
/// TODO(equipo): reemplaza los nombres, matrículas, teléfonos y usuarios de
/// Telegram por los datos reales de cada integrante.
const _team = <TeamMember>[
  TeamMember(
    name: 'Integrante 1', // TODO: nombre completo
    matricula: '2024-1413',
    phone: '+18090000001', // TODO: teléfono real
    telegram: 'usuario1', // TODO: usuario de Telegram
    photo: 'assets/team/member1.png',
  ),
  TeamMember(
    name: 'Integrante 2', // TODO: nombre completo
    matricula: '2024-1171',
    phone: '+18090000002', // TODO: teléfono real
    telegram: 'usuario2', // TODO: usuario de Telegram
    photo: 'assets/team/member2.png',
  ),
  TeamMember(
    name: 'Integrante 3', // TODO: nombre completo
    matricula: '2024-1547',
    phone: '+18090000003', // TODO: teléfono real
    telegram: 'usuario3', // TODO: usuario de Telegram
    photo: 'assets/team/member3.png',
  ),
];

class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  Future<void> _launch(BuildContext context, Uri uri) async {
    if (!await launchUrl(uri, mode: LaunchMode.externalApplication)) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('No se pudo abrir ${uri.toString()}')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(16),
      children: [
        const Text('Equipo de desarrollo',
            style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold)),
        const SizedBox(height: 4),
        const Text('Proyecto Final · Desarrollo de Apps · ITLA · Periodo 2-2026',
            style: TextStyle(color: Colors.grey)),
        const SizedBox(height: 16),
        ..._team.map((m) => _MemberCard(member: m, onLaunch: _launch)),
        const SizedBox(height: 8),
        Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: const [
                Text('Ocupa2', style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18)),
                SizedBox(height: 6),
                Text('Plataforma de trabajos temporales. Cliente Android que consume '
                    'el API REST oficial de la plataforma.'),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

class _MemberCard extends StatelessWidget {
  final TeamMember member;
  final Future<void> Function(BuildContext, Uri) onLaunch;
  const _MemberCard({required this.member, required this.onLaunch});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 12),
      child: Padding(
        padding: const EdgeInsets.all(14),
        child: Row(
          children: [
            CircleAvatar(radius: 36, backgroundImage: AssetImage(member.photo)),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(member.name,
                      style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                  Text('Matrícula: ${member.matricula}',
                      style: const TextStyle(color: Colors.grey)),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      _ActionChip(
                        icon: Icons.call,
                        label: 'Llamar',
                        color: Colors.green,
                        onTap: () => onLaunch(context, Uri.parse('tel:${member.phone}')),
                      ),
                      const SizedBox(width: 8),
                      _ActionChip(
                        icon: Icons.send,
                        label: 'Telegram',
                        color: AppTheme.accent,
                        onTap: () =>
                            onLaunch(context, Uri.parse('https://t.me/${member.telegram}')),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _ActionChip extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;
  const _ActionChip(
      {required this.icon, required this.label, required this.color, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(20),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(20),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 16, color: color),
            const SizedBox(width: 4),
            Text(label, style: TextStyle(color: color, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
