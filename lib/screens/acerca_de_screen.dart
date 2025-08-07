import 'package:flutter/material.dart';
import '../models/agente.dart';
import '../services/agente_service.dart';

class AcercaDeScreen extends StatefulWidget {
  const AcercaDeScreen({super.key});

  @override
  State<AcercaDeScreen> createState() => _AcercaDeScreenState();
}

class _AcercaDeScreenState extends State<AcercaDeScreen> {
  Agente? _agente;

  @override
  void initState() {
    super.initState();
    _cargarAgente();
  }

  Future<void> _cargarAgente() async {
    final agente = await AgenteService.obtenerAgente();
    if (agente == null) {
      // Crear agente predeterminado si no existe
      final agentePredeterminado = Agente(
        nombre: 'Agente',
        apellido: 'Ejemplo',
        matricula: 'AGENTE-001',
        fraseMotivadora: 'Servir a nuestro país es servir a quienes más lo necesitan.',
      );
      await AgenteService.guardarAgente(agentePredeterminado);
      setState(() {
        _agente = agentePredeterminado;
      });
    } else {
      setState(() {
        _agente = agente;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Acerca de'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            const SizedBox(height: 20),
            const Icon(
              Icons.shield,
              size: 80,
              color: Colors.blue,
            ),
            const SizedBox(height: 20),
            const Text(
              'Agente de Migración',
              style: TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 30),
            if (_agente != null) ...[
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20.0),
                  child: Column(
                    children: [
                      Container(
                        width: 100,
                        height: 100,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          image: DecorationImage(
                            image: AssetImage('assets/agente.png'),
                            fit: BoxFit.cover,
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Text(
                        _agente!.nombreCompleto,
                        style: const TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        'Matrícula: ${_agente!.matricula}',
                        style: const TextStyle(
                          fontSize: 16,
                          color: Colors.grey,
                        ),
                      ),
                      const SizedBox(height: 20),
                      const Divider(),
                      const SizedBox(height: 16),
                      const Text(
                        'Frase Motivadora',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        '"${_agente!.fraseMotivadora}"',
                        style: const TextStyle(
                          fontSize: 16,
                          fontStyle: FontStyle.italic,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Sobre la Aplicación',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Esta aplicación ha sido desarrollada para apoyar a los agentes de migración en su labor de registrar y gestionar información sobre personas indocumentadas durante operativos en República Dominicana.',
                        style: TextStyle(fontSize: 14),
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'Características principales:',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 8),
                      _buildFeatureItem('Registro rápido y seguro'),
                      _buildFeatureItem('Almacenamiento local'),
                      _buildFeatureItem('Función de borrado diario'),
                      _buildFeatureItem('Interfaz intuitiva'),
                      _buildFeatureItem('Protección de datos'),
                    ],
                  ),
                ),
              ),
            ] else
              const Center(child: CircularProgressIndicator()),
            const SizedBox(height: 30),
            const Text(
              '© 2024 - Desarrollado para el Servicio Migratorio',
              style: TextStyle(
                fontSize: 12,
                color: Colors.grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFeatureItem(String text) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          const Icon(Icons.check_circle, size: 16, color: Colors.green),
          const SizedBox(width: 8),
          Text(text, style: const TextStyle(fontSize: 14)),
        ],
      ),
    );
  }
}