import 'package:supabase_flutter/supabase_flutter.dart';
import 'dart:io';

class SupabaseService {
  final _supabase = Supabase.instance.client;


  // Método para iniciar sesión
  Future<void> signIn({required String email, required String password}) async {
    await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }
// En supabase_client.dart
Future<void> updateProfile({
  required String nombre,
  required String apellido,
  required int edad,
  File? imagen,
}) async {
  final user = _supabase.auth.currentUser;
  if (user == null) {
    throw 'Usuario no autenticado.';
  }

  String? imageUrl;

  if (imagen != null) {
    final fileName = '${user.id}_${DateTime.now().millisecondsSinceEpoch}.jpg';

    // 🔼 Subir nueva imagen
    await _supabase.storage.from('avatars').upload(fileName, imagen);

    // 🌍 Obtener URL pública
    imageUrl = _supabase.storage.from('avatars').getPublicUrl(fileName);
  }

  // ✍️ Actualizar perfil
  final updateData = {
    'nombre': nombre,
    'apellido': apellido,
    'edad': edad,
  };

  if (imageUrl != null) {
    updateData['imagen'] = imageUrl;
  }

  await _supabase.from('perfiles').update(updateData).eq('id', user.id);
}

Future<List<Map<String, dynamic>>> getUserReportes() async {
  final user = _supabase.auth.currentUser;
  if (user == null) return [];

  final response = await _supabase
      .from('reportes')
      .select()
      .eq('id_usuario', user.id)
      .order('fecha', ascending: false);

  return response;
}


  // Método para registrar un nuevo usuario y guardar su perfil

  // Método para registrar un nuevo usuario y guardar su perfil
  Future<void> signUp({
    required String email,
    required String password,
    required String nombre,
    required String apellido,
    required int edad,
    File? imagen, // NUEVO: archivo de imagen
  }) async {
    final authResponse = await _supabase.auth.signUp(
      email: email,
      password: password,
    );

    final user = authResponse.user;
    if (user == null) {
      throw 'Error al crear el usuario. Por favor, intenta de nuevo.';
    }

    String? imageUrl;

    if (imagen != null) {
      final fileName = '${user.id}_${DateTime.now().millisecondsSinceEpoch}.jpg';

      // Subir al bucket "avatars" (debes crearlo en Supabase -> Storage)
await _supabase.storage.from('avatars').upload(fileName, imagen);

      // Obtener URL pública
imageUrl = _supabase.storage.from('avatars').getPublicUrl(fileName);
    }

    // Insertar el perfil del usuario
    await _supabase.from('perfiles').insert({
      'id': user.id,
      'nombre': nombre,
      'apellido': apellido,
      'edad': edad,
      'puntos_iniciales': 0,
      'num_reportes': 0,

      'rol': 'usuario',
      'imagen': imageUrl, // Guardamos URL de la imagen
    });
  }
  // Método para cerrar sesión
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  // Método para obtener el perfil del usuario actual
  Future<Map<String, dynamic>> getProfile() async {
    final user = _supabase.auth.currentUser;
    if (user == null) {
      throw 'Usuario no autenticado.';
    }
    
    final response = await _supabase
        .from('perfiles')
        .select()
        .eq('id', user.id)
        .single();
    
    return response;
  }
}