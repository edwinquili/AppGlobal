import 'package:flutter/material.dart';
import '../services/api_service.dart';

/// Pantalla de registro de nuevos usuarios
/// con campos para nombre, email, contraseña, universidad, carrera y teléfono.
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

// Estado de la pantalla de registro
// que maneja el formulario y la lógica de registro
class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();
  final _uniCtrl = TextEditingController();
  final _careerCtrl = TextEditingController();
  final _phoneCtrl = TextEditingController();
  bool _loading = false;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    _uniCtrl.dispose();
    _careerCtrl.dispose();
    _phoneCtrl.dispose();
    super.dispose();
  }

  // Maneja el proceso de registro
  // enviando los datos al servicio API
  Future<void> _register() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    final data = {
      "name": _nameCtrl.text,
      "email": _emailCtrl.text,
      "password": _passwordCtrl.text,
      "universidad": _uniCtrl.text,
      "carrera": _careerCtrl.text,
      "telefono": _phoneCtrl.text,
    };

    final response = await ApiService.register(data);

    if (!mounted) return;
    setState(() => _loading = false);

    if (response != null && response["user"] != null) {
      // Registro exitoso
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("✅ Registro exitoso, inicia sesión")),
      );
      Navigator.pushReplacementNamed(context, "/login");
    } else {
      // Error (ej: correo en uso)
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(response?["message"] ?? "❌ Error al registrarse"),
        ),
      );
    }
  }

  // Construye la interfaz de usuario de la pantalla de registro
  // con un formulario y botones
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Registro")),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              children: [
                TextFormField(
                  controller: _nameCtrl,
                  decoration: const InputDecoration(
                    labelText: "Nombre completo",
                  ),
                  validator: (v) => v == null || v.isEmpty ? "Requerido" : null,
                ),
                TextFormField(
                  controller: _emailCtrl,
                  decoration: const InputDecoration(
                    labelText: "Correo electrónico",
                  ),
                  keyboardType: TextInputType.emailAddress,
                  validator: (v) =>
                      v == null || !v.contains("@") ? "Correo inválido" : null,
                ),
                TextFormField(
                  controller: _passwordCtrl,
                  decoration: const InputDecoration(labelText: "Contraseña"),
                  obscureText: true,
                  validator: (v) =>
                      v != null && v.length < 6 ? "Mínimo 6 caracteres" : null,
                ),
                TextFormField(
                  controller: _uniCtrl,
                  decoration: const InputDecoration(labelText: "Universidad"),
                ),
                TextFormField(
                  controller: _careerCtrl,
                  decoration: const InputDecoration(labelText: "Carrera"),
                ),
                TextFormField(
                  controller: _phoneCtrl,
                  decoration: const InputDecoration(labelText: "Teléfono"),
                  keyboardType: TextInputType.phone,
                ),
                const SizedBox(height: 20),
                _loading
                    ? const CircularProgressIndicator()
                    : ElevatedButton(
                        onPressed: _register,
                        child: const Text("Registrarse"),
                      ),
                TextButton(
                  onPressed: () =>
                      Navigator.pushReplacementNamed(context, "/login"),
                  child: const Text("Ya tienes cuenta? Inicia sesión"),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
