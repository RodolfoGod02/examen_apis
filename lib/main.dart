// lib/main.dart
import 'package:flutter/material.dart';
import 'models/producto.dart';
import 'services/api_service.dart';

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'API Inventarios Flutter',
      theme: ThemeData(primarySwatch: Colors.teal),
      home: const ProductoListScreen(),
    );
  }
}

class ProductoListScreen extends StatefulWidget {
  const ProductoListScreen({super.key});

  @override
  State<ProductoListScreen> createState() => _ProductoListScreenState();
}

class _ProductoListScreenState extends State<ProductoListScreen> {
  late Future<List<Producto>> futureProductos;
  final ApiService apiService = ApiService();

  @override
  void initState() {
    super.initState();
    futureProductos = apiService.getProductos();
  }

  // Función para recargar la lista de productos
  void _refreshProducts() {
    setState(() {
      futureProductos = apiService.getProductos();
    });
  }

  // Widget para manejar la creación (POST)
  void _showCreateProductDialog() {
    final TextEditingController nameController = TextEditingController();
    final TextEditingController priceController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Crear Nuevo Producto'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            TextField(controller: nameController, decoration: const InputDecoration(labelText: 'Nombre')),
            TextField(controller: priceController, decoration: const InputDecoration(labelText: 'Precio'), keyboardType: TextInputType.number),
          ],
        ),
        actions: <Widget>[
          TextButton(onPressed: () => Navigator.pop(context), child: const Text('Cancelar')),
          ElevatedButton(
            onPressed: () async {
              try {
                // Generar un ID temporal/ficticio para el modelo
                // Asumiendo que la API genera el ID real
                final newProduct = Producto(
                  id: 0, // El ID será ignorado por el POST de la API
                  nombre: nameController.text,
                  precio: double.tryParse(priceController.text) ?? 0.0,
                );
                await apiService.createProducto(newProduct);
                Navigator.pop(context); // Cierra el diálogo
                _refreshProducts(); // Recarga la lista
              } catch (e) {
                // Manejar el error
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error al crear: $e')));
              }
            },
            child: const Text('Guardar'),
          ),
        ],
      ),
    );
  }

  // Widget para manejar la eliminación (DELETE)
  void _deleteProduct(int id) async {
    try {
      await apiService.deleteProducto(id);
      _refreshProducts(); // Recarga la lista
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text('Error al eliminar: $e')));
    }
  }

  // Implementa un widget similar para _showUpdateProductDialog para la operación PUT

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Inventarios UNAC-H (CRUD)')),
      body: FutureBuilder<List<Producto>>(
        future: futureProductos,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (snapshot.hasData && snapshot.data!.isNotEmpty) {
            return RefreshIndicator(
              onRefresh: () async => _refreshProducts(),
              child: ListView.builder(
                itemCount: snapshot.data!.length,
                itemBuilder: (context, index) {
                  Producto producto = snapshot.data![index];
                  return ListTile(
                    leading: Text('#${producto.id}'),
                    title: Text(producto.nombre),
                    subtitle: Text('\$${producto.precio.toStringAsFixed(2)}'),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                            icon: const Icon(Icons.edit, color: Colors.orange),
                            onPressed: () {
                              // Llamar a _showUpdateProductDialog(producto)
                              ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Función Actualizar (PUT) no implementada.')));
                            }),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => _deleteProduct(producto.id),
                        ),
                      ],
                    ),
                  );
                },
              ),
            );
          } else {
            return const Center(child: Text('No hay productos.'));
          }
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _showCreateProductDialog,
        tooltip: 'Agregar Producto',
        child: const Icon(Icons.add),
      ),
    );
  }
}