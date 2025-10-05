import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'providers/auth_provider.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'screens/register_screen.dart';

// Punto de entrada de la aplicación Flutter
// Configura providers y rutas
void main() {
  runApp(const MyApp());
}

// Widget raíz que configura providers y rutas
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthProvider()..loadToken()),
      ],
      child: Consumer<AuthProvider>(
        builder: (context, auth, _) {
          return MaterialApp(
            debugShowCheckedModeBanner: false,
            title: 'App Global',
            theme: ThemeData(primarySwatch: Colors.blue),
            routes: {
              '/login': (context) => const LoginScreen(),
              '/home': (context) => const HomeScreen(),
              '/register': (context) => const RegisterScreen(),
            },
            initialRoute: auth.isAuthenticated ? '/home' : '/login',
          );
        },
      ),
    );
  }
}

/// Valida si el usuario está autenticado y redirige según corresponda.
class AuthGate extends StatelessWidget {
  final AuthProvider auth;
  const AuthGate({super.key, required this.auth});

  @override
  Widget build(BuildContext context) {
    if (auth.isAuthenticated) {
      return const HomeScreen();
    } else {
      return const LoginScreen();
    }
  }
}
