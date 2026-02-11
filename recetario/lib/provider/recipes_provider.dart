import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:recetario/models/recipe_models.dart';
import 'package:recetario/screen/recipe_detail.dart';
import 'package:recetario/Screen/home_recetas.dart';
import 'dart:convert';
import 'package:recetario/Screen/favoritos.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart'; // Importa Firestore


/// Provider para manejar el estado de las recetas
/// y la lógica de negocio relacionada con Firebase y la API.
/// gestionar el estado de tu aplicación de forma eficiente y organizada
/// Permite agregar, eliminar y actualizar recetas, así como gestionar los favoritos.
class RecipesProvider extends ChangeNotifier {
  bool isLoading = true;
  List<Recipe> recipes = [];
  List<Recipe> favoritoRecipe = [];

  // Lista de recetas favoritas
  // Lista principal de recetas
  List<Recipe> recipe = []; // Lista auxiliar de recetas

  // Lista privada de recetas
  List<Recipe> _recipes = [];

  // Método para agregar una receta (Firebase)

  // Método para eliminar una receta
  bool usarFirebase = true;
  Future<void> addRecipe(Recipe tempRecipe) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        throw Exception("No hay usuario autenticado");
      }

      // Guardar receta dentro del documento del usuario
      final docRef = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('recetas')
          .add({
            'nombre': tempRecipe.nombre,
            'autor': tempRecipe.autor,
            'ingredientes': tempRecipe.ingredientes,
            'preparacion': tempRecipe.preparacion,
            'imagenURL': tempRecipe.imagenURL,
            'usuarioId': user.uid,
          });

      final newRecipe = Recipe(
        id: docRef.id,
        nombre: tempRecipe.nombre,
        autor: tempRecipe.autor,
        imagenURL: tempRecipe.imagenURL,
        ingredientes: tempRecipe.ingredientes,
        preparacion: tempRecipe.preparacion,
        usuarioId: user.uid,
      );

      recipes.add(newRecipe);
      notifyListeners();
    } catch (e) {
      debugPrint('Error al agregar receta: $e');
    }
  }
/// Método para eliminar una receta (Firebase)
  Future<void> deleteRecipe(String id) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception("Usuario no autenticado");

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('recetas')
          .doc(id)
          .delete();

      recipes.removeWhere((receta) => receta.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error al eliminar receta: $e');
    }
  }

  // Método para editar una recet

  Future<void> updateRecipe(Recipe updatedRecipe) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception("Usuario no autenticado");

      await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('recetas')
          .doc(updatedRecipe.id)
          .update({
            'nombre': updatedRecipe.nombre,
            'autor': updatedRecipe.autor,
            'ingredientes': updatedRecipe.ingredientes,
            'preparacion': updatedRecipe.preparacion,
            'imagenURL': updatedRecipe.imagenURL,
          });

      // Actualiza ambas listas
      final indexPrivate = _recipes.indexWhere((r) => r.id == updatedRecipe.id);
      if (indexPrivate != -1) {
        _recipes[indexPrivate] = updatedRecipe;
      }

      final indexPublic = recipes.indexWhere((r) => r.id == updatedRecipe.id);
      if (indexPublic != -1) {
        recipes[indexPublic] = updatedRecipe;
      }

      notifyListeners();
    } catch (e) {
      debugPrint('Error al actualizar receta: $e');
    }
  }

  // Método para obtener recetas (ya lo tienes)
  Future<void> fetchUserRecipes(String userId) async {
    isLoading = true;
    notifyListeners();

    try {
      final snapshot = await FirebaseFirestore.instance
          .collection('recetas')
          .where('usuarioId', isEqualTo: userId)
          .get();

      _recipes = snapshot.docs.map((doc) {
        return Recipe.fromMap(doc.data(), doc.id);
      }).toList();
    } catch (e) {
      print('Error al obtener recetas: $e');
    }

    isLoading = false;
    notifyListeners();
  }

  //
  Future<Recipe?> fetchRecipeById(String recetaId) async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) throw Exception("Usuario no autenticado");

      final doc = await FirebaseFirestore.instance
          .collection('users')
          .doc(user.uid)
          .collection('recetas')
          .doc(recetaId)
          .get();

      if (doc.exists) {
        return Recipe.fromMap(doc.data()!, doc.id);
      }
    } catch (e) {
      debugPrint('Error al obtener receta por ID: $e');
    }
    return null;
  }

  // Método para gestionar los favoritos (ya lo tienes)
  Future<void> toggleFavoritosStatus(Recipe recipe) async {
    final isFavorito = favoritoRecipe.contains(recipe);

    try {
      final url = Uri.parse('http://192.168.1.8:3001/favoritos');
      final response = isFavorito
          ? await http.delete(url, body: json.encode({"id": recipe.id}))
          : await http.post(url, body: json.encode(recipe.toJson()));

      if (response.statusCode == 200) {
        if (isFavorito) {
          favoritoRecipe.remove(recipe);
        } else {
          favoritoRecipe.add(recipe);
        }
        notifyListeners();
      } else {
        throw Exception('Error al actualizar el estado de favoritos');
      }
    } catch (e) {
      debugPrint('Error al actualizar favoritos: $e');
    }
  }

  // Método para enviar una nueva receta (ya lo tienes)
  Future<void> submitRecipeToApi(Recipe newRecipe) async {
    final url = Uri.parse(
      'http://192.168.1.8:3001/recipes',
    ); // Cambia a 10.0.2.2 si usas un emulador Android

    try {
      final body = jsonEncode(newRecipe.toJson());
      debugPrint('Enviando datos al servidor: $body');

      final response = await http.post(
        url,
        headers: {'Content-Type': 'application/json'},
        body: body,
      );

      debugPrint('Respuesta del servidor: ${response.body}');

      if (response.statusCode == 201) {
        debugPrint('Receta guardada exitosamente en la API');
      } else {
        debugPrint('Error al guardar la receta: ${response.body}');
        throw Exception('Error al guardar la receta: ${response.statusCode}');
      }
    } catch (e, stackTrace) {
      debugPrint('Error al conectar con la API: $e');
      debugPrint('StackTrace: $stackTrace');
    }
  }
}
