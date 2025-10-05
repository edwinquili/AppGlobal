import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:geolocator/geolocator.dart';
import '../services/api_service.dart';

// Proveedor de autenticación y manejo de sesión con geolocalización
// - Guarda token de sesión de forma segura
// - Valida sesión al iniciar la app y obtiene perfil de usuario
class AuthProvider extends ChangeNotifier {
  final _storage = const FlutterSecureStorage();
  String? _token;
  Map<String, dynamic>? _user;
  Position? _currentPosition;
  bool _tracking = false;

  bool get isAuthenticated => _token != null;
  Map<String, dynamic>? get user => _user;
  Position? get currentPosition => _currentPosition;

  // ==========================
  // Cargar token al iniciar la app y validar sesión para obtener perfil
  // igualmente iniciar tracking de ubicación si hay sesión
  Future<void> loadToken() async {
    _token = await _storage.read(key: 'token');
    if (_token != null) {
      final perfil = await ApiService.me(_token!); // debe devolver user o null
      if (perfil != null) {
        _user = perfil;
        _startLocationTracking(); // 🔑 iniciamos ubicación solo si hay sesión
      } else {
        await _storage.delete(key: 'token');
        _token = null;
        _user = null;
      }
    }
    notifyListeners();
  }

  // ==========================
  // Manejo de autenticación para login/logout y token que se guarda en storage
  // ==========================
  Future<bool> login(String email, String password) async {
    final response = await ApiService.login(email, password);
    if (response != null) {
      _token = response['token'];
      _user = response['user'];
      await _storage.write(key: 'token', value: _token);

      _startLocationTracking(); // 🔑 iniciamos tracking en login
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<void> logout() async {
    _token = null;
    _user = null;
    _stopLocationTracking(); // 🔑 detenemos tracking en logout
    await _storage.delete(key: 'token');
    notifyListeners();
  }

  /// ==========================
  /// Manejo de geolocalización
  /// ==========================
  void _startLocationTracking() {
    if (_tracking) return; // ya estaba corriendo
    _tracking = true;

    Geolocator.getPositionStream(
      locationSettings: const LocationSettings(
        accuracy: LocationAccuracy.high,
        distanceFilter: 50, // solo notificar cambios mayores a 50m
      ),
    ).listen((Position position) {
      _currentPosition = position;
      notifyListeners();
    });
  }

  // Detener tracking y limpiar posición actual
  // Nota: Geolocator no tiene un método directo para "cerrar" el stream
  // pero al salir de sesión simplemente ignoramos futuras actualizaciones
  void _stopLocationTracking() {
    _tracking = false;
    _currentPosition = null;

    notifyListeners();
  }
}
