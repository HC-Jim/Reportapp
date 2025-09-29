import 'package:flutter/material.dart';
import 'package:daji/services/supabase_client.dart';

class BNVP_HistRep extends StatefulWidget {
  const BNVP_HistRep({super.key});

  @override
  State<BNVP_HistRep> createState() => _BNVP_HistRepState();
}

class _BNVP_HistRepState extends State<BNVP_HistRep> {
  final SupabaseService _supabaseService = SupabaseService();
  List<Map<String, dynamic>> _reportes = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadReportes();
  }

  Future<void> _loadReportes() async {
    final data = await _supabaseService.getUserReportes();
    for (var r in data) {
      print("🔎 Imagen reporte: ${r['imagen_url']}");
    }
    setState(() {
      _reportes = data;
      _loading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Historial de Reportes")),
      body: _loading
          ? const Center(child: CircularProgressIndicator())
          : _reportes.isEmpty
              ? const Center(child: Text("No has emitido reportes aún."))
              : ListView.builder(
                  itemCount: _reportes.length,
                  itemBuilder: (context, index) {
                    final reporte = _reportes[index];
                    return Card(
                      margin:
                          const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                      child: ListTile(
  leading: reporte['imagen_url'] != null
      ? Image.network(
          reporte['imagen_url'],
          width: 50,
          height: 50,
          fit: BoxFit.cover,
        )
      : const Icon(Icons.report, color: Colors.red),
  title: Text(
    reporte['tipo_residuo'] ?? 'Sin tipo',
    style: const TextStyle(fontWeight: FontWeight.bold),
  ),
  subtitle: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(
        "${reporte['barrio'] ?? ''}, ${reporte['direccion'] ?? ''}",
      ),
      Text(
        "Fecha: ${reporte['fecha']?.toString().substring(0, 16) ?? ''}",
      ),
      Text(
        "Estado: ${reporte['estado'] ?? 'Desconocido'}",
        style: TextStyle(
          fontWeight: FontWeight.bold,
          color: getEstadoColor(reporte['estado'] ?? ''),
        ),
      ),
    ],
  ),
  isThreeLine: true,
)

                    );
                  },
                ),
    );
  }
  
  Color getEstadoColor(String estado) {
  switch (estado) {
    case 'Pendiente':
      return Colors.orange;
    case 'Visto':
      return Colors.blue;
    case 'En ejecución':
      return Colors.amber; // dorado/naranja más intenso
    case 'Realizado':
      return Colors.green;
    default:
      return Colors.grey;
  }
}

}
