import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:geolocator/geolocator.dart';
import 'package:flutter_map/flutter_map.dart';
import 'package:latlong2/latlong.dart';

import '../providers/auth_provider.dart';
import '../services/location_service.dart';

// Pantalla principal que muestra datos del usuario y su ubicación actual en un mapa
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

// Muestra datos del usuario autenticado y su ubicación actual  en un mapa
// Permite refrescar ubicación y cerrar sesión
class _HomeScreenState extends State<HomeScreen> {
  Position? _currentPosition;
  String? _locationError;

  @override
  void initState() {
    super.initState();
    _loadLocation();
  }

  // Cargar ubicación actual del usuario
  // Maneja permisos y servicios de ubicación
  Future<void> _loadLocation() async {
    final position = await LocationService.getCurrentLocation();
    if (!mounted) return;

    if (position != null) {
      setState(() {
        _currentPosition = position;
        _locationError = null;
      });
    } else {
      setState(() {
        _locationError = "No se pudo obtener la ubicación.";
      });
    }
  }

  // Construir UI con datos del usuario y mapa
  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthProvider>(context);
    final user = auth.user;

    return Scaffold(
      appBar: AppBar(
        title: const Text("Inicio"),
        actions: [
          IconButton(icon: const Icon(Icons.refresh), onPressed: _loadLocation),
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () async {
              await auth.logout();
              if (context.mounted) {
                Navigator.pushReplacementNamed(context, '/login');
              }
            },
          ),
        ],
      ),
      body: Center(
        child: user == null
            ? const Text("No hay usuario autenticado")
            : SingleChildScrollView(
                padding: const EdgeInsets.all(20.0),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Datos del usuario
                    Text(
                      "Bienvenido, ${user['name']}!",
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      "Correo: ${user['email']}",
                      style: const TextStyle(fontSize: 18),
                    ),
                    if (user['universidad'] != null)
                      Text(
                        "Universidad: ${user['universidad']}",
                        style: const TextStyle(fontSize: 18),
                      ),
                    if (user['carrera'] != null)
                      Text(
                        "Carrera: ${user['carrera']}",
                        style: const TextStyle(fontSize: 18),
                      ),
                    if (user['telefono'] != null)
                      Text(
                        "Teléfono: ${user['telefono']}",
                        style: const TextStyle(fontSize: 18),
                      ),

                    const SizedBox(height: 20),
                    const Divider(),

                    // Ubicación
                    const Text(
                      "Ubicación actual:",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 10),

                    if (_locationError != null)
                      Text(
                        _locationError!,
                        style: const TextStyle(color: Colors.red),
                      )
                    else if (_currentPosition != null) ...[
                      Text(
                        "Latitud: ${_currentPosition!.latitude}",
                        style: const TextStyle(fontSize: 18),
                      ),
                      Text(
                        "Longitud: ${_currentPosition!.longitude}",
                        style: const TextStyle(fontSize: 18),
                      ),
                      const SizedBox(height: 20),

                      // Mapa con la ubicación
                      SizedBox(
                        height: 300,
                        child: FlutterMap(
                          options: MapOptions(
                            initialCenter: LatLng(
                              _currentPosition!.latitude,
                              _currentPosition!.longitude,
                            ),
                            initialZoom: 15,
                          ),
                          children: [
                            TileLayer(
                              urlTemplate:
                                  "https://tile.openstreetmap.org/{z}/{x}/{y}.png",
                              userAgentPackageName: 'com.example.app',
                            ),
                            MarkerLayer(
                              markers: [
                                Marker(
                                  point: LatLng(
                                    _currentPosition!.latitude,
                                    _currentPosition!.longitude,
                                  ),
                                  width: 60,
                                  height: 60,
                                  child: const Icon(
                                    Icons.location_on,
                                    color: Colors.red,
                                    size: 40,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ] else
                      const Center(child: CircularProgressIndicator()),
                  ],
                ),
              ),
      ),
    );
  }
}
