import 'package:cloud_firestore/cloud_firestore.dart';

// Modelo de receta
/// Este modelo representa una receta y sus atributos.
/// Incluye métodos para crear una receta a partir de un mapa de datos,
class Recipe {
  final String id;
  final String nombre;
  final String autor;
  final String imagenURL;
  final List<String> ingredientes;
  final List<String> preparacion;
  final String usuarioId;

  Recipe({
    required this.id,
    required this.nombre,
    required this.autor,
    required this.imagenURL,
    required this.ingredientes,
    required this.preparacion,
    required this.usuarioId,
  });

  // Método para crear una copia del objeto
  Recipe copyWith({
    String? id,
    String? nombre,
    String? autor,
    String? imagenURL,
    List<String>? ingredientes,
    List<String>? preparacion,
    String? usuarioId,
  }) {
    return Recipe(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      autor: autor ?? this.autor,
      imagenURL: imagenURL ?? this.imagenURL,
      ingredientes: ingredientes ?? this.ingredientes,
      preparacion: preparacion ?? this.preparacion,
      usuarioId: usuarioId ?? this.usuarioId,
    );
  }

  // Método para construir desde Firestore
  factory Recipe.fromMap(Map<String, dynamic> map, String id) {
    return Recipe(
      id: id,
      nombre: map['nombre'] ?? '',
      autor: map['autor'] ?? '',
      imagenURL: map['imagenURL'] ?? '',
      ingredientes: List<String>.from(map['ingredientes'] ?? []),
      preparacion: List<String>.from(map['preparacion'] ?? []),
      usuarioId: map['usuarioId'] ?? '',
    );
  }

  // Convertir ingredientes y preparación a List<String>

  Map<String, dynamic> toJson() {
    return {
      'nombre': nombre,
      'autor': autor,
      'imagenURL': imagenURL,
      'ingredientes': ingredientes,
      'preparacion': preparacion,
      'usuarioId': usuarioId,
    };
  }
}
