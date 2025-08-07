import 'dart:io';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter_migracion/screens/map_screen.dart';
import 'package:image_picker/image_picker.dart';
import 'package:permission_handler/permission_handler.dart';
import '../models/persona.dart';
import '../services/database_service.dart';
import '../services/location_service.dart';

class RegistroScreen extends StatefulWidget {
  const RegistroScreen({super.key});

  @override
  State<RegistroScreen> createState() => _RegistroScreenState();
}

class _RegistroScreenState extends State<RegistroScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _edadController = TextEditingController();
  final _nacionalidadController = TextEditingController();
  final _descripcionController = TextEditingController();

  File? _foto;
  bool _grabandoVoz = false;
  String? _notaVozPath;
  double? _selectedLat;
  double? _selectedLng;

  @override
  void dispose() {
    _nombreController.dispose();
    _edadController.dispose();
    _nacionalidadController.dispose();
    _descripcionController.dispose();
    super.dispose();
  }

  Future<void> _tomarFoto() async {
    // Check if permission is already granted
    var status = await Permission.camera.status;
    
    // If permission is not granted, request it
    if (!status.isGranted) {
      status = await Permission.camera.request();
    }
    
    // If permission is permanently denied, open app settings
    if (status.isPermanentlyDenied) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (BuildContext context) => AlertDialog(
            title: const Text('Permiso de cámara requerido'),
            content: const Text('Para tomar fotos, necesitamos acceso a la cámara. Por favor, habilite el permiso en la configuración de la aplicación.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancelar'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  openAppSettings();
                },
                child: const Text('Abrir configuración'),
              ),
            ],
          ),
        );
      }
      return;
    }
    
    // If permission is granted, proceed with taking photo
    if (status.isGranted) {
      try {
        final picker = ImagePicker();
        final pickedFile = await picker.pickImage(source: ImageSource.camera);
        if (pickedFile != null) {
          setState(() {
            _foto = File(pickedFile.path);
          });
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error al tomar foto: $e')),
          );
        }
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Permiso de cámara denegado')),
        );
      }
    }
  }

  Future<void> _seleccionarImagen() async {
    // Check if permission is already granted
    var status = await Permission.photos.status;
    
    // If permission is not granted, request it
    if (!status.isGranted) {
      status = await Permission.photos.request();
    }
    
    // If permission is permanently denied, open app settings
    if (status.isPermanentlyDenied) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (BuildContext context) => AlertDialog(
            title: const Text('Permiso de galería requerido'),
            content: const Text('Para seleccionar imágenes, necesitamos acceso a la galería. Por favor, habilite el permiso en la configuración de la aplicación.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancelar'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  openAppSettings();
                },
                child: const Text('Abrir configuración'),
              ),
            ],
          ),
        );
      }
      return;
    }
    
    // If permission is granted, proceed with selecting image
    if (status.isGranted) {
      try {
        final picker = ImagePicker();
        final pickedFile = await picker.pickImage(source: ImageSource.gallery);
        if (pickedFile != null) {
          setState(() {
            _foto = File(pickedFile.path);
          });
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error al seleccionar imagen: $e')),
          );
        }
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Permiso de galería denegado')),
        );
      }
    }
  }

  Future<void> _grabarNotaVoz() async {
    // Check if permission is already granted
    var status = await Permission.microphone.status;
    
    // If permission is not granted, request it
    if (!status.isGranted) {
      status = await Permission.microphone.request();
    }
    
    // If permission is permanently denied, open app settings
    if (status.isPermanentlyDenied) {
      if (mounted) {
        showDialog(
          context: context,
          builder: (BuildContext context) => AlertDialog(
            title: const Text('Permiso de micrófono requerido'),
            content: const Text('Para grabar notas de voz, necesitamos acceso al micrófono. Por favor, habilite el permiso en la configuración de la aplicación.'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Cancelar'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  openAppSettings();
                },
                child: const Text('Abrir configuración'),
              ),
            ],
          ),
        );
      }
      return;
    }
    
    // If permission is granted, proceed with recording voice note
    if (status.isGranted) {
      try {
        setState(() {
          _grabandoVoz = true;
        });

        // Aquí iría la lógica para grabar voz
        // Por simplicidad, usaremos un texto temporal
        await Future.delayed(const Duration(seconds: 2));

        setState(() {
          _grabandoVoz = false;
          _notaVozPath = 'nota_voz_temporal.wav';
        });

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Nota de voz grabada')),
          );
        }
      } catch (e) {
        setState(() {
          _grabandoVoz = false;
        });
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(content: Text('Error al grabar nota de voz: $e')),
          );
        }
      }
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Permiso de micrófono denegado')),
        );
      }
    }
  }

  @override
  void initState() {
    super.initState();
    _obtenerUbicacionActual();
  }

  Future<void> _obtenerUbicacionActual() async {
    try {
      final position = await LocationService.getCurrentLocation();
      if (position != null && mounted) {
        setState(() {
          _selectedLat = position.latitude;
          _selectedLng = position.longitude;
        });
      }
    } catch (e) {
      // Silently handle error
    }
  }

  Future<void> _seleccionarUbicacion() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder:
            (context) => MapScreen(
              onLocationSelected: (lat, lng) {
                setState(() {
                  _selectedLat = lat;
                  _selectedLng = lng;
                });
              },
              initialLat: _selectedLat,
              initialLng: _selectedLng,
            ),
      ),
    );
  }

  Future<void> _guardarRegistro() async {
    if (_formKey.currentState!.validate()) {
      try {
        Uint8List? fotoBytes;
        if (_foto != null) {
          fotoBytes = await _foto!.readAsBytes();
        }

        final persona = Persona(
          nombre:
              _nombreController.text.isEmpty ? null : _nombreController.text,
          edadEstimada:
              _edadController.text.isEmpty
                  ? null
                  : int.tryParse(_edadController.text),
          nacionalidad:
              _nacionalidadController.text.isEmpty
                  ? null
                  : _nacionalidadController.text,
          fechaHoraDetencion: DateTime.now(),
          latitud: _selectedLat,
          longitud: _selectedLng,
          descripcion: _descripcionController.text,
          foto: fotoBytes,
          notaVoz: _notaVozPath,
        );

        await DatabaseService().insertPersona(persona);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Registro guardado exitosamente')),
          );
          _limpiarFormulario();
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(
            context,
          ).showSnackBar(SnackBar(content: Text('Error al guardar: $e')));
        }
      }
    }
  }

  void _limpiarFormulario() {
    _formKey.currentState!.reset();
    _nombreController.clear();
    _edadController.clear();
    _nacionalidadController.clear();
    _descripcionController.clear();
    setState(() {
      _foto = null;
      _notaVozPath = null;
      _selectedLat = null;
      _selectedLng = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registro de Persona Indocumentada')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Text(
                        'Datos Básicos',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _nombreController,
                        decoration: const InputDecoration(
                          labelText: 'Nombre (si lo conoce)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _edadController,
                        decoration: const InputDecoration(
                          labelText: 'Edad estimada',
                          border: OutlineInputBorder(),
                        ),
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _nacionalidadController,
                        decoration: const InputDecoration(
                          labelText: 'Nacionalidad (opcional)',
                          border: OutlineInputBorder(),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Text(
                        'Descripción del Encuentro',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: _descripcionController,
                        decoration: const InputDecoration(
                          labelText: 'Descripción detallada',
                          border: OutlineInputBorder(),
                        ),
                        maxLines: 4,
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Por favor ingrese una descripción';
                          }
                          return null;
                        },
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Text(
                        'Ubicación',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      ElevatedButton.icon(
                        onPressed: _seleccionarUbicacion,
                        icon: const Icon(Icons.map),
                        label: const Text('Seleccionar Ubicación en Mapa'),
                      ),
                      const SizedBox(height: 8),
                      if (_selectedLat != null && _selectedLng != null)
                        Column(
                          children: [
                            Text(
                              'Lat: ${_selectedLat!.toStringAsFixed(6)}',
                              style: const TextStyle(fontSize: 14),
                            ),
                            Text(
                              'Lng: ${_selectedLng!.toStringAsFixed(6)}',
                              style: const TextStyle(fontSize: 14),
                            ),
                          ],
                        )
                      else
                        const Text(
                          'No se ha seleccionado ubicación',
                          style: TextStyle(color: Colors.grey),
                        ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16.0),
                  child: Column(
                    children: [
                      const Text(
                        'Evidencias',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          ElevatedButton.icon(
                            onPressed: _tomarFoto,
                            icon: const Icon(Icons.camera_alt),
                            label: const Text('Tomar Foto'),
                          ),
                          const SizedBox(width: 8),
                          ElevatedButton.icon(
                            onPressed: _seleccionarImagen,
                            icon: const Icon(Icons.photo_library),
                            label: const Text('Galería'),
                          ),
                          const SizedBox(width: 16),
                          if (_foto != null)
                            Row(
                              children: [
                                const Icon(Icons.check_circle, color: Colors.green),
                                const SizedBox(width: 8),
                                GestureDetector(
                                  onTap: () {
                                    if (_foto != null) {
                                      showDialog(
                                        context: context,
                                        builder: (context) => Dialog(
                                          child: Image.file(_foto!),
                                        ),
                                      );
                                    }
                                  },
                                  child: const Text('Ver imagen', style: TextStyle(color: Colors.blue)),
                                ),
                              ],
                            )
                          else
                            const Icon(Icons.image, color: Colors.grey),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          ElevatedButton.icon(
                            onPressed: _grabandoVoz ? null : _grabarNotaVoz,
                            icon: Icon(
                              _grabandoVoz ? Icons.mic_off : Icons.mic,
                            ),
                            label: Text(
                              _grabandoVoz ? 'Grabando...' : 'Grabar Nota',
                            ),
                          ),
                          const SizedBox(width: 16),
                          if (_notaVozPath != null)
                            const Icon(Icons.check_circle, color: Colors.green)
                          else
                            const Icon(Icons.mic, color: Colors.grey),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: _guardarRegistro,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: const Text(
                  'Guardar Registro',
                  style: TextStyle(fontSize: 16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
