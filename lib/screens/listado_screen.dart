import 'package:flutter/material.dart';
import '../models/persona.dart';
import '../services/database_service.dart';
import 'detalle_persona_screen.dart';

class ListadoScreen extends StatefulWidget {
  const ListadoScreen({super.key});

  @override
  State<ListadoScreen> createState() => _ListadoScreenState();
}

class _ListadoScreenState extends State<ListadoScreen> {
  late Future<List<Persona>> _personasFuture;

  @override
  void initState() {
    super.initState();
    _cargarPersonas();
  }

  void _cargarPersonas() {
    setState(() {
      _personasFuture = DatabaseService().getPersonas();
    });
  }

  Future<void> _eliminarTodo() async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder:
          (context) => AlertDialog(
            title: const Text('¿Eliminar todos los registros?'),
            content: const Text(
              'Esta acción eliminará permanentemente todos los datos del dispositivo.',
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context, false),
                child: const Text('Cancelar'),
              ),
              TextButton(
                onPressed: () => Navigator.pop(context, true),
                style: TextButton.styleFrom(foregroundColor: Colors.red),
                child: const Text('Eliminar Todo'),
              ),
            ],
          ),
    );

    if (confirmado == true) {
      await DatabaseService().deleteAllPersonas();
      _cargarPersonas();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Todos los registros han sido eliminados'),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Personas Registradas'),
        actions: [
          IconButton(
            icon: const Icon(Icons.delete_forever),
            onPressed: _eliminarTodo,
            tooltip: 'Borrar Todo',
          ),
        ],
      ),
      body: FutureBuilder<List<Persona>>(
        future: _personasFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error, size: 48, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: ${snapshot.error}'),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _cargarPersonas,
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }

          final personas = snapshot.data!;
          if (personas.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.people, size: 64, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text(
                    'No hay personas registradas',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  const SizedBox(height: 16),
                  ElevatedButton(
                    onPressed: _cargarPersonas,
                    child: const Text('Actualizar'),
                  ),
                ],
              ),
            );
          }

          return RefreshIndicator(
            onRefresh: () async => _cargarPersonas(),
            child: ListView.builder(
              padding: const EdgeInsets.all(8),
              itemCount: personas.length,
              itemBuilder: (context, index) {
                final persona = personas[index];
                return Card(
                  margin: const EdgeInsets.symmetric(
                    vertical: 4,
                    horizontal: 8,
                  ),
                  child: ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Colors.blue,
                      child: Text(
                        persona.nombre?.substring(0, 1).toUpperCase() ?? '?',
                        style: const TextStyle(color: Colors.white),
                      ),
                    ),
                    title: Text(
                      persona.nombre ?? 'Sin nombre',
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Fecha: ${_formatFecha(persona.fechaHoraDetencion)}',
                        ),
                        if (persona.nacionalidad != null)
                          Text('Nacionalidad: ${persona.nacionalidad}'),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        if (persona.foto != null)
                          const Icon(Icons.photo, color: Colors.green, size: 16)
                        else
                          const Icon(Icons.photo, color: Colors.grey, size: 16),
                        const SizedBox(width: 4),
                        if (persona.notaVoz != null)
                          const Icon(Icons.mic, color: Colors.green, size: 16)
                        else
                          const Icon(Icons.mic, color: Colors.grey, size: 16),
                      ],
                    ),
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder:
                              (context) => DetallePersonaScreen(
                                persona: persona,
                                onDelete: _cargarPersonas,
                              ),
                        ),
                      );
                    },
                  ),
                );
              },
            ),
          );
        },
      ),
    );
  }

  String _formatFecha(DateTime fecha) {
    return '${fecha.day}/${fecha.month}/${fecha.year} ${fecha.hour}:${fecha.minute.toString().padLeft(2, '0')}';
  }
}
