import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:daji/services/supabase_client.dart';

class BNVP_Edit extends StatefulWidget {
  const BNVP_Edit({super.key});

  @override
  State<BNVP_Edit> createState() => _BNVP_EditState();
}

class _BNVP_EditState extends State<BNVP_Edit> {
  final _supabaseService = SupabaseService();
  final ImagePicker _picker = ImagePicker();

  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();

  File? _selectedImage;
  String? _currentImageUrl; // para mostrar la imagen actual de supabase
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadProfile();
  }

  Future<void> _loadProfile() async {
    try {
      final profile = await _supabaseService.getProfile();
      _nameController.text = profile['nombre'] ?? '';
      _lastNameController.text = profile['apellido'] ?? '';
      _ageController.text = profile['edad']?.toString() ?? '';
      _currentImageUrl = profile['imagen'];
      setState(() => _isLoading = false);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al cargar perfil: $e')),
      );
    }
  }

  Future<void> _pickImage() async {
    final option = await showDialog<ImageSource>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Seleccionar imagen"),
        content: const Text("¿De dónde deseas tomar la foto?"),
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

    if (option == null) return;

    final XFile? file =
        await _picker.pickImage(source: option, imageQuality: 70);

    if (file != null) {
      setState(() {
        _selectedImage = File(file.path);
      });
    }
  }

  Future<void> _onSavePressed() async {
    try {
      final name = _nameController.text.trim();
      final lastName = _lastNameController.text.trim();
      final age = int.tryParse(_ageController.text.trim());

      if (name.isEmpty || lastName.isEmpty || age == null) {
        throw 'Completa todos los campos';
      }

      await _supabaseService.updateProfile(
        nombre: name,
        apellido: lastName,
        edad: age,
        imagen: _selectedImage,
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Perfil actualizado 🎉')),
      );
      Navigator.pop(context);
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Editar Perfil'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            children: [
              GestureDetector(
                onTap: _pickImage,
                child: CircleAvatar(
                  radius: 60,
                  backgroundColor: Colors.grey[300],
                  backgroundImage: _selectedImage != null
                      ? FileImage(_selectedImage!)
                      : (_currentImageUrl != null
                          ? NetworkImage(_currentImageUrl!)
                              as ImageProvider
                          : null),
                  child: (_selectedImage == null && _currentImageUrl == null)
                      ? const Icon(Icons.add_a_photo, size: 40)
                      : null,
                ),
              ),
              const SizedBox(height: 20),
              _buildTextField(_nameController, "Nombre"),
              const SizedBox(height: 15),
              _buildTextField(_lastNameController, "Apellido"),
              const SizedBox(height: 15),
              _buildTextField(_ageController, "Edad",
                  keyboardType: TextInputType.number),
              const SizedBox(height: 30),
              ElevatedButton.icon(
                onPressed: _onSavePressed,
                icon: const Icon(Icons.save),
                label: const Text("Guardar cambios"),
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label,
      {TextInputType keyboardType = TextInputType.text}) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
      ),
    );
  }
}
