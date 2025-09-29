import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:daji/services/supabase_client.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  _RegisterScreenState createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _lastNameController = TextEditingController();
  final TextEditingController _ageController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  final _supabaseService = SupabaseService();
  final ImagePicker _picker = ImagePicker();

  File? _selectedImage;

  /// 📷 Seleccionar imagen (solo galería)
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


  /// 🔑 Registrar usuario
  Future<void> _onRegisterPressed() async {
    try {
      final email = _emailController.text.trim();
      final password = _passwordController.text.trim();
      final name = _nameController.text.trim();
      final lastName = _lastNameController.text.trim();
      final age = int.tryParse(_ageController.text.trim());

      if (email.isEmpty ||
          password.isEmpty ||
          name.isEmpty ||
          lastName.isEmpty ||
          age == null) {
        throw 'Por favor, llena todos los campos';
      }

      await _supabaseService.signUp(
        email: email,
        password: password,
        nombre: name,
        apellido: lastName,
        edad: age,
        imagen: _selectedImage, // 👈 Imagen seleccionada
      );

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Registro exitoso 🎉. Verifica tu correo 📩')),
      );
      Navigator.of(context).pop();
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error: $e')),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Registrar Usuario'),
        backgroundColor: Theme.of(context).colorScheme.primary,
        actions: [
          IconButton(
            icon: const Icon(Icons.photo),
            onPressed: _pickImage,
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: SingleChildScrollView(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: <Widget>[
              const Text(
                'Crear una nueva cuenta',
                style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
              ),
              const SizedBox(height: 20),

              // 📸 Imagen de perfil
              GestureDetector(
                onTap: _pickImage,
                child: CircleAvatar(
                  radius: 60,
                  backgroundColor: Colors.grey[300],
                  backgroundImage:
                      _selectedImage != null ? FileImage(_selectedImage!) : null,
                  child: _selectedImage == null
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
              const SizedBox(height: 15),
              _buildTextField(_emailController, "Email",
                  keyboardType: TextInputType.emailAddress),
              const SizedBox(height: 15),
              _buildTextField(_passwordController, "Contraseña",
                  obscureText: true),
              const SizedBox(height: 30),

              ElevatedButton.icon(
                onPressed: _onRegisterPressed,
                style: ElevatedButton.styleFrom(
                  minimumSize: const Size(double.infinity, 50),
                  backgroundColor: Theme.of(context).colorScheme.primary,
                ),
                icon: const Icon(Icons.person_add),
                label: const Text('Registrar'),
              ),
            ],
          ),
        ),
      ),
    );
  }

  /// 🔧 Helper para textfields con estilo
  Widget _buildTextField(TextEditingController controller, String label,
      {bool obscureText = false,
      TextInputType keyboardType = TextInputType.text}) {
    return TextField(
      controller: controller,
      obscureText: obscureText,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        prefixIcon: Icon(
          label == "Email"
              ? Icons.email
              : label == "Contraseña"
                  ? Icons.lock
                  : Icons.person,
        ),
      ),
    );
  }
}
