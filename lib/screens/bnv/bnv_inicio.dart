import 'package:daji/screens/login_screen.dart';
import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class BnvInicio extends StatefulWidget {
  const BnvInicio({super.key});

  @override
  State<BnvInicio> createState() => _BnvInicioState();
}

class _BnvInicioState extends State<BnvInicio> {
  final supabase = Supabase.instance.client;

  String? userName;
  List<Map<String, dynamic>> generales = [];
  List<Map<String, dynamic>> personales = [];
  bool isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    try {
      final user = supabase.auth.currentUser;
      if (user == null) throw 'Usuario no autenticado';

      // Obtener perfil del usuario
      final perfil = await supabase
          .from('perfiles')
          .select('nombre')
          .eq('id', user.id)
          .single();

      // Notificaciones generales
      final generalesResponse = await supabase
  .from('notificaciones')
  .select('*')
  .eq('tipo', 'general')
  .order('fecha', ascending: false);

final personalesResponse = await supabase
  .from('notificaciones')
  .select('*')
  .eq('usuario_id', user.id)
  .order('fecha', ascending: false);


      setState(() {
        userName = perfil['nombre'];
        generales = List<Map<String, dynamic>>.from(generalesResponse);
        personales = List<Map<String, dynamic>>.from(personalesResponse);
        isLoading = false;
      });
    } catch (e) {
      setState(() => isLoading = false);
      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Error: $e')));
    }
  }

  Widget _buildNotificacionCard(Map<String, dynamic> notif, Color color) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: ListTile(
        leading: Icon(Icons.notifications, color: color),
        title: Text(notif['asunto'] ?? ''),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(notif['descripcion'] ?? ''),
            const SizedBox(height: 4),
            Text('Lugar: ${notif['lugar'] ?? ''}'),
            Text('Fecha: ${notif['fecha'] ?? ''}'),
          ],
        ),
        onTap: () {
          // Aquí puedes abrir detalles de la notificación
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    if (isLoading) return const Center(child: CircularProgressIndicator());

    return Scaffold(
      appBar: AppBar(
        title: Text('Bienvenido, ${userName ?? "Usuario"}'),
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () {
              supabase.auth.signOut();
              Navigator.of(context).pushAndRemoveUntil(
                  MaterialPageRoute(builder: (context) => const LoginScreen()),
                  (route) => false);
            },
          ),
        ],
      ),
      body: ListView(
        children: [
          // 🔹 Notificaciones Generales
          ExpansionTile(
            initiallyExpanded: true,
            title: Text(
              "🔹 Notificaciones Generales (${generales.length})",
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            children: generales.isNotEmpty
                ? generales
                    .map((notif) => _buildNotificacionCard(notif, Colors.green))
                    .toList()
                : [
                    const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text('No hay notificaciones generales.'),
                    )
                  ],
          ),

          // 🔹 Notificaciones Personales
          ExpansionTile(
            initiallyExpanded: true,
            title: Text(
              "🔹 Notificaciones Personales (${personales.length})",
              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16),
            ),
            children: personales.isNotEmpty
                ? personales
                    .map((notif) => _buildNotificacionCard(notif, Colors.blue))
                    .toList()
                : [
                    const Padding(
                      padding: EdgeInsets.all(8.0),
                      child: Text('No tienes notificaciones personales.'),
                    )
                  ],
          ),
        ],
      ),
    );
  }
}
