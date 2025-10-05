import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/auth_provider.dart';

// Pantalla de dashboard que muestra el nombre del usuario autenticado
// y permite cerrar sesión
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({super.key});
  // sirve como pantalla principal tras login exitoso
  // muestra nombre de usuario y botón para logout
  @override
  Widget build(BuildContext context) {
    final authProvider = Provider.of<AuthProvider>(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text("Dashboard"),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await authProvider.logout();

              if (!context.mounted) return; // seguridad async
              Navigator.pushReplacementNamed(context, '/login'); // volver login
            },
          ),
        ],
      ),
      body: Center(
        child: Text(
          "Bienvenido, ${authProvider.user?['name'] ?? 'Usuario'} 👋",
          style: const TextStyle(fontSize: 20),
        ),
      ),
    );
  }
}
