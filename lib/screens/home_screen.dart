import 'package:daji/screens/bnv/bnv_educacion.dart';
import 'package:daji/screens/bnv/bnv_inicio.dart';
import 'package:daji/screens/bnv/bnv_perfil.dart';
import 'package:daji/screens/bnv/bnv_reportes.dart';
import 'package:daji/screens/login_screen.dart';
import 'package:daji/services/supabase_client.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final _supabase = Supabase.instance.client;
  Map<String, dynamic>? _userData;

  int _selectedIndex = 0; // índice de la pestaña seleccionada

  final List<Widget> _pages = const [
    BnvInicio(),
    BnvReporte(),
    bnv_educacion(),
    bnv_perfil(),
  ];

  @override
  void initState() {
    super.initState();
    _fetchUserData();
  }

  Future<void> _fetchUserData() async {
    try {
      final user = _supabase.auth.currentUser;
      if (user == null) {
        throw 'Usuario no autenticado.';
      }

      final response = await SupabaseService().getProfile();

      setState(() {
        _userData = response;
      });
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al obtener datos del usuario: $e')),
      );
    }
  }

  Future<void> _onLogoutPressed() async {
    await _supabase.auth.signOut();

    Navigator.of(context).pushAndRemoveUntil(
      MaterialPageRoute(builder: (context) => const LoginScreen()),
      (route) => false,
    );
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
    
      body: IndexedStack(
        index: _selectedIndex,
        children: _pages, //
        
      ),
      bottomNavigationBar: BottomNavigationBar(
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Colors.deepPurple,
        unselectedItemColor: Colors.grey,
        items: const [
          BottomNavigationBarItem(icon: Icon(Icons.home), label: "Inicio"),
          BottomNavigationBarItem(icon: Icon(Icons.report), label: "Reportes"),
          BottomNavigationBarItem(icon: Icon(Icons.cast_for_education), label: "Educación"),
          BottomNavigationBarItem(icon: Icon(Icons.person), label: "Perfil"),
        ],
      ),
    );
  }
}
