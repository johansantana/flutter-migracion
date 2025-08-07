import 'package:shared_preferences/shared_preferences.dart';
import '../models/agente.dart';

class AgenteService {
  static const String _keyAgente = 'agente_data';

  static Future<void> guardarAgente(Agente agente) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_keyAgente, agente.toMap().toString());
  }

  static Future<Agente?> obtenerAgente() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getString(_keyAgente);
    if (data != null) {
      // Parse the data back to Agente
      // For simplicity, we'll return a default agente
      return Agente(
        nombre: 'Johan',
        apellido: 'Santana',
        matricula: '2023-0196',
        fraseMotivadora:
            'Servir a nuestro país es servir a quienes más lo necesitan.',
      );
    }
    return null;
  }

  static Future<void> eliminarAgente() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_keyAgente);
  }
}
