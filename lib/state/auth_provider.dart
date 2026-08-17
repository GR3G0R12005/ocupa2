import 'package:flutter/foundation.dart';

import '../core/token_storage.dart';
import '../models/user.dart';
import '../services/api_service.dart';

enum AuthStatus { unknown, loggedOut, loggedIn }

/// Estado de sesión de la app. Notifica a la UI cuando cambia el usuario o el
/// estado de autenticación, para mostrar/ocultar los módulos privados.
class AuthProvider extends ChangeNotifier {
  final ApiService api;
  final TokenStorage tokenStorage;

  AuthProvider({required this.api, required this.tokenStorage});

  AuthStatus status = AuthStatus.unknown;
  User? user;

  bool get isLoggedIn => status == AuthStatus.loggedIn;
  bool get needsProfile => user != null && !user!.profileCompleted;

  /// Al abrir la app: si hay token guardado, intenta recuperar el usuario.
  Future<void> bootstrap() async {
    final token = await tokenStorage.readToken();
    if (token == null || token.isEmpty) {
      status = AuthStatus.loggedOut;
      notifyListeners();
      return;
    }
    try {
      user = await api.me();
      status = AuthStatus.loggedIn;
    } catch (_) {
      await tokenStorage.clear();
      status = AuthStatus.loggedOut;
    }
    notifyListeners();
  }

  Future<void> _authenticated(String token, User u) async {
    await tokenStorage.saveToken(token);
    user = u;
    status = AuthStatus.loggedIn;
    notifyListeners();
  }

  Future<void> register({
    required String email,
    required String firstName,
    required String lastName,
    required String password,
    required String referralMatricula,
  }) async {
    final res = await api.register(
      email: email,
      firstName: firstName,
      lastName: lastName,
      password: password,
      referralMatricula: referralMatricula,
    );
    await _authenticated(res.token, res.user);
  }

  Future<void> login({required String email, required String password}) async {
    final res = await api.login(email: email, password: password);
    await _authenticated(res.token, res.user);
  }

  /// Refresca el usuario desde el API (ej. tras completar el perfil).
  Future<void> refreshUser() async {
    try {
      user = await api.me();
      notifyListeners();
    } catch (_) {}
  }

  void setUser(User u) {
    user = u;
    notifyListeners();
  }

  Future<void> logout() async {
    await tokenStorage.clear();
    user = null;
    status = AuthStatus.loggedOut;
    notifyListeners();
  }
}
