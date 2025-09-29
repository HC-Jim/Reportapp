import 'dart:async';
import 'package:daji/screens/home_screen.dart';
import 'package:daji/screens/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  _SplashScreenState createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    _redirect();
  }

  Future<void> _redirect() async {
    // Espera un segundo para que la pantalla de carga se muestre
    await Future.delayed(const Duration(seconds: 1));

    // Verifica si hay un usuario autenticado
    final session = Supabase.instance.client.auth.currentUser;
    
    if (session == null) {
      // Si no hay sesión, navega a la pantalla de login
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (BuildContext context) => const LoginScreen(),
        ),
      );
    } else {
      // Si hay sesión activa, navega a la pantalla de inicio
      Navigator.of(context).pushReplacement(
        MaterialPageRoute(
          builder: (BuildContext context) => const HomeScreen(),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        alignment: Alignment.center,
        color: Theme.of(context).colorScheme.inversePrimary,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: <Widget>[
            const Icon(
              Icons.flutter_dash,
              size: 100.0,
              color: Colors.white,
            ),
            const SizedBox(height: 20.0),
            Text(
              "Cargando...",
              style: Theme.of(context).textTheme.headlineMedium!.copyWith(color: Colors.white),
            ),
            const SizedBox(height: 20.0),
            const CircularProgressIndicator(
              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
            ),
          ],
        ),
      ),
    );
  }
}