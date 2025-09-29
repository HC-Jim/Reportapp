import 'dart:io';
import 'package:flutter/material.dart';
import 'package:google_maps_flutter/google_maps_flutter.dart';
import 'package:geolocator/geolocator.dart';
import 'package:geocoding/geocoding.dart';
import 'package:image_picker/image_picker.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BnvReporte extends StatefulWidget {
  const BnvReporte({super.key});

  @override
  State<BnvReporte> createState() => _BnvReporteState();
}

class _BnvReporteState extends State<BnvReporte> {
  final _formKey = GlobalKey<FormState>();

  String? _puntoCritico;
  String? _tipoResiduo;
  String? _barrio;
  String? _numeroCasa;
  String? _descripcion;
  String? _direccionSeleccionada;

  LatLng? _ubicacionSeleccionada;
  GoogleMapController? _mapController;
  MapType _mapType = MapType.normal;

  File? _imagen;
  String? _imagenUrl;

  final supabase = Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    _obtenerUbicacionActual();
  }

  Future<void> _obtenerUbicacionActual() async {
    bool serviceEnabled;
    LocationPermission permission;

    serviceEnabled = await Geolocator.isLocationServiceEnabled();
    if (!serviceEnabled) return;

    permission = await Geolocator.checkPermission();
    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
      if (permission == LocationPermission.denied) return;
    }

    if (permission == LocationPermission.deniedForever) {
      return;
    }

    final position = await Geolocator.getCurrentPosition(
      desiredAccuracy: LocationAccuracy.high,
    );

    setState(() {
      _ubicacionSeleccionada = LatLng(position.latitude, position.longitude);
    });

    _mapController?.animateCamera(
      CameraUpdate.newLatLngZoom(_ubicacionSeleccionada!, 16),
    );

    _actualizarDireccion(_ubicacionSeleccionada!);
  }

  Future<void> _actualizarDireccion(LatLng pos) async {
    try {
      List<Placemark> placemarks =
          await placemarkFromCoordinates(pos.latitude, pos.longitude);

      if (placemarks.isNotEmpty) {
        final placemark = placemarks.first;
        setState(() {
          _direccionSeleccionada =
              "${placemark.street}, ${placemark.locality}, ${placemark.country}";
        });
      }
    } catch (e) {
      debugPrint("Error obteniendo dirección: $e");
    }
  }

 Future<void> _seleccionarImagen() async {
  final ImagePicker picker = ImagePicker();

  final opcion = await showDialog<ImageSource>(
    context: context,
    builder: (context) => AlertDialog(
      title: const Text("Seleccionar imagen"),
      content: const Text("¿De dónde deseas obtener la foto?"),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context, ImageSource.camera),
          child: const Text("Cámara"),
        ),
        TextButton(
          onPressed: () => Navigator.pop(context, ImageSource.gallery),
          child: const Text("Galería"),
        ),
      ],
    ),
  );

  if (opcion != null) {
    final XFile? file = await picker.pickImage(
      source: opcion,
      imageQuality: 70,
    );

    if (file != null) {
      setState(() {
        _imagen = File(file.path);
      });
    }
  }
}


  Future<String?> _subirImagen(File imagen) async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) return null;

      final fileName =
          "reporte_${user.id}_${DateTime.now().millisecondsSinceEpoch}.jpg";

      await supabase.storage.from('reportes-fotos').upload(fileName, imagen);

      final publicUrl =
          supabase.storage.from('reportes-fotos').getPublicUrl(fileName);

      return publicUrl;
    } catch (e) {
      debugPrint("Error subiendo imagen: $e");
      return null;
    }
  }

  Future<void> _guardarReporte() async {
    if (_formKey.currentState!.validate() && _ubicacionSeleccionada != null) {
      _formKey.currentState!.save();
      final user = supabase.auth.currentUser;

      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Debes iniciar sesión")),
        );
        return;
      }

      // Subir imagen si existe
      if (_imagen != null) {
        _imagenUrl = await _subirImagen(_imagen!);
      }

      try {
        await supabase.from('reportes').insert({
          "id_usuario": user.id,
          "punto_critico": _puntoCritico,
          "tipo_residuo": _tipoResiduo,
          "barrio": _barrio,
          "numero_casa": _numeroCasa,
          "descripcion": _descripcion,
          "latitud": _ubicacionSeleccionada!.latitude,
          "longitud": _ubicacionSeleccionada!.longitude,
          "direccion": _direccionSeleccionada,
          "imagen_url": _imagenUrl,
          "fecha": DateTime.now().toIso8601String(),
          "estado": "Pendiente",
        });
        // Actualizar contador de reportes en perfil
        // Obtener el valor actual de num_reportes
        final perfilResponse = await supabase
            .from('perfiles')
            .select('num_reportes')
            .eq('id', user.id)
            .single();

        final currentReportes = perfilResponse['num_reportes'] ?? 0;

        await supabase.from('perfiles').update({
          'num_reportes': currentReportes + 1,
        }).eq('id', user.id);

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Reporte enviado con éxito ✅")),
        );

        setState(() {
          _formKey.currentState!.reset();
          _imagen = null;
        });
      } catch (e) {
        debugPrint("Error guardando reporte: $e");
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Error al guardar reporte ❌")),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Completa el formulario y selecciona ubicación")),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: _ubicacionSeleccionada == null
          ? const Center(child: CircularProgressIndicator())
          : Stack(
              children: [
                GoogleMap(
                  initialCameraPosition: CameraPosition(
                    target: _ubicacionSeleccionada!,
                    zoom: 16,
                  ),
                  onMapCreated: (controller) => _mapController = controller,
                  mapType: _mapType,
                  markers: {
                    Marker(
                      markerId: const MarkerId("seleccion"),
                      position: _ubicacionSeleccionada!,
                      draggable: true,
                      onDragEnd: (pos) {
                        setState(() {
                          _ubicacionSeleccionada = pos;
                        });
                        _actualizarDireccion(pos);
                      },
                    ),
                  },
                  onTap: (pos) {
                    setState(() {
                      _ubicacionSeleccionada = pos;
                    });
                    _actualizarDireccion(pos);
                  },
                ),

                // FORMULARIO
                DraggableScrollableSheet(
                  initialChildSize: 0.4,
                  minChildSize: 0.25,
                  maxChildSize: 0.9,
                  builder: (context, scrollController) {
                    return Container(
                      padding: const EdgeInsets.all(16),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.vertical(
                          top: Radius.circular(25),
                        ),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 10,
                            offset: Offset(0, -2),
                          ),
                        ],
                      ),
                      child: SingleChildScrollView(
                        controller: scrollController,
                        child: Form(
                          key: _formKey,
                          child: Column(
                            children: [
                              Container(
                                width: 50,
                                height: 5,
                                decoration: BoxDecoration(
                                  color: Colors.grey[400],
                                  borderRadius: BorderRadius.circular(10),
                                ),
                              ),
                              const SizedBox(height: 15),

                              // Dirección
                              TextFormField(
                                readOnly: true,
                                decoration: InputDecoration(
                                  labelText: "Ubicación seleccionada",
                                  border: OutlineInputBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                controller: TextEditingController(
                                  text: _direccionSeleccionada ?? "Sin dirección",
                                ),
                              ),
                              const SizedBox(height: 12),

                              DropdownButtonFormField<String>(
                                decoration: const InputDecoration(
                                  labelText: "Punto crítico",
                                  border: OutlineInputBorder(),
                                ),
                                items: ["Basura acumulada", "Contenedor lleno", "Otro"]
                                    .map((e) =>
                                        DropdownMenuItem(value: e, child: Text(e)))
                                    .toList(),
                                onChanged: (val) => _puntoCritico = val,
                                validator: (val) =>
                                    val == null ? "Seleccione un punto crítico" : null,
                              ),
                              const SizedBox(height: 12),

                              DropdownButtonFormField<String>(
                                decoration: const InputDecoration(
                                  labelText: "Tipo de residuo",
                                  border: OutlineInputBorder(),
                                ),
                                items: ["Orgánico", "Plástico", "Vidrio", "Metal", "Otro"]
                                    .map((e) =>
                                        DropdownMenuItem(value: e, child: Text(e)))
                                    .toList(),
                                onChanged: (val) => _tipoResiduo = val,
                                validator: (val) =>
                                    val == null ? "Seleccione un tipo de residuo" : null,
                              ),
                              const SizedBox(height: 12),

                              TextFormField(
                                decoration: const InputDecoration(
                                  labelText: "Barrio",
                                  border: OutlineInputBorder(),
                                ),
                                onSaved: (val) => _barrio = val,
                                validator: (val) =>
                                    val!.isEmpty ? "Ingrese el barrio" : null,
                              ),
                              const SizedBox(height: 12),

                              TextFormField(
                                decoration: const InputDecoration(
                                  labelText: "Número de casa",
                                  border: OutlineInputBorder(),
                                ),
                                onSaved: (val) => _numeroCasa = val,
                                validator: (val) =>
                                    val!.isEmpty ? "Ingrese el número de casa" : null,
                              ),
                              const SizedBox(height: 12),

                              TextFormField(
                                decoration: const InputDecoration(
                                  labelText: "Descripción del problema",
                                  border: OutlineInputBorder(),
                                ),
                                maxLines: 3,
                                onSaved: (val) => _descripcion = val,
                                validator: (val) =>
                                    val!.isEmpty ? "Describa el problema" : null,
                              ),
                              const SizedBox(height: 12),

                              // 📸 Foto
                              Row(
                                children: [
                                  ElevatedButton.icon(
                                    onPressed: _seleccionarImagen,
                                    icon: const Icon(Icons.photo_camera),
                                    label: const Text("Añadir Foto"),
                                  ),
                                  const SizedBox(width: 10),
                                  if (_imagen != null)
                                    SizedBox(
                                      width: 80,
                                      height: 80,
                                      child: Image.file(_imagen!, fit: BoxFit.cover),
                                    ),
                                ],
                              ),
                              const SizedBox(height: 20),

                              ElevatedButton.icon(
                                onPressed: _guardarReporte,
                                style: ElevatedButton.styleFrom(
                                  minimumSize: const Size(double.infinity, 50),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                                icon: const Icon(Icons.send),
                                label: const Text("Enviar Reporte"),
                              ),
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),

                // FABs
                Positioned(
                  right: 16,
                  bottom: 120,
                  child: Column(
                    children: [
                      FloatingActionButton(
                        heroTag: "ubicacion",
                        onPressed: _obtenerUbicacionActual,
                        child: const Icon(Icons.my_location),
                      ),
                      const SizedBox(height: 12),
                      FloatingActionButton(
                        heroTag: "mapa",
                        onPressed: () {
                          setState(() {
                            _mapType = _mapType == MapType.normal
                                ? MapType.satellite
                                : MapType.normal;
                          });
                        },
                        child: const Icon(Icons.map),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}
