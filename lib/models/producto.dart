// lib/models/producto.dart

class Producto {
  final int id;
  final String nombre;
  final double precio;

  Producto({required this.id, required this.nombre, required this.precio});

  factory Producto.fromJson(Map<String, dynamic> json) {
    return Producto(
      id: json['id'] as int,
      nombre: json['nombre'] as String,
      // Asegúrate de manejar correctamente la conversión de tipo,
      // a veces el precio viene como int o String.
      precio: (json['precio'] is num) ? json['precio'].toDouble() : double.parse(json['precio'].toString()),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nombre': nombre,
      'precio': precio,
    };
  }
}