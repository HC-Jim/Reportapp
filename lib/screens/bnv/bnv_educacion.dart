import 'package:flutter/material.dart';

class bnv_educacion extends StatefulWidget {
  const bnv_educacion({super.key});

  @override
  State<bnv_educacion> createState() => _bnv_educacionState();
}

class _bnv_educacionState extends State<bnv_educacion> {
  final TextEditingController _searchController = TextEditingController();

  // Lista de módulos iniciales
  final List<Map<String, String>> _modulos = [
    {"titulo": "Reciclaje", "icono": "♻️"},
    {"titulo": "Valores Educativos", "icono": "📘"},
    {"titulo": "Preguntas Frecuentes", "icono": "❓"},
  ];

  String _searchText = "";

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      setState(() {
        _searchText = _searchController.text.toLowerCase();
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    // Filtrar módulos según búsqueda
    final modulosFiltrados = _modulos
        .where((m) => m["titulo"]!.toLowerCase().contains(_searchText))
        .toList();

    return Scaffold(
      appBar: AppBar(
        title: const Text("Educación Ambiental"),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Column(
          children: [
            // 🔎 Barra de búsqueda
            TextField(
              controller: _searchController,
              decoration: InputDecoration(
                labelText: "Buscar módulo",
                prefixIcon: const Icon(Icons.search),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
            const SizedBox(height: 20),

            // 📚 Grid de módulos 2x2
            Expanded(
              child: GridView.builder(
                itemCount: modulosFiltrados.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2, // 2 columnas
                  mainAxisSpacing: 16,
                  crossAxisSpacing: 16,
                  childAspectRatio: 1, // cuadrado
                ),
                itemBuilder: (context, index) {
                  final modulo = modulosFiltrados[index];
                  return GestureDetector(
                    onTap: () {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text("Abrir módulo: ${modulo["titulo"]}"),
                        ),
                      );
                    },
                    child: Container(
                      decoration: BoxDecoration(
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: const [
                          BoxShadow(
                            color: Colors.black26,
                            blurRadius: 6,
                            offset: Offset(2, 2),
                          )
                        ],
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Text(
                            modulo["icono"]!,
                            style: const TextStyle(fontSize: 40),
                          ),
                          const SizedBox(height: 10),
                          Text(
                            modulo["titulo"]!,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                            textAlign: TextAlign.center,
                          ),
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
