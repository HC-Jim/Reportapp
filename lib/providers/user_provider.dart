import 'package:daji/services/supabase_client.dart';
import 'package:flutter/material.dart';


class UserProvider with ChangeNotifier {
  Map<String, dynamic>? _userProfile;
  final _supabaseService = SupabaseService();

  Map<String, dynamic>? get userProfile => _userProfile;

  Future<void> fetchUserProfile() async {
    try {
      _userProfile = await _supabaseService.getProfile();
      notifyListeners(); // Notifica a los widgets que el estado ha cambiado
    } catch (e) {
      _userProfile = null; // En caso de error, limpia los datos del perfil
      notifyListeners();
      rethrow; // Propaga el error para que la UI lo maneje
    }
  }

  void clearProfile() {
    _userProfile = null;
    notifyListeners();
  }
}