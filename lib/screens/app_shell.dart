import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../core/theme.dart';
import '../state/auth_provider.dart';
import 'about/about_screen.dart';
import 'applications/my_applications_screen.dart';
import 'auth/login_screen.dart';
import 'contracts/my_contracts_screen.dart';
import 'forum/forum_screen.dart';
import 'home/home_screen.dart';
import 'news/news_screen.dart';
import 'offers/explore_offers_screen.dart';
import 'offers/my_likes_screen.dart';
import 'offers/my_offers_screen.dart';
import 'offers/offers_map_screen.dart';
import 'offers/publish_offer_screen.dart';
import 'payments/my_payments_screen.dart';
import 'profile/change_password_screen.dart';
import 'profile/profile_screen.dart';
import 'videos/videos_screen.dart';

/// Un destino del menú lateral.
class _Dest {
  final String title;
  final IconData icon;
  final WidgetBuilder builder;
  final bool requiresAuth;
  const _Dest(this.title, this.icon, this.builder, {this.requiresAuth = false});
}

/// Cascarón principal con menú lateral (Drawer). El menú cambia según el
/// estado de sesión: los módulos privados solo aparecen al iniciar sesión.
class AppShell extends StatefulWidget {
  const AppShell({super.key});

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  int _index = 0;

  // Módulos públicos (visibles siempre).
  static final List<_Dest> _public = [
    _Dest('Inicio', Icons.home_rounded, (_) => const HomeScreen()),
    _Dest('Noticias', Icons.article_rounded, (_) => const NewsScreen()),
    _Dest('Videos', Icons.ondemand_video_rounded, (_) => const VideosScreen()),
    _Dest('Acerca de', Icons.groups_rounded, (_) => const AboutScreen()),
  ];

  // Módulos privados (solo con sesión iniciada).
  static final List<_Dest> _private = [
    _Dest('Explorar ofertas', Icons.search_rounded,
        (_) => const ExploreOffersScreen(),
        requiresAuth: true),
    _Dest('Mapa de ofertas', Icons.map_rounded, (_) => const OffersMapScreen(),
        requiresAuth: true),
    _Dest('Publicar oferta', Icons.add_business_rounded,
        (_) => const PublishOfferScreen(),
        requiresAuth: true),
    _Dest('Mis ofertas', Icons.work_rounded, (_) => const MyOffersScreen(),
        requiresAuth: true),
    _Dest('Mis aplicaciones', Icons.assignment_turned_in_rounded,
        (_) => const MyApplicationsScreen(),
        requiresAuth: true),
    _Dest('Mis me gusta', Icons.favorite_rounded, (_) => const MyLikesScreen(),
        requiresAuth: true),
    _Dest('Mis contratos', Icons.handshake_rounded, (_) => const MyContractsScreen(),
        requiresAuth: true),
    _Dest('Foro', Icons.forum_rounded, (_) => const ForumScreen(),
        requiresAuth: true),
    _Dest('Mi perfil / experiencias', Icons.person_rounded,
        (_) => const ProfileScreen(),
        requiresAuth: true),
    _Dest('Mis pagos', Icons.receipt_long_rounded, (_) => const MyPaymentsScreen(),
        requiresAuth: true),
    _Dest('Cambiar contraseña', Icons.lock_reset_rounded,
        (_) => const ChangePasswordScreen(),
        requiresAuth: true),
  ];

  List<_Dest> _destsFor(bool loggedIn) => [
        ..._public,
        if (loggedIn) ..._private,
      ];

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final dests = _destsFor(auth.isLoggedIn);
    if (_index >= dests.length) _index = 0;
    final current = dests[_index];

    return Scaffold(
      appBar: AppBar(title: Text(current.title)),
      drawer: _buildDrawer(context, auth, dests),
      body: current.requiresAuth && !auth.isLoggedIn
          ? _LoginPrompt(onLogin: () => _goLogin(context))
          : current.builder(context),
    );
  }

  Widget _buildDrawer(BuildContext context, AuthProvider auth, List<_Dest> dests) {
    return Drawer(
      child: Column(
        children: [
          _DrawerHeader(auth: auth),
          Expanded(
            child: ListView.builder(
              padding: EdgeInsets.zero,
              itemCount: dests.length,
              itemBuilder: (context, i) {
                final d = dests[i];
                return ListTile(
                  leading: Icon(d.icon),
                  title: Text(d.title),
                  selected: i == _index,
                  selectedColor: AppTheme.primary,
                  selectedTileColor: AppTheme.primary.withValues(alpha: 0.08),
                  onTap: () {
                    setState(() => _index = i);
                    Navigator.pop(context);
                  },
                );
              },
            ),
          ),
          const Divider(height: 1),
          if (auth.isLoggedIn)
            ListTile(
              leading: const Icon(Icons.logout_rounded, color: Colors.red),
              title: const Text('Cerrar sesión', style: TextStyle(color: Colors.red)),
              onTap: () async {
                Navigator.pop(context);
                await context.read<AuthProvider>().logout();
                setState(() => _index = 0);
              },
            )
          else
            ListTile(
              leading: const Icon(Icons.login_rounded, color: AppTheme.primary),
              title: const Text('Iniciar sesión'),
              onTap: () {
                Navigator.pop(context);
                _goLogin(context);
              },
            ),
          const SizedBox(height: 8),
        ],
      ),
    );
  }

  void _goLogin(BuildContext context) {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => const LoginScreen()));
  }
}

class _DrawerHeader extends StatelessWidget {
  final AuthProvider auth;
  const _DrawerHeader({required this.auth});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 56, 16, 16),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [AppTheme.primary, AppTheme.accent],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text('Ocupa2',
              style: TextStyle(
                  color: Colors.white, fontSize: 26, fontWeight: FontWeight.bold)),
          const Text('Trabajos temporales',
              style: TextStyle(color: Colors.white70, fontSize: 13)),
          const SizedBox(height: 14),
          Row(
            children: [
              CircleAvatar(
                backgroundColor: Colors.white,
                child: Icon(
                  auth.isLoggedIn ? Icons.person : Icons.person_outline,
                  color: AppTheme.primary,
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  auth.isLoggedIn ? (auth.user?.displayName ?? 'Usuario') : 'Invitado',
                  style: const TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _LoginPrompt extends StatelessWidget {
  final VoidCallback onLogin;
  const _LoginPrompt({required this.onLogin});

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.lock_outline, size: 64, color: Colors.grey),
            const SizedBox(height: 12),
            const Text('Debes iniciar sesión para ver este módulo',
                textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton.icon(
              onPressed: onLogin,
              icon: const Icon(Icons.login),
              label: const Text('Iniciar sesión'),
            ),
          ],
        ),
      ),
    );
  }
}
