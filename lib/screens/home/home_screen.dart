import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/theme.dart';

class _Slide {
  final String title;
  final String subtitle;
  final IconData icon;
  const _Slide(this.title, this.subtitle, this.icon);
}

/// Inicio: slider de bienvenida a la plataforma.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _controller = PageController();
  Timer? _timer;
  int _page = 0;

  static const _slides = [
    _Slide('Bienvenido a Ocupa2', 'Conecta trabajos puntuales con quienes los resuelven.',
        Icons.handshake_rounded),
    _Slide('Publica una oferta', 'Cuidado, limpieza, chofer, plomería y mucho más.',
        Icons.add_business_rounded),
    _Slide('Aplica y gana', 'Muestra tu experiencia y conviértete en el finalista.',
        Icons.emoji_events_rounded),
    _Slide('Todo desde tu celular', 'Explora ofertas en el mapa y aplica en segundos.',
        Icons.smartphone_rounded),
  ];

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (!mounted || !_controller.hasClients) return;
      final next = (_page + 1) % _slides.length;
      _controller.animateToPage(next,
          duration: const Duration(milliseconds: 400), curve: Curves.easeInOut);
    });
  }

  @override
  void dispose() {
    _timer?.cancel();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      child: Column(
        children: [
          SizedBox(
            height: 320,
            child: PageView.builder(
              controller: _controller,
              itemCount: _slides.length,
              onPageChanged: (i) => setState(() => _page = i),
              itemBuilder: (context, i) => _SlideCard(slide: _slides[i]),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: List.generate(
              _slides.length,
              (i) => AnimatedContainer(
                duration: const Duration(milliseconds: 250),
                margin: const EdgeInsets.symmetric(horizontal: 4),
                width: _page == i ? 22 : 8,
                height: 8,
                decoration: BoxDecoration(
                  color: _page == i ? AppTheme.primary : Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
          const SizedBox(height: 20),
          const Padding(
            padding: EdgeInsets.symmetric(horizontal: 20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('¿Qué es Ocupa2?',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                SizedBox(height: 8),
                Text(
                  'Ocupa2 es una plataforma de empleos temporales. Cualquier usuario puede '
                  'publicar una oferta o aplicar a las que le interesen. Quien publica revisa '
                  'a los aplicantes, los califica y elige un ganador. La identidad de quien '
                  'publica permanece oculta hasta que selecciona a su finalista.',
                  style: TextStyle(height: 1.5, color: Colors.black87),
                ),
              ],
            ),
          ),
          const SizedBox(height: 24),
        ],
      ),
    );
  }
}

class _SlideCard extends StatelessWidget {
  final _Slide slide;
  const _SlideCard({required this.slide});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppTheme.primary, AppTheme.accent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(20),
      ),
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(slide.icon, size: 72, color: Colors.white),
          const Spacer(),
          Text(slide.title,
              style: const TextStyle(
                  color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
          const SizedBox(height: 8),
          Text(slide.subtitle,
              style: const TextStyle(color: Colors.white70, fontSize: 15, height: 1.4)),
        ],
      ),
    );
  }
}
