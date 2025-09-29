import 'package:daji/screens/bnv/bnv_perfil/bnv_perfil_edit.dart';
import 'package:daji/screens/bnv/bnv_perfil/bnvp_histrep.dart';
import 'package:daji/services/supabase_client.dart';
import 'package:flutter/material.dart';

class bnv_perfil extends StatefulWidget {
  const bnv_perfil({super.key});

  @override
  State<bnv_perfil> createState() => _bnv_perfilState();
}

class _bnv_perfilState extends State<bnv_perfil> {
  final SupabaseService _supabaseService = SupabaseService();
  Map<String, dynamic>? perfil;

  @override
  void initState() {
    super.initState();
    _loadPerfil();
  }

  Future<void> _loadPerfil() async {
    final data = await _supabaseService.getProfile();
    setState(() {
      perfil = data;
    });
  }

  @override
  Widget build(BuildContext context) {
    if (perfil == null) {
      return const Center(child: CircularProgressIndicator());
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          // 🔹 Imagen de perfil
          CircleAvatar(
            radius: 60,
            backgroundImage: perfil?['imagen'] != null
                ? NetworkImage(perfil?['imagen'])
                : null,
            child: perfil?['imagen'] == null
                ? const Icon(Icons.person, size: 40)
                : null,
          ),

          const SizedBox(height: 16),

          // 🔹 Nombre
          Text(
            perfil!['nombre'] ?? 'Sin nombre',
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),

          // 🔹 Correo
          Text(
            perfil!['correo'] ?? '',
            style: const TextStyle(color: Colors.grey),
          ),

          const SizedBox(height: 16),

          // 🔹 Botón Editar perfil
          // 🔹 Botón Editar perfil
ElevatedButton(
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => const BNVP_Edit()),
    ).then((_) {
      // 👉 Cuando regresamos de BNVP_Edit, recargamos los datos
      _loadPerfil();
    });
  },
  child: const Text("Editar Perfil"),
),


          const SizedBox(height: 16),

          // 🔹 Puntos y reportes
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              Column(
                children: [
                  Text(
                    "${perfil!['puntos_iniciales'] ?? 44}",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text("Puntos"),
                ],
              ),
              Column(
                children: [
                  Text(
                    "${perfil!['reportes'] ?? 0}",
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const Text("Reportes"),
                ],
              ),
            ],
          ),

          const SizedBox(height: 24),

          // 🔹 Texto general
          const Text(
            "Información general sobre tu cuenta y actividad.",
            textAlign: TextAlign.center,
          ),

          const SizedBox(height: 24),

          // 🔹 Secciones
_buildSection("Historial de Reportes", Icons.history, () {
  Navigator.push(
    context,
    MaterialPageRoute(builder: (context) => const BNVP_HistRep()),
  );
}),          const SizedBox(height: 12),
_buildSection("Configuracion", Icons.history, () {
  
}),        ],
      ),
    );
  }

 Widget _buildSection(String title, IconData icon, VoidCallback onTap) {
  return Card(
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    child: ListTile(
      leading: Icon(icon),
      title: Text(title),
      trailing: const Icon(Icons.arrow_forward_ios, size: 16),
      onTap: onTap,
    ),
  );
}

}
