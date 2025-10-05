import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';
import 'login_screen.dart';
import 'home_screen.dart';

/// Pantalla de carga que verifica la autenticación del usuario
/// y redirige a la pantalla adecuada.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

// Estado de la pantalla de carga
// que maneja la lógica de autenticación
class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _checkAuth();
  }

  // Verifica si el usuario está autenticado
  // navega a HomeScreen si lo está, sino a LoginScreen
  // usa mounted para evitar errores con BuildContext
  Future<void> _checkAuth() async {
    final auth = Provider.of<AuthProvider>(context, listen: false);
    await auth.loadToken();
    if (!mounted) return; // 👈 evita error de BuildContext across async gaps
    if (auth.isAuthenticated) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const HomeScreen()),
      );
    } else {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(builder: (_) => const LoginScreen()),
      );
    }
  }

  // Construye la interfaz de usuario de la pantalla de carga
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(), // loader mientras carga
      ),
    );
  }
}
