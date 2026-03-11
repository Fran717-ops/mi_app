import 'package:flutter/material.dart';
import 'database_helper.dart';

void main() {
  runApp(const BibliotecaApp());
}

class BibliotecaApp extends StatelessWidget {
  const BibliotecaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Biblioteca Francisco',
      theme: ThemeData(primarySwatch: Colors.yellow, useMaterial3: true),
      home: const ListaLibrosScreen(),
    );
  }
}

class ListaLibrosScreen extends StatefulWidget {
  const ListaLibrosScreen({super.key});

  @override
  State<ListaLibrosScreen> createState() => _ListaLibrosScreenState();
}

class _ListaLibrosScreenState extends State<ListaLibrosScreen> {
  List<Map<String, dynamic>> _libros = [];
  final TextEditingController _controller = TextEditingController();

  @override
  void initState() {
    super.initState();
    _actualizarLista();
  }

  void _actualizarLista() async {
    final data = await DatabaseHelper.instance.getAll();
    setState(() => _libros = data);
  }

  void _mostrarDialogo() {
    _controller.clear();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Agregar Libro"),
        content: TextField(
          controller: _controller,
          decoration: const InputDecoration(hintText: "Nombre del libro"),
        ),
        actions: [
          TextButton(onPressed: () => Navigator.pop(context), child: const Text("Cancelar")),
          ElevatedButton(
            onPressed: () async {
              if (_controller.text.isEmpty) return;
              await DatabaseHelper.instance.insert(_controller.text);
              _controller.clear();
              Navigator.pop(context);
              _actualizarLista();
            },
            child: const Text("Guardar"),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text("Mi Biblioteca (SQLite)"), backgroundColor: Colors.yellow),
      body: ListView.builder(
        itemCount: _libros.length,
        itemBuilder: (context, index) {
          final libro = _libros[index];
          return ListTile(
            title: Text(libro['nombre']),
            trailing: IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () async {
                await DatabaseHelper.instance.delete(libro['id']);
                _actualizarLista();
              },
            ),
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _mostrarDialogo(),
        child: const Icon(Icons.add),
      ),
    );
  }
}