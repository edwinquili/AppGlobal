import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart'; // 👈 Para detectar si es web
import 'package:http/http.dart' as http;

// Servicio para manejar llamadas a la API de autenticación
// - login
class ApiService {
  // Detecta automáticamente si corre en Web o en dispositivo
  static String get baseUrl {
    if (kIsWeb) {
      return "http://192.168.1.14:3000/api/auth"; // Para Chrome/Web
    } else {
      return "http://192.168.1.14:3000/api/auth"; // Para Android/iOS emulador
      // en celular físico, cámbialo por tu IP local (ej: "http://192.168.1.14:3000/api/auth")
    }
  }

  // Future que maneja login y devuelve token y user o null si falla
  // Recibe email y password y hace POST a /api/auth/login
  // Devuelve un Map con token y user o null si falla
  static Future<Map<String, dynamic>?> login(
    String email,
    String password,
  ) async {
    final url = Uri.parse("$baseUrl/login");
    final response = await http.post(
      url,
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({"email": email, "password": password}),
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    return null;
  }

  // Future que obtiene el perfil del usuario autenticado
  // Recibe el token y hace GET a /api/auth/me
  static Future<Map<String, dynamic>?> me(String token) async {
    final url = Uri.parse("$baseUrl/me");
    final response = await http.get(
      url,
      headers: {"Authorization": "Bearer $token"},
    );

    if (response.statusCode == 200) {
      return jsonDecode(response.body)['user'];
    }
    return null;
  }

  // Future que maneja el registro de un nuevo usuario
  // Recibe un Map con los datos del usuario y hace POST a /api/auth/register
  static Future<Map<String, dynamic>?> register(
    Map<String, dynamic> data,
  ) async {
    final url = Uri.parse('$baseUrl/register');

    try {
      final res = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode(data),
      );

      final body = jsonDecode(res.body);

      if (res.statusCode == 201) {
        // Registro exitoso
        return body;
      } else {
        // Devuelve también el mensaje de error del backend
        return {
          "error": true,
          "message": body["message"] ?? "Error en el registro",
        };
      }
    } catch (e) {
      return {"error": true, "message": "Error de conexión: $e"};
    }
  }
}
