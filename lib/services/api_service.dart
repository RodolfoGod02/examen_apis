// lib/services/api_service.dart
import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/producto.dart';

class ApiService {
  static const String _baseUrl = 'http://miapiunach.somee.com/api/Productos';

  // --- 1. GET (READ ALL) ---
  Future<List<Producto>> getProductos() async {
    final response = await http.get(Uri.parse(_baseUrl));

    if (response.statusCode == 200) {
      // Si el servidor devuelve un status code 200 OK, parseamos el JSON.
      List<dynamic> body = jsonDecode(response.body);
      return body.map((dynamic item) => Producto.fromJson(item)).toList();
    } else {
      // Si la respuesta no fue 200, lanza un error.
      throw Exception('Fallo al cargar productos: ${response.statusCode}');
    }
  }

  // --- 2. POST (CREATE) ---
  Future<Producto> createProducto(Producto newProduct) async {
    final response = await http.post(
      Uri.parse(_baseUrl),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(newProduct.toJson()),
    );

    if (response.statusCode == 201 || response.statusCode == 200) {
      // 201 Created (o 200 OK si la API lo devuelve)
      return Producto.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Fallo al crear producto: ${response.statusCode}');
    }
  }

  // --- 3. PUT (UPDATE) ---
  Future<Producto> updateProducto(Producto updatedProduct) async {
    final url = '$_baseUrl/${updatedProduct.id}';
    final response = await http.put(
      Uri.parse(url),
      headers: <String, String>{
        'Content-Type': 'application/json; charset=UTF-8',
      },
      body: jsonEncode(updatedProduct.toJson()),
    );

    if (response.statusCode == 200 || response.statusCode == 204) {
      // 200 OK o 204 No Content (si la API no devuelve cuerpo en la actualización)
      // Si la API no devuelve el producto actualizado, devolvemos el objeto enviado:
      if (response.statusCode == 204 || response.body.isEmpty) {
        return updatedProduct;
      }
      return Producto.fromJson(jsonDecode(response.body));
    } else {
      throw Exception('Fallo al actualizar producto: ${response.statusCode}');
    }
  }

  // --- 4. DELETE (DELETE) ---
  Future<void> deleteProducto(int id) async {
    final url = '$_baseUrl/$id';
    final response = await http.delete(Uri.parse(url));

    if (response.statusCode != 200 && response.statusCode != 204) {
      // 200 OK o 204 No Content
      throw Exception('Fallo al eliminar producto: ${response.statusCode}');
    }
  }
}