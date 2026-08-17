import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/api_client.dart';
import 'core/theme.dart';
import 'core/token_storage.dart';
import 'screens/app_shell.dart';
import 'services/api_service.dart';
import 'state/auth_provider.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();

  final tokenStorage = TokenStorage();
  final apiClient = ApiClient(tokenStorage);
  final apiService = ApiService(apiClient);
  final auth = AuthProvider(api: apiService, tokenStorage: tokenStorage);

  // Si el token vence, cerrar sesión automáticamente.
  apiClient.onUnauthorized = () => auth.logout();

  auth.bootstrap();

  runApp(OcupaApp(auth: auth, api: apiService));
}

class OcupaApp extends StatelessWidget {
  final AuthProvider auth;
  final ApiService api;
  const OcupaApp({super.key, required this.auth, required this.api});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        Provider<ApiService>.value(value: api),
        ChangeNotifierProvider<AuthProvider>.value(value: auth),
      ],
      child: MaterialApp(
        title: 'Ocupa2',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light(),
        home: const _Root(),
      ),
    );
  }
}

/// Muestra un splash mientras se resuelve el estado de sesión inicial.
class _Root extends StatelessWidget {
  const _Root();

  @override
  Widget build(BuildContext context) {
    final status = context.select<AuthProvider, AuthStatus>((a) => a.status);
    if (status == AuthStatus.unknown) {
      return const Scaffold(
        backgroundColor: AppTheme.primary,
        body: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.work_history_rounded, size: 80, color: Colors.white),
              SizedBox(height: 16),
              Text('Ocupa2',
                  style: TextStyle(
                      color: Colors.white, fontSize: 28, fontWeight: FontWeight.bold)),
              SizedBox(height: 24),
              CircularProgressIndicator(color: Colors.white),
            ],
          ),
        ),
      );
    }
    return const AppShell();
  }
}
